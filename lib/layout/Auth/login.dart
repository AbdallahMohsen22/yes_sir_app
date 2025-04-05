import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/Auth/register.dart';
import 'package:yes_sir/layout/Auth/social_media_button.dart';
import '../../cubits/auth_cubit/auth_cubit.dart';
import '../../models/user_model.dart';
import '../../services/login_controller.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/assets.dart';
import '../../shared/shared/components/components.dart';
import '../root_view.dart';
import 'forgot_password_screen_clients.dart';
import 'forgot_password_screen_worker.dart';

// ignore: must_be_immutable
class ShopLoginScreen extends StatefulWidget {
  const ShopLoginScreen({super.key});

  @override
  State<ShopLoginScreen> createState() => _ShopLoginScreenState();
}

class _ShopLoginScreenState extends State<ShopLoginScreen> {
  var clientFormKey = GlobalKey<FormState>();
  var workerFormKey = GlobalKey<FormState>();
  var clientEmailController = TextEditingController();
  var clientPasswordController = TextEditingController();
  var workerEmailController = TextEditingController();
  var workerPasswordController = TextEditingController();
  bool? ischecked = false;
  String? deviceToken;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;

    return BlocProvider(
      create: (context) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            const CupertinoActivityIndicator();
          } else if (state is AuthSuccess) {
            navigateAndFinish(context, const RootView());
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          var cuibt =BlocProvider.of<AuthCubit>(context);
          return DefaultTabController(
            length: 2,
            child: Scaffold(
              appBar: AppBar(
                elevation: 0,
                backgroundColor: kMainColor,
                // leading: IconButton(
                //   onPressed: () {
                //     Navigator.of(context).pop();
                //   },
                //   icon: const Icon(
                //     Icons.arrow_back_ios,
                //     color: Colors.white,
                //   ),
                // ),
                bottom: TabBar(
                  tabs: [
                    Tab(
                      icon:Image.asset(
                          AppAssets.user,
                        width: 30.w,
                        height: 30.h,
                      ),
                      text: AppLocalizations.of(context)
                          .translate("login as client"),
                    ),
                    Tab(
                      icon:SvgPicture.asset(
                        AppAssets.worker,
                        width: 30.w,
                        height: 30.h,
                      ),
                      text: AppLocalizations.of(context)
                          .translate("login as worker"),
                    ),
                  ],
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                  ),
                  unselectedLabelColor: Colors.black,
                  dividerColor: kMainColor,
                ),
              ),
                body: TabBarView(
                  children: [
                    ///client
                    SingleChildScrollView(
                      child: Form(
                          key: clientFormKey,
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppAssets.logo,
                                  height: screenHeight *.15,
                                  width: screenWidth * 0.5,
                                  fit: BoxFit.cover,
                                ),
                                Container(
                                  width: double.infinity,
                                  constraints: BoxConstraints(
                                    minHeight: screenHeight * 0.7,
                                  ),
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(30),
                                        topLeft: Radius.circular(30),
                                        bottomLeft: Radius.zero,
                                        bottomRight: Radius.zero),
                                    color: Colors.white,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.06),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          SizedBox(height: screenHeight * 0.04),
                                          Row(
                                            children: [
                                              FittedBox(
                                                fit: BoxFit.fitWidth,
                                                child: Text(
                                                  AppLocalizations.of(context)
                                                      .translate("welcome"),
                                                  style: GoogleFonts.poppins(
                                                    textStyle: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: screenWidth * 0.06,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: screenHeight * 0.015),
                                          FittedBox(
                                            fit: BoxFit.fitWidth,
                                            child: Text(
                                              AppLocalizations.of(context)
                                                  .translate("welcome message"),
                                              style: GoogleFonts.lato(
                                                textStyle: TextStyle(
                                                  color: const Color(0xFF7D8FAB),
                                                  fontSize: screenWidth * 0.035,
                                                  letterSpacing: 0.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: screenHeight * 0.03),
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10),
                                              color: kSecondaryColor,
                                            ),
                                            child: defaultFormField(
                                              fillColor: Colors.white,
                                              color: kMainColor,
                                              controller: clientEmailController,
                                              type: TextInputType.emailAddress,
                                              validate: (String? value) {
                                                if (value!.isEmpty) {
                                                  return 'Please enter your email address';
                                                }
                                                final emailRegExp = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                                if (!emailRegExp.hasMatch(value)) {
                                                  return 'Please enter a valid email address';
                                                }

                                                return null;
                                              },
                                              label: AppLocalizations.of(context)
                                                  .translate("email"),
                                              prefix: Icons.email,
                                            ),
                                          ),
                                          SizedBox(height: screenHeight * 0.025),
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(20),
                                              color: kSecondaryColor,
                                            ),
                                            child: defaultFormField(
                                              fillColor: Colors.white,
                                              isPassword: true,
                                              color: kMainColor,
                                              controller: clientPasswordController,
                                              type: TextInputType.visiblePassword,
                                              suffix: Icons.visibility_outlined,
                                              validate: (String? value) {
                                                if (value!.isEmpty) {
                                                  return 'password is too short';
                                                }
                                                return null;
                                              },
                                              label: AppLocalizations.of(context)
                                                  .translate("password"),
                                              prefix: FontAwesomeIcons.lock,
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Align(
                                                alignment: Alignment.centerRight,
                                                child: TextButton(
                                                    onPressed: () {
                                                      navigateTo(context,
                                                          ForgotPasswordScreenClients());
                                                    },
                                                    child: FittedBox(
                                                      fit: BoxFit.fill,
                                                      child: Text(
                                                        AppLocalizations.of(context)
                                                            .translate("forgot password?"),
                                                        style: GoogleFonts.lato(
                                                          textStyle: TextStyle(
                                                            color: kMainColor,
                                                            fontWeight: FontWeight.w800,
                                                            fontSize:
                                                            screenWidth * 0.035,
                                                          ),
                                                        ),
                                                      ),
                                                    )),
                                              ),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: TextButton(
                                                    onPressed: () {
                                                      navigateTo(context,
                                                          const ShopRegisterScreen());
                                                    },
                                                    child: FittedBox(
                                                      fit: BoxFit.fill,
                                                      child: Text(
                                                        AppLocalizations.of(context).translate("create account"),
                                                        style: GoogleFonts.lato(
                                                          textStyle: TextStyle(
                                                            color: kMainColor,
                                                            fontWeight: FontWeight.w800,
                                                            fontSize: screenWidth * 0.035,
                                                          ),
                                                        ),
                                                      ),
                                                    )),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: screenHeight * 0.03),
                                          defaultButton(
                                            function: () async {
                                              if (clientFormKey.currentState!.validate()) {
                                                clientFormKey.currentState!.save();
                                                SharedPreferences prefs = await SharedPreferences.getInstance();
                                                deviceToken = prefs.getString("device_token");
                                                UserModel user = UserModel(
                                                    deviceToken: deviceToken,
                                                    password: clientPasswordController.text,
                                                    email: clientEmailController.text);
                                                log("emailController===>>${clientEmailController.text}");
                                                log("passwordController===>>${clientPasswordController.text}");
                                                await BlocProvider.of<AuthCubit>(context).loginUser(user, context);
                                                //  cuibt.loginUser(user);
                                                bool isSignInDone = true;

                                                await prefs.setBool("isKeptSignIn", ischecked ?? false);
                                                prefs.setBool("IsSignInDone", isSignInDone);
                                              }
                                            },
                                            text: AppLocalizations.of(context)
                                                .translate("login"),
                                            isUpperCase: true,
                                          ),
                                          SizedBox(height: screenHeight * 0.025),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: screenWidth * 0.06),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  flex: 20,
                                                  child: SocialMediaButton(
                                                      icon: FontAwesomeIcons.google,
                                                      borderColor: Colors.red,
                                                      iconColor: Colors.red,
                                                      text: "",
                                                      textColor: Colors.red,
                                                      onTap: () async {
                                                        try {
                                                          await Provider.of<LoginController>(context, listen: false)
                                                              .googleLogin(context);

                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Login successful with Google'),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          navigateAndFinish(context, const RootView());

                                                        } catch (e,stackTrace) {
                                                          log(e.toString());
                                                          log(stackTrace.toString());
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('Failed to sign in with Google: $e'),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }),
                                                ),
                                                const Spacer(),
                                                Expanded(
                                                  flex: 20,
                                                  child: SocialMediaButton(
                                                      icon: FontAwesomeIcons.facebookF,
                                                      borderColor: Colors.blue.shade900,
                                                      text: "",
                                                      textColor: Colors.blue.shade900,
                                                      onTap: () async {
                                                        try {
                                                          await Provider.of<LoginController>(context, listen: false)
                                                              .facebooklogin(context);

                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Login successful with Facebook'),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          navigateAndFinish(context, const RootView());
                                                        } catch (e,stackTrace) {
                                                          log(e.toString());
                                                          log(stackTrace.toString());
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('Failed to sign in with Facebook: $e'),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Row(
                                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          //   children: [
                                          //     Row(
                                          //       mainAxisAlignment: MainAxisAlignment.start,
                                          //       children: [
                                          //         Checkbox(
                                          //             value: ischecked,
                                          //             activeColor: kMainColor,
                                          //             onChanged: (newbool) async {
                                          //               ischecked = newbool;
                                          //               SharedPreferences prefs = await SharedPreferences.getInstance();
                                          //               prefs.setBool("isKeptSignIn",
                                          //                   ischecked ?? false);
                                          //               setState(() {});
                                          //             }),
                                          //         FittedBox(
                                          //           fit: BoxFit.fitWidth,
                                          //           child: Text(
                                          //             AppLocalizations.of(context).translate("keep sign in"),
                                          //             style: GoogleFonts.lato(
                                          //               textStyle: TextStyle(
                                          //                 color: Colors.black,
                                          //                 fontWeight: FontWeight.w700,
                                          //                 fontSize:
                                          //                     screenWidth * 0.04,
                                          //               ),
                                          //             ),
                                          //           ),
                                          //         ),
                                          //       ],
                                          //     ),
                                          //   ],
                                          // ),
                                        ]),
                                  ),
                                )
                              ]))),

                    ///worker
                    SingleChildScrollView(
                      child: Form(
                          key: workerFormKey,
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppAssets.logo,
                                  height: screenHeight *.15,
                                  width: screenWidth * 0.5,
                                  fit: BoxFit.cover,
                                ),
                                Container(
                                  width: double.infinity,
                                  constraints: BoxConstraints(
                                    minHeight: screenHeight * 0.7,
                                  ),
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(30),
                                        topLeft: Radius.circular(30),
                                        bottomLeft: Radius.zero,
                                        bottomRight: Radius.zero),
                                    color: Colors.white,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.06),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          SizedBox(height: screenHeight * 0.04),
                                          Row(
                                            children: [
                                              FittedBox(
                                                fit: BoxFit.fitWidth,
                                                child: Text(
                                                  AppLocalizations.of(context)
                                                      .translate("welcome"),
                                                  style: GoogleFonts.poppins(
                                                    textStyle: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: screenWidth * 0.06,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: screenHeight * 0.015),
                                          FittedBox(
                                            fit: BoxFit.fitWidth,
                                            child: Text(
                                              AppLocalizations.of(context)
                                                  .translate("welcome message"),
                                              style: GoogleFonts.lato(
                                                textStyle: TextStyle(
                                                  color: const Color(0xFF7D8FAB),
                                                  fontSize: screenWidth * 0.035,
                                                  letterSpacing: 0.0,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: screenHeight * 0.03),
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10),
                                              color: kSecondaryColor,
                                            ),
                                            child: defaultFormField(
                                              fillColor: Colors.white,
                                              color: kMainColor,
                                              controller: workerEmailController,
                                              type: TextInputType.emailAddress,
                                              validate: (String? value) {
                                                if (value!.isEmpty) {
                                                  return 'Please enter your email address';
                                                }
                                                final emailRegExp = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                                if (!emailRegExp.hasMatch(value)) {
                                                  return 'Please enter a valid email address';
                                                }

                                                return null;
                                              },
                                              label: AppLocalizations.of(context)
                                                  .translate("email"),
                                              prefix: Icons.email,
                                            ),
                                          ),
                                          SizedBox(height: screenHeight * 0.025),
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(20),
                                              color: kSecondaryColor,
                                            ),
                                            child: defaultFormField(
                                              fillColor: Colors.white,
                                              isPassword: true,
                                              color: kMainColor,
                                              controller: workerPasswordController,
                                              type: TextInputType.visiblePassword,
                                              suffix: Icons.visibility_outlined,
                                              validate: (String? value) {
                                                if (value!.isEmpty) {
                                                  return 'password is too short';
                                                }
                                                return null;
                                              },
                                              label: AppLocalizations.of(context)
                                                  .translate("password"),
                                              prefix: FontAwesomeIcons.lock,
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Align(
                                                alignment: Alignment.centerRight,
                                                child: TextButton(
                                                    onPressed: () {
                                                      navigateTo(context,
                                                          ForgotPasswordScreenWorkers());
                                                    },
                                                    child: FittedBox(
                                                      fit: BoxFit.fill,
                                                      child: Text(
                                                        AppLocalizations.of(context)
                                                            .translate("forgot password?"),
                                                        style: GoogleFonts.lato(
                                                          textStyle: TextStyle(
                                                            color: kMainColor,
                                                            fontWeight: FontWeight.w800,
                                                            fontSize:
                                                            screenWidth * 0.035,
                                                          ),
                                                        ),
                                                      ),
                                                    )),
                                              ),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: TextButton(
                                                    onPressed: () {
                                                      navigateTo(context,
                                                          const ShopRegisterScreen());
                                                    },
                                                    child: FittedBox(
                                                      fit: BoxFit.fill,
                                                      child: Text(
                                                        AppLocalizations.of(context).translate("create account"),
                                                        style: GoogleFonts.lato(
                                                          textStyle: TextStyle(
                                                            color: kMainColor,
                                                            fontWeight: FontWeight.w800,
                                                            fontSize: screenWidth * 0.035,
                                                          ),
                                                        ),
                                                      ),
                                                    )),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: screenHeight * 0.03),
                                          defaultButton(
                                            function: () async {
                                              if (workerFormKey.currentState!.validate()) {
                                                workerFormKey.currentState!.save();
                                                SharedPreferences prefs = await SharedPreferences.getInstance();
                                                deviceToken = prefs.getString("device_token");
                                                UserModel user = UserModel(
                                                    deviceToken: deviceToken,
                                                    password: workerPasswordController.text,
                                                    email: workerEmailController.text);
                                                log("emailController===>>${workerEmailController.text}");
                                                log("passwordController===>>${workerPasswordController.text}");
                                                await BlocProvider.of<AuthCubit>(context).loginWorker(user, context);
                                                //  cuibt.loginWorker(user);
                                                bool isSignInDone = true;

                                                await prefs.setBool("isKeptSignIn", ischecked ?? false);
                                                prefs.setBool("IsSignInDone", isSignInDone);
                                              }
                                            },
                                            text: AppLocalizations.of(context)
                                                .translate("login"),
                                            isUpperCase: true,
                                          ),
                                          SizedBox(height: screenHeight * 0.025),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: screenWidth * 0.06),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  flex: 20,
                                                  child: SocialMediaButton(
                                                      icon: FontAwesomeIcons.google,
                                                      borderColor: Colors.red,
                                                      iconColor: Colors.red,
                                                      text: "",
                                                      textColor: Colors.red,
                                                      onTap: () async {
                                                        try {
                                                          await Provider.of<LoginController>(context, listen: false)
                                                              .googleLogin(context);

                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Login successful with Google'),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          navigateAndFinish(context, const RootView());

                                                        } catch (e,stackTrace) {
                                                          log(e.toString());
                                                          log(stackTrace.toString());
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('Failed to sign in with Google: $e'),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }),
                                                ),
                                                const Spacer(),
                                                Expanded(
                                                  flex: 20,
                                                  child: SocialMediaButton(
                                                      icon: FontAwesomeIcons.facebookF,
                                                      borderColor: Colors.blue.shade900,
                                                      text: "",
                                                      textColor: Colors.blue.shade900,
                                                      onTap: () async {
                                                        try {
                                                          await Provider.of<LoginController>(context, listen: false)
                                                              .facebooklogin(context);

                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Login successful with Facebook'),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          navigateAndFinish(context, const RootView());
                                                        } catch (e,stackTrace) {
                                                          log(e.toString());
                                                          log(stackTrace.toString());
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('Failed to sign in with Facebook: $e'),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Row(
                                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          //   children: [
                                          //     Row(
                                          //       mainAxisAlignment: MainAxisAlignment.start,
                                          //       children: [
                                          //         Checkbox(
                                          //             value: ischecked,
                                          //             activeColor: kMainColor,
                                          //             onChanged: (newbool) async {
                                          //               ischecked = newbool;
                                          //               SharedPreferences prefs = await SharedPreferences.getInstance();
                                          //               prefs.setBool("isKeptSignIn",
                                          //                   ischecked ?? false);
                                          //               setState(() {});
                                          //             }),
                                          //         FittedBox(
                                          //           fit: BoxFit.fitWidth,
                                          //           child: Text(
                                          //             AppLocalizations.of(context).translate("keep sign in"),
                                          //             style: GoogleFonts.lato(
                                          //               textStyle: TextStyle(
                                          //                 color: Colors.black,
                                          //                 fontWeight: FontWeight.w700,
                                          //                 fontSize:
                                          //                     screenWidth * 0.04,
                                          //               ),
                                          //             ),
                                          //           ),
                                          //         ),
                                          //       ],
                                          //     ),
                                          //   ],
                                          // ),
                                        ]),
                                  ),
                                )
                              ]))),
                  ],
                )),
          );
        },
      ),
    );
  }
}
