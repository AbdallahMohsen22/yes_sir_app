part of 'about_us_cubit.dart';

@immutable
sealed class AboutUsState {}

final class AboutUsInitial extends AboutUsState {}

final class AboutUsLoading extends AboutUsState {}

final class AboutUsSuccess extends AboutUsState {
  final AboutUsModel about;
  AboutUsSuccess(this.about);
}

final class AboutUsFailed extends AboutUsState {
  final String errorMessage;
  AboutUsFailed(this.errorMessage);
}
