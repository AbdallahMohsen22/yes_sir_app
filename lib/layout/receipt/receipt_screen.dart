import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:yes_sir/layout/root_view.dart';
import 'package:yes_sir/models/one_order_model.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/assets.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';

class ReceiptScreen extends StatelessWidget {
  final Data orderModel; // Add this line to accept the order object

  const ReceiptScreen({super.key, required this.orderModel}); // Update the constructor

  @override
  Widget build(BuildContext context) {
    // Generate QR data (e.g., order ID and total price)
    final qrData = "Order ID: ${orderModel.order!.id}\nTotal Price: ${orderModel.order!.totalPrice}";

    // Calculate price before tax
    final priceBeforeTax = double.tryParse(orderModel.order!.totalPrice!)! / 1.15;

    // Calculate tax on services (15%)
    final taxOnServices = priceBeforeTax * 0.15;

    // Final total including delivery and tax
    final finalTotal = orderModel.order!.totalPrice;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context).translate("electronic_receipt"),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            navigateAndFinish(context, const RootView());
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: SingleChildScrollView(
        padding:  EdgeInsets.symmetric(horizontal: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                AppAssets.logo,
                width: 100.w,
                height: 80.h,
                fit: BoxFit.cover,
              ),
            ),

            /// Header Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("the_side"), orderModel.tax?.appName ?? ''),
                _buildRow(AppLocalizations.of(context).translate("tax_number"), orderModel.tax?.taxNumber ?? ''),
                _buildRow(AppLocalizations.of(context).translate("commercial_register"), orderModel.tax?.commercialRegister ?? ''),
              ],
            ),

            const Divider(thickness: 1, color: Colors.green),
            //const Divider(thickness: 1, color: Colors.green),

            /// Customer Information Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("client_name"), orderModel.order!.client?.name ?? 'N/A'),
                _buildRow(AppLocalizations.of(context).translate("phone_number"), orderModel.order!.client?.phone ?? 'N/A'),
                _buildRow(AppLocalizations.of(context).translate("customer_area"), "${orderModel.order!.realAddress ?? ''} - ${language=="en" ? orderModel.order!.city!.titleEn ??'' : orderModel.order!.city!.titleAr ?? ''}"),
                _buildRow(AppLocalizations.of(context).translate("order_payed"), orderModel.order!.status=="finished_and_pay_cach" ? AppLocalizations.of(context).translate("finished_and_pay_cach") : AppLocalizations.of(context).translate("finished_and_pay_online")),
                // _buildRow(AppLocalizations.of(context).translate("date_of_worker_arrival"), order.arrivalDate ?? 'N/A'),
                _buildRow(AppLocalizations.of(context).translate("receipt_number"), orderModel.order!.id.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            //const Divider(thickness: 1, color: Colors.green),

            /// Products Section
            if (orderModel.order!.products != null && orderModel.order!.products!.isNotEmpty) ...[
              _buildSection(
                children: [
                  _buildProductTitle(
                    AppLocalizations.of(context).translate("products"),
                    AppLocalizations.of(context).translate("price"),
                  ),
                  for (var item in orderModel.order!.products!) // Loop through order items
                    _buildProductRow(
                      item.name!,
                      item.amount?.toString() ?? '',
                      item.price.toString(),
                    ),
                  // Add a row for the total of products
                  _buildProductRow(
                    AppLocalizations.of(context).translate("total_products"),
                    '', // Leave quantity empty
                    _calculateTotalProducts(orderModel.order!.products!).toStringAsFixed(2), // Display total
                  ),
                ],
              ),
              const Divider(thickness: 1, color: Colors.green),
              //const Divider(thickness: 1, color: Colors.green),
            ] else ...[
              Container()
            ],

            /// Services Section
            _buildSection(
              children: [
                _buildServiceTitle(AppLocalizations.of(context).translate("services"), AppLocalizations.of(context).translate("quantity"), AppLocalizations.of(context).translate("price")),
                for (var item in orderModel.order!.services!) // Loop through order items
                  _buildProductRow( language == "en" ? item.titleEn!: item.titleAr!, item.pivot!.quantity.toString(), item.pivot!.price.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            //const Divider(thickness: 1, color: Colors.green),


            /// Summary Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("price_before_tax"), priceBeforeTax.toStringAsFixed(2)), // Display price before tax
                _buildRow(AppLocalizations.of(context).translate("tax_on_services"), taxOnServices.toStringAsFixed(2)), // Display tax on services
                // _buildRow(AppLocalizations.of(context).translate("delivery_fees"), order.deliveryFee.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            //const Divider(thickness: 1, color: Colors.green),

            /// Total Section
            _buildSection(
              children: [
                Center(
                  child: Text(
                    orderModel.order!.addToReport == 1 ?
                    AppLocalizations.of(context).translate("final_total_including_services_and_tax_and_products") :
                    AppLocalizations.of(context).translate("final_total_including_services_and_tax_only"),
                    style: const TextStyle(color: Colors.green),
                  ),
                ),
                SizedBox(height: 7.h),
                Center(
                  child: Text(
                    // Conditional logic based on order.addToReport
                    orderModel.order!.addToReport == 1
                        ? (double.tryParse(finalTotal!)! + _calculateTotalProducts(orderModel.order!.products!)).toStringAsFixed(2)
                        : finalTotal!,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            /// QR Code Section
            _buildSection(
                children: [
                  Center(
                    child: QrImageView(
                      data: qrData, // Data to encode in the QR code
                      version: QrVersions.auto,
                      size: 150.0, // Size of the QR code
                      backgroundColor: Colors.white,
                      embeddedImage: const AssetImage(AppAssets.logo), // Optional: Add a logo in the center
                      embeddedImageStyle:  QrEmbeddedImageStyle(size: Size(40.w, 40.h), // Size of the embedded logo
                         ),
                    ),
                  ),
                  // SizedBox(height: 10.h),
                  // Center(
                  //   child: Text(
                  //     AppLocalizations.of(context).translate("scan_qr_for_details"),
                  //     style: const TextStyle(fontSize: 14, color: Colors.grey),
                  //   ),
                  // ),
                ]
            ),

          ],
        ),
      ),
    );
  }

  // Helper method to calculate the total of products
  double _calculateTotalProducts(List<Product> products) {
    double total = 0.0;
    for (var product in products) {
      final price = double.tryParse(product.price ?? '0') ?? 0.0;
      //final quantity = double.tryParse(product.amount ?? '0') ?? 0.0;
      total += price ;
    }
    return total;
  }

  // Helper method to build a section
  Widget _buildSection({required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         SizedBox(height: 1.h),
        ...children,
        SizedBox(height: 1.h),
      ],
    );
  }

  // Helper method to build a row
  Widget _buildRow(String label, String value) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Helper method to build a product row
  Widget _buildProductRow(String product, String quantity, String price) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              product,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              quantity,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.end,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              price,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceTitle(String product, String quantity, String price) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "\"$product\"",
              style: const TextStyle(fontSize: 16,color: Colors.green),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              "\"$quantity\"",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.green),
              textAlign: TextAlign.end,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              "\"$price\"",
              style: const TextStyle(fontSize: 16,color: Colors.green),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTitle(String product, String price) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "\"$product\"",
              style: const TextStyle(fontSize: 16,color: Colors.green),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              "\"$price\"",
              style: const TextStyle(fontSize: 16,color: Colors.green),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}