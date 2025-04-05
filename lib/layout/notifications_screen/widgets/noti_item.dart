import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';

import '../../../cubits/notis_cubit/notis_cubit.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../Auth/login.dart';
import '../../Auth/register.dart';

class NotiItemClient extends StatefulWidget {
  const NotiItemClient({
    super.key,
  });

  @override
  State<NotiItemClient> createState() => _NotiItemClientState();
}

class _NotiItemClientState extends State<NotiItemClient> {
  @override
  void initState() {
    BlocProvider.of<NotisCubit>(context).getAllNotisClient();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return BlocBuilder<NotisCubit, NotisState>(
      builder: (context, state) {
        if(token ==null){
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  defaultButton(
                    height: screenHeight * 0.059,
                    width: screenWidth * 0.5,
                    function: () async {
                      navigateTo(context, const ShopLoginScreen());
                    },
                    text: AppLocalizations.of(context)
                        .translate("login"),
                    isUpperCase: true,
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  SizedBox(
                    width: screenWidth * 0.5,
                    height: screenHeight * 0.055,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                          border:
                          Border.all(color: kMainColor),
                          borderRadius: BorderRadius.circular(
                              CupertinoContextMenu
                                  .kOpenBorderRadius),
                        ),
                        child: TextButton(
                            onPressed: () {
                              navigateTo(context, const ShopRegisterScreen());
                            },
                            child: FittedBox(
                              fit: BoxFit.fill,
                              child: Text(
                                AppLocalizations.of(context).translate("create account"),
                                style: GoogleFonts.poppins(
                                  textStyle: TextStyle(
                                      color: kMainColor,
                                      fontSize: screenWidth * 0.04,
                                      fontWeight: FontWeight.w900),
                                ),
                              ),
                            ))
                    ),
                  ),
                ],
              ),
            ),
          );
        }else if (state is GetNotisLoading) {
          return ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.all(screenWidth * 0.025),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Row(
                    children: [
                      Container(
                        height: screenWidth * 0.26,
                        width: screenWidth * 0.26,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.grey.shade300,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.025),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: screenHeight * 0.02,
                              width: screenWidth * 0.4,
                              color: Colors.grey.shade300,
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Container(
                              height: screenHeight * 0.02,
                              width: screenWidth * 0.2,
                              color: Colors.grey.shade300,
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Container(
                              height: screenHeight * 0.02,
                              width: screenWidth * 0.3,
                              color: Colors.grey.shade300,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        } else if (state is GetNotisSuccess) {
          final allNotis = state.allnotis.data!;
          if (allNotis.isEmpty) {
            return Center(
              child: Text(AppLocalizations.of(context).translate("no_notifications")),
            );
          }
          return ListView.builder(
            itemCount: allNotis.length,
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    if(allNotis[index].photo != null)
                      CachedNetworkImage(
                          errorWidget: (context, url, error) =>
                          const Icon(Icons.no_photography),
                          imageUrl: allNotis[index].photo.toString()
                      ),
                    const SizedBox(
                      width: 32,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          allNotis[index].title!,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        Text(
                          allNotis[index].body!,
                          style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          allNotis[index].createdAt!,
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        } else {
          return  Center(
            child: Text(AppLocalizations.of(context).translate("no_notifications")),
          );
        }
      },
    );
  }
}




