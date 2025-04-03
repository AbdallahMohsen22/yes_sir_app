import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/assets.dart';
import '../../shared/shared/components/components.dart';
import '../Auth/login.dart';
import '../profile_and_settings/widgets/settings_screen.dart';
import 'on_boardin2.dart';

class OnBoarding extends StatefulWidget {
  const OnBoarding({super.key});

  @override
  State<OnBoarding> createState() => _OnBoardingState();
}

class _OnBoardingState extends State<OnBoarding> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: kMainColor,
        body: Stack(
          children: [
             Image(
              image: const AssetImage(AppAssets.splash),
              color: kMainColor,
              fit: BoxFit.contain,
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
            ),
            Padding(
              padding: EdgeInsets.all(width * 0.05),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: height * 0.04,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                              style: TextStyle(
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              AppLocalizations.of(context).translate("language")),
                          const LanguageSwitcher(),
                        ],
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                              context, _createRoute(const OnBoarding2()));
                        },
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: width * 0.04,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: height * 0.12,
                  ),
                  Expanded(
                    flex: 2,
                    child: SvgPicture.asset(
                      AppAssets.onBoarding_1,
                      height: height * 0.35,
                      width: width * 0.7,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(
                    height: height * 0.06,
                  ),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(
                            AppLocalizations.of(context).translate('on1'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(
                            height: height * 0.03,
                          ),
                          Text(
                            AppLocalizations.of(context).translate('on11'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.lato(
                              textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(
                            height: height * 0.03,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                AppAssets.img_1,
                                height: width * 0.025,
                                width: width * 0.025,
                              ),
                              SizedBox(
                                width: width * 0.02,
                              ),
                              Image.asset(
                                AppAssets.img_2,
                                height: width * 0.025,
                                width: width * 0.025,
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: height * 0.085,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(width * 0.05),
                      color: Colors.black,
                    ),
                    child: TextButton(
                        onPressed: () async {
                          // Navigator.push(
                          //     context, _createRoute(const OnBoarding2()));
                          navigateTo(context, const OnBoarding2());
                        },
                        child: Text(
                          AppLocalizations.of(context).translate('next'),
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                                color: const Color(0xFFFFFFFF),
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.w700),
                          ),
                        )),
                  )
                ],
              ),
            )
          ],
        ));
  }
}

Route _createRoute(Widget child) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.easeInCubic;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}

void finishOnboarding(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool("isFirstTime", false);
  navigateAndFinish(context, const ShopLoginScreen());
}