// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yes_sir/layout/categories/widgets/categories_grid.dart';


import '../../shared/shared/components/components.dart';
import '../root_view.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        floatingActionButton: const MovableFloatingButton(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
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
                    "Categories",
                    style: GoogleFonts.poppins(
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SvgPicture.asset(
                    "assets/images/home_icons/vertical_dots.svg",
                    color: Colors.white,
                  )
                ],
              ),
              const SizedBox(height: 5),
              SizedBox(height: height * 0.80, child: const CategoriesGrid())
            ],
          ),
        ),
      ),
    );
  }
}
