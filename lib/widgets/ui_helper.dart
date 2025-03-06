import 'package:flutter/material.dart';

// ignore: avoid_classes_with_only_static_members
class UIHelper {
  // Vertical spacing constants. Adjust to your liking.
  static const double _verticalSpaceSmall = 8.0;
  static const double _verticalSpaceMedium = 16.0;
  static const double _verticalSpaceLarge = 24.0;
  static const double _verticalSpaceXLarge = 32.0;
  static const double _verticalSpaceXXLarge = 48.0;

  // Vertical spacing constants. Adjust to your liking.
  static const double _horizontalSpaceSmall = 8.0;
  static const double _horizontalSpaceMedium = 16.0;
  static const double _horizontalSpaceLarge = 24.0;

  /// Returns a vertical space with height set to [_VerticalSpaceSmall]
  static Widget verticalSpaceSmall() {
    return const SizedBox(
      height: _verticalSpaceSmall,
    );
  }

  /// Returns a vertical space with height set to [_VerticalSpaceMedium]
  static Widget verticalSpaceMedium() {
    return const SizedBox(
      height: _verticalSpaceMedium,
    );
  }

  /// Returns a vertical space with height set to [_VerticalSpaceLarge]
  static Widget verticalSpaceLarge() {
    return const SizedBox(
      height: _verticalSpaceLarge,
    );
  }

  /// Returns a vertical space with height set to [_VerticalSpaceXLarge]
  static Widget verticalSpaceXLarge() {
    return const SizedBox(
      height: _verticalSpaceXLarge,
    );
  }

  /// Returns a vertical space with height set to [_VerticalSpaceXXLarge]
  static Widget verticalSpaceXXLarge() {
    return const SizedBox(
      height: _verticalSpaceXXLarge,
    );
  }

  /// Returns a horizontal space with height set to [_HorizontalSpaceSmall]
  static Widget horizontalSpaceSmall() {
    return const SizedBox(
      width: _horizontalSpaceSmall,
    );
  }

  /// Returns a horizontal space with height set to [_HorizontalSpaceMedium]
  static Widget horizontalSpaceMedium() {
    return const SizedBox(
      width: _horizontalSpaceMedium,
    );
  }

  /// Returns a horizontal space with height set to [HorizontalSpaceLarge]
  static Widget horizontalSpaceLarge() {
    return const SizedBox(
      width: _horizontalSpaceLarge,
    );
  }

  static OutlineInputBorder outlineTextFieldBorder() {
    return const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey),
      borderRadius: BorderRadius.all(Radius.circular(8)),);
  }

  static void postBuildCallback(void Function(Duration) callback) {
    WidgetsBinding.instance.addPostFrameCallback(callback);
  }

  static void postBuild(void Function(Duration) callback) {
    WidgetsBinding.instance.addPostFrameCallback(callback);
  }

  static void navigatorPostBuildCallback(
      {required BuildContext context, required String destination,}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacementNamed(context, destination);
    });
  }
}

extension UiBuild on BuildContext {
  // Dimensions Extensions
  double get height => MediaQuery.of(this).size.height;
  double get width => MediaQuery.of(this).size.width;

  double heightR(double value) => MediaQuery.of(this).size.height * value;
  double widthR(double value) => MediaQuery.of(this).size.width * value;

  // Locale Extensions
  String get langCode => Localizations.localeOf(this).languageCode;
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';

  // // Theme Extensions
  // TextTheme get textTheme => appTheme.textTheme;
  // ThemeData get theme => appTheme;

  void closeKeyboard() {
    FocusScope.of(this).requestFocus(FocusNode());
  }
}
