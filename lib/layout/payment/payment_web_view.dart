import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:yes_sir/layout/orders/orders_screen.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import '../../shared/shared/app_localization.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentLink;

  const PaymentWebViewScreen({super.key, required this.paymentLink});

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            log("Loading: $progress%");
            setState(() {
              _isLoading = progress < 100;
            });
          },
          onPageStarted: (String url) {
            log("Page started loading: $url");
            setState(() {
              _isLoading = true;
              _hasError = false;
            });
          },
          onPageFinished: (String url) {
            log("Page finished loading: $url");
            setState(() {
              _isLoading = false;
            });

            // Check if the payment is completed
            if (url.contains("payment_success")) {
              _handlePaymentSuccess();
            } else if (url.contains("payment_failed")) {
              _handlePaymentFailure();
            }
          },
          onWebResourceError: (WebResourceError error) {
            log("WebView error: ${error.description}");
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentLink));
  }

  void _handlePaymentSuccess() {
    log("Payment successful!");
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const OrdersScreen(),
      ),
    ).then((_) {
      // Optionally trigger a refresh of the orders list
      // You can use a callback or state management solution here
    });
  }

  void _handlePaymentFailure() {
    log("Payment failed!");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).translate('payment_failed')),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Text(AppLocalizations.of(context).translate('complete_payment')),
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(
            controller: _controller,
          ),
          if (_isLoading)
            const Center(
              child: CupertinoActivityIndicator(),
            ),
          if (_hasError)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppLocalizations.of(context).translate('loading_error')),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _hasError = false;
                        _controller.reload();
                      });
                    },
                    child: Text(AppLocalizations.of(context).translate('retry')),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}