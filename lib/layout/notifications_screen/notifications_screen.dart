import 'package:flutter/material.dart';
import 'package:yes_sir/layout/notifications_screen/widgets/noti_item.dart';

import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../root_view.dart';


class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: kMainColor,
            centerTitle: true,
            leading: IconButton(
                onPressed: () {
                  navigateTo(context, const RootView());
                },
                icon: const Icon(Icons.arrow_back_ios)),
            title: Text(
              AppLocalizations.of(context).translate('noti'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: () {
                        //TODO: CLEARE ALL NOTIS
                      },
                      child: Text(
                          AppLocalizations.of(context).translate('clear all'))),
                ),
                const Expanded(child: NotiItem())
              ],
            ),
          ),
        ));
  }
}