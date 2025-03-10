import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:yes_sir/models/about_us_model.dart';
import 'package:yes_sir/services/about_us_service.dart';
part 'about_us_state.dart';

class AboutUsCubit extends Cubit<AboutUsState> {
  AboutUsCubit() : super(AboutUsInitial());

  Future<void> getCategories() async {
    try {
      emit(AboutUsLoaging());

      final aboutUs = await aboutUsService();
      emit(AboutUsSuccess(aboutUs));
    } catch (error) {
      emit(AboutUsFailed(error.toString()));
    }
  }
}
