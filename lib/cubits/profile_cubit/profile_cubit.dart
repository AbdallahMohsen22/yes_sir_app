import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/profile_model.dart';
import '../../models/user_model.dart';
import '../../services/profile_services.dart';


part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  ///clients
  Future<void> getProfileClient() async {
    try {
      emit(ProfileLoading());

      final profile = await fetchProfileClient();
      emit(ProfileSuccess(profile));
    } catch (error,stackTrace) {
      log(error.toString());
      log(stackTrace.toString());

      emit(ProfileFaluire(error.toString()));
    }
  }

  Future<void> updateProfileClient(UserModel profile, String imagePath) async {
    try {
      emit(ProfileLoading());
      await updateProfileServiceClient(profile, imagePath);
      emit(ProfileUpdateSuccess(profile));
      emit(ProfileSuccess(await fetchProfileClient()));
    } catch (error) {
      emit(ProfileFaluire(error.toString()));
    }
  }

  ////////////////////////////////////////////////////////////////////////////////////////


  ///workers
  Future<void> getProfileWorker() async {
    try {
      emit(ProfileLoading());

      final profile = await fetchProfileWorker();
      emit(ProfileSuccess(profile));
    } catch (error) {
      emit(ProfileFaluire(error.toString()));
    }
  }

  Future<void> updateProfileWorker(UserModel profile, String imagePath) async {
    try {
      emit(ProfileLoading());
      await updateProfileServiceWorker(profile, imagePath);
      emit(ProfileUpdateSuccess(profile));
      emit(ProfileSuccess(await fetchProfileWorker()));
    } catch (error) {
      log("updateProfileWorker ERRRRor");
      emit(ProfileFaluire(error.toString()));
    }
  }


  ///delete for both
  Future<void> deleteProfile() async {
    try {
      emit(ProfileLoading());
      await deleteProfileService();
      log("Account Deleted Successfully");

      // Clear token and other user data
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      emit(ProfileDeletedSuccess());
    } catch (error) {
      log("Failed to delete profile: $error");
      emit(ProfileDeletedFailed(error.toString()));
    }
  }

}


