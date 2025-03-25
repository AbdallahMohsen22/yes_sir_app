import 'package:flutter/material.dart';
import 'package:yes_sir/layout/notifications_screen/widgets/noti_item.dart';
import 'package:yes_sir/layout/notifications_screen/widgets/noti_item_workers.dart';

import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';
import '../root_view.dart';


class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker==true ? kMainColorWorker : kMainColor,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back_ios),
        //   onPressed: () {
        //     navigateTo(context, const RootView());
        //   },
        // ),
        title: Text(
          AppLocalizations.of(context).translate('noti'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            // Align(
            //   alignment: Alignment.centerRight,
            //   child: TextButton(
            //       onPressed: () {
            //         //TODO: CLEARE ALL NOTIS
            //       },
            //       child: Text(
            //           AppLocalizations.of(context).translate('clear all'))),
            // ),
            worker ==true ? const Expanded(child: NotiItemWorkers()): const Expanded(child: NotiItemClient())
          ],
        ),
      ),
    );
  }
}