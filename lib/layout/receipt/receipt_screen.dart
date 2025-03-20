import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yes_sir/layout/root_view.dart';
import 'package:yes_sir/models/one_order_model.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';

class ReceiptScreen extends StatelessWidget {
  final Data order; // Add this line to accept the order object

  const ReceiptScreen({super.key, required this.order}); // Update the constructor

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            navigateAndFinish(context, const RootView());
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                AppLocalizations.of(context).translate("receipt"),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            /// Header Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("the_side"), 'YES SIR'),
                _buildRow(AppLocalizations.of(context).translate("tax_number"), '3021078072'),
                _buildRow(AppLocalizations.of(context).translate("commercial_register"), '4030189110'),
              ],
            ),

            const Divider(thickness: 1, color: Colors.green),
            const Divider(thickness: 1, color: Colors.green),

            /// Customer Information Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("client_name"), order.client?.name ?? 'N/A'),
                _buildRow(AppLocalizations.of(context).translate("phone_number"), order.client?.phone ?? 'N/A'),
                _buildRow(AppLocalizations.of(context).translate("customer_area"), order.client?.address2?? 'N/A'),
                // _buildRow(AppLocalizations.of(context).translate("service_request_day"), order.createdAt ?? 'N/A'),
                // _buildRow(AppLocalizations.of(context).translate("date_of_worker_arrival"), order.arrivalDate ?? 'N/A'),
                _buildRow(AppLocalizations.of(context).translate("receipt_number"), order.id.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            const Divider(thickness: 1, color: Colors.green),

            /// Services Section
            _buildSection(
              children: [
                _buildProductTitle(AppLocalizations.of(context).translate("services"), AppLocalizations.of(context).translate("quantity"), AppLocalizations.of(context).translate("price")),
                for (var item in order.services!) // Loop through order items
                  _buildProductRow(item.titleAr!, item.pivot!.quantity.toString(), item.pivot!.price.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            const Divider(thickness: 1, color: Colors.green),

            /// Products Section
            if( order.products != null && order.products!.isNotEmpty)...[
            _buildSection(
              children: [
                _buildProductTitle(AppLocalizations.of(context).translate("products"), AppLocalizations.of(context).translate("quantity"), AppLocalizations.of(context).translate("price")),
                for (var item in order.products!) // Loop through order items
                  _buildProductRow(item.name!, item.amount.toString(), item.price.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            const Divider(thickness: 1, color: Colors.green),
            ] else...[
              Container()
            ],

            /// Summary Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("price_before_tax"), "25"),
                _buildRow(AppLocalizations.of(context).translate("tax_on_services"), "14%"),
                // _buildRow(AppLocalizations.of(context).translate("delivery_fees"), order.deliveryFee.toString()),
              ],
            ),
            const Divider(thickness: 1, color: Colors.green),
            const Divider(thickness: 1, color: Colors.green),

            /// Total Section
            _buildSection(
              children: [
                Center(
                  child: Text(
                    AppLocalizations.of(context).translate("final_total_including_delivery_and_tax"),
                    style: const TextStyle(color: Colors.green),
                  ),
                ),
                SizedBox(height: 7.h),
                Center(
                  child: Text(
                    order.totalPrice.toString(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build a section
  Widget _buildSection({required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }

  // Helper method to build a row
  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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

  Widget _buildProductTitle(String product, String quantity, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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
}