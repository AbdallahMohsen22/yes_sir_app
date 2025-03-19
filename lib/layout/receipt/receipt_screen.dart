import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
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
                _buildRow(AppLocalizations.of(context).translate("the_side"), 'فرش بلس'),
                _buildRow(AppLocalizations.of(context).translate("tax_number"), '3021078072'),
                _buildRow(AppLocalizations.of(context).translate("commercial_register"), '4030189110'),
              ],
            ),

            const Divider(thickness: 1,color: Colors.green,),
            const Divider(thickness: 1,color: Colors.green,),

            /// Customer Information Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("client_name"), 'ali'),
                _buildRow(AppLocalizations.of(context).translate("phone_number"), '4030189110'),
                _buildRow(AppLocalizations.of(context).translate("customer_area"), 'جده مطار الملك فهد'),
                _buildRow(AppLocalizations.of(context).translate("service_request_day"), '2/2/2025'),
                _buildRow(AppLocalizations.of(context).translate("date_of_worker_arrival"), '2/2/2025'),
                _buildRow(AppLocalizations.of(context).translate("receipt_number"), '34'),
              ],
            ),
            const Divider(thickness: 1,color: Colors.green,),
            const Divider(thickness: 1,color: Colors.green,),

            /// Products Section
            _buildSection(
              children: [
                _buildProductRow(AppLocalizations.of(context).translate("services"), AppLocalizations.of(context).translate("quantity"),  AppLocalizations.of(context).translate("price")),
                _buildProductRow('تركيب دولاب', '2', '13.00'),
                _buildProductRow('تصليح دولاب', '1', '13.00'),
              ],
            ),
            const Divider(thickness: 1,color: Colors.green,),
            const Divider(thickness: 1,color: Colors.green,),

            /// Summary Section
            _buildSection(
              children: [
                _buildRow(AppLocalizations.of(context).translate("price_before_tax"), '42.609'),
                _buildRow(AppLocalizations.of(context).translate("tax_on_services"), '6.391'),
                _buildRow(AppLocalizations.of(context).translate("delivery_fees"), '20'),
              ],
            ),
            const Divider(thickness: 1,color: Colors.green,),
            const Divider(thickness: 1,color: Colors.green,),

            /// Total Section
            _buildSection(
              children: [
                //_buildRow(AppLocalizations.of(context).translate("final_total_including_delivery_and_tax"), '69.0'),
                Center(child: Text(AppLocalizations.of(context).translate("final_total_including_delivery_and_tax"),style: const TextStyle(color: Colors.green),)),
                SizedBox(height: 7.h,),
                const Center(child: Text('69.0'))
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

  // Helper method to build a product row
  Widget _buildProductRow(String product, String price, String quantity) {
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
              price,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.end,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              quantity,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}