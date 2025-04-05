import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../cubits/notis_cubit/notis_cubit_worker.dart';
import '../../../shared/shared/app_localization.dart';

class NotiItemWorkers extends StatefulWidget {
  const NotiItemWorkers({
    super.key,
  });

  @override
  State<NotiItemWorkers> createState() => _NotiItemWorkersState();
}

class _NotiItemWorkersState extends State<NotiItemWorkers> {
  @override
  void initState() {
    BlocProvider.of<NotisCubitWorker>(context).getAllNotisWorker();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return BlocBuilder<NotisCubitWorker, NotisStateWorkers>(
      builder: (context, state) {
        if (state is GetNotisLoadingWorkers) {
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
        } else if (state is GetNotisSuccessWorkers) {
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
                          formatDate(allNotis[index].createdAt!),
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        }else if (state is GetNotisFaluireWorkers) {
          return Center(
            child: Text(state.errMessage),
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
String formatDate(String dateString) {
  DateTime utcDateTime = DateTime.parse(dateString);
  DateTime localDateTime = utcDateTime.toLocal();
  return DateFormat('dd MMM yyyy hh:mm a').format(localDateTime);
}