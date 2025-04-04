import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:yes_sir/layout/receipt/receipt_screen.dart';
import 'package:yes_sir/models/one_order_model.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';

class TrackOrderView extends StatelessWidget {
  final Data orderModel;
  final List<String> statusTexts;

  TrackOrderView({super.key, required this.orderModel}) :
        statusTexts = []; // Initialize with empty list, will be set in build

  int _getStatusIndex(String status) {
    switch (status) {
      case "pending":
        return 0;
      case "accepted_by_worker":
        return 1;
      case "start":
        return 2;
      case "end":
        return 3;
      case "finished":
        return 4;
      case "finished_and_pay_online":
        return 5;
      case "finished_and_pay_cach":
        return 5;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize statusTexts here instead of in a separate method
    final localizedStatusTexts = [
      AppLocalizations.of(context).translate("pending"),
      AppLocalizations.of(context).translate("accepted"),
      AppLocalizations.of(context).translate("start"),
      AppLocalizations.of(context).translate("end"),
      AppLocalizations.of(context).translate("finished"),
      orderModel.order?.status == "finished_and_pay_cach"
          ? AppLocalizations.of(context).translate("finished_and_pay_cach")
          : AppLocalizations.of(context).translate("finished_and_pay_online"),
    ];

    final statusIndex = _getStatusIndex(orderModel.order!.status!);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker == true ? kMainColorWorker : kMainColor,
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back_ios)),
        title: Text(
          AppLocalizations.of(context).translate("track order"),
        ),
      ),
      backgroundColor: Colors.grey.shade300,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: List.generate(localizedStatusTexts.length, (index) {
                  return TimeLineWidget(
                    isFirst: index == 0,
                    isLast: index == localizedStatusTexts.length - 1,
                    isPast: index <= statusIndex,
                    eventText: localizedStatusTexts[index],
                  );
                }),
              ),
            ),
            SizedBox(height: 10.h),
            (client == true && (orderModel.order!.status == "finished_and_pay_cach" ||
                orderModel.order!.status == "finished_and_pay_online"))
                ? defaultButton(
              function: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                    builder: (context) => ReceiptScreen(orderModel: orderModel),
                ));
              },
              text: AppLocalizations.of(context).translate("view_receipt"),
            )
                : Container(),
          ],
        ),
      ),
    );
  }
}

class TimeLineWidget extends StatelessWidget {
  final bool isFirst;
  final bool isLast;
  final bool isPast;
  final String eventText;

  const TimeLineWidget({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.isPast,
    required this.eventText,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: TimelineTile(
        isFirst: isFirst,
        isLast: isLast,
        indicatorStyle: IndicatorStyle(
          iconStyle: IconStyle(
            iconData: isPast ? Icons.check : Icons.radio_button_unchecked,
            color: isPast ? Colors.white : Colors.grey,
          ),
          width: 40,
          color: isPast ? Colors.green : Colors.grey.shade400,
        ),
        beforeLineStyle: LineStyle(
          color: isPast ? Colors.green : Colors.grey.shade400,
          thickness: 2,
        ),
        afterLineStyle: LineStyle(
          color: isPast ? Colors.green : Colors.grey.shade400,
          thickness: 2,
        ),
        endChild: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              eventText,
              style: TextStyle(
                fontSize: 16,
                color: isPast ? Colors.black : Colors.grey,
                fontWeight: isPast ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}