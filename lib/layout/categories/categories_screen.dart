// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yes_sir/layout/categories/widgets/categories_grid.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../root_view.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Row(
          children: [
            IconButton(
                onPressed: () {
                  navigateAndFinish(context, const RootView());
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  size: 24,
                )),
            Text(
              AppLocalizations.of(context).translate('categories'),
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            // const Spacer(),
            // SvgPicture.asset(
            //   "assets/images/home_icons/vertical_dots.svg",
            //   color: Colors.white,
            // )
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            SizedBox(height: height * 0.80, child: const CategoriesGrid())
          ],
        ),
      ),
    );
  }
}
