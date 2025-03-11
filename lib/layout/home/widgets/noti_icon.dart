import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:yes_sir/shared/shared/assets.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';

import '../../../cubits/notis_cubit/notis_cubit.dart';
import '../../../cubits/notis_cubit/notis_cubit_worker.dart';

class NotiIcon extends StatefulWidget {
  const NotiIcon({super.key});

  @override
  State<NotiIcon> createState() => _NotiIconState();
}

class _NotiIconState extends State<NotiIcon> {
  @override
  void initState() {
    worker ==true ?
    BlocProvider.of<NotisCubitWorker>(context).getNotisCountWorker() :
    BlocProvider.of<NotisCubit>(context).getNotisCountClient();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return worker ==true ?
    BlocBuilder<NotisCubitWorker, NotisStateWorkers>(
      builder: (context, state) {
        if (state is GetNotisCountSuccessWorkers) {
          final notisCount = state.notisCount.data;
          return Stack(
            children: [
              SvgPicture.asset(
                AppAssets.notification,
                height: 30,
                width: 30,
                color: Colors.black,
              ),
              Positioned(
                bottom: 16,
                left: 13,
                child: CircleAvatar(
                  backgroundColor: worker==true? kMainColorWorker:kMainColor,
                  maxRadius: 10,
                  child: Text(
                    notisCount.toString(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              )
            ],
          );
        } else {
          return  Stack(
            children: [
              SvgPicture.asset(
                AppAssets.notification,
                height: 30,
                width: 30,
                color: Colors.black,
              ),
              Positioned(
                bottom: 15,
                left: 13,
                child: CircleAvatar(
                  backgroundColor: worker==true? kMainColor:kMainColorWorker,
                  maxRadius: 10,
                  child: const Text(
                    "0",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              )
            ],
          );
        }
      },
    ):
    BlocBuilder<NotisCubit, NotisState>(
      builder: (context, state) {
        if (state is GetNotisCountSuccess) {
          final notisCount = state.notisCount.data;
          return Stack(
            children: [
              SvgPicture.asset(
                AppAssets.notification,
                height: 30,
                width: 30,
                color: Colors.black,
              ),
              Positioned(
                bottom: 16,
                left: 13,
                child: CircleAvatar(
                  backgroundColor: worker==true? kMainColorWorker:kMainColor,
                  maxRadius: 10,
                  child: Text(
                    notisCount.toString(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              )
            ],
          );
        } else {
          return  Stack(
            children: [
              SvgPicture.asset(
                AppAssets.notification,
                height: 30,
                width: 30,
                color: Colors.black,
              ),
              Positioned(
                bottom: 15,
                left: 13,
                child: CircleAvatar(
                  backgroundColor: worker==true? kMainColor:kMainColorWorker,
                  maxRadius: 10,
                  child: const Text(
                    "0",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              )
            ],
          );
        }
      },
    );
  }
}
