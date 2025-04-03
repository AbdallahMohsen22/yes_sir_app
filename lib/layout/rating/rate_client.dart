import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:yes_sir/cubits/rate_cubit/rate_cubit.dart';
import 'package:yes_sir/cubits/rate_cubit/rate_state.dart';
import '../../cubits/orders_cubit/orders_cubit.dart';
import '../../shared/shared/app_colors.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/shared_constants.dart';

class RateClientDialog extends StatefulWidget {
  final int clientId;
  final int orderId;
  const RateClientDialog({Key? key, required this.clientId, required this.orderId}) : super(key: key);

  @override
  _RateClientDialogState createState() => _RateClientDialogState();
}

class _RateClientDialogState extends State<RateClientDialog> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RateCubit(Dio()),
      child: AlertDialog(
        title: Text(AppLocalizations.of(context).translate("rate_client")),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
             Text(AppLocalizations.of(context).translate("How would you rate this client?")),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Expanded(
                  child: IconButton(
                    icon: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() {
                        _rating = index + 1;
                      });
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _commentController,
              decoration:  InputDecoration(
                labelText: AppLocalizations.of(context).translate("comment"),
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(AppLocalizations.of(context).translate("cancel")),
          ),
          BlocConsumer<RateCubit, RateState>(
            listener: (context, state) {
              if (state is RateClientSuccess) {
                Navigator.of(context).pop();

                Constants.showToast(
                  msg: state.response["msg"],
                  gravity: ToastGravity.BOTTOM,
                  color: AppColors.green,
                );
                // Refetch order details to update the UI
                BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(widget.orderId);
              } else if (state is RateClientFailure) {

                Constants.showToast(
                  msg: AppLocalizations.of(context).translate("try_again_later"),
                  gravity: ToastGravity.BOTTOM,
                  color: AppColors.red,
                );
              }
            },
            builder: (context, state) {
              if (state is RateClientLoading) {
                return const CupertinoActivityIndicator();
              }
              return TextButton(

                onPressed: () {
                  if (_rating == 0) {
                    // Show validation message if rating is 0
                    Constants.showToast(
                      msg: AppLocalizations.of(context).translate("Please select a rating before submitting."),
                      gravity: ToastGravity.BOTTOM,
                      color: AppColors.red,
                    );
                  } else {
                    // Submit the rating if it's valid
                    context.read<RateCubit>().rateClient(
                      clientId: widget.clientId,
                      rate: _rating,
                      description: _commentController.text,
                    );
                    log("clientId= ${widget.clientId} || rate= $_rating || description= ${_commentController.text}");
                  }
                },

                child: Text(AppLocalizations.of(context).translate("submit")),
              );
            },
          ),
        ],
      ),
    );
  }
}