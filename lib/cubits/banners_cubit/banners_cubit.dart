import 'package:bloc/bloc.dart';

import '../../models/banners_model.dart';
import '../../services/get_banners_service.dart';

part 'banners_state.dart';

class BannersCubit extends Cubit<BannersState> {
  BannersCubit() : super(BannersInitial());

  Future<void> getBanners() async {
    emit(BannersLoading());
    try {
      final bannersModel = await fetchAllBanners();
      emit(BannersSuccess(bannersModel: bannersModel));
    } catch (e) {
      emit(BannersFailure(error: e.toString()));
    }
  }
}
