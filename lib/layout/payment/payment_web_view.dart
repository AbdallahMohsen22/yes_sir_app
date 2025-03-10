import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:yes_sir/layout/orders/orders_screen.dart';
import 'package:yes_sir/services/orders_services.dart';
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

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Show loading progress
            log("Loading: $progress%");
          },
          onPageStarted: (String url) {
            log("Page started loading: $url");
          },
          onPageFinished: (String url) {
            log("Page finished loading: $url");
          },
          onWebResourceError: (WebResourceError error) {
            log("WebView error: ${error.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentLink));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Text(AppLocalizations.of(context).translate('complete_payment')),
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const OrdersScreen(),
              ),
            ).then((_) {
              // This callback is executed when returning to the previous screen
              // You can trigger a refresh here if needed
              const Center(child: CupertinoActivityIndicator());
              setState(() {
                fetchAllOrders(); // Refetch data
              });
            });
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: WebViewWidget(
        controller: _controller,
      ),
    );
  }
}