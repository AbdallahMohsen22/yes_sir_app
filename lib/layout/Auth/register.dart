// ignore_for_file: must_be_immutable

import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../cubits/auth_cubit/auth_cubit.dart';
import '../../models/user_model.dart';
import '../../models/virefy_phone_model.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import 'login.dart';

class ShopRegisterScreen extends StatefulWidget {
  const ShopRegisterScreen({super.key});

  @override
  State<ShopRegisterScreen> createState() => _ShopRegisterScreenState();
}

class _ShopRegisterScreenState extends State<ShopRegisterScreen> {
  // Separate form keys for each tab
  final GlobalKey<FormState> _clientFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _workerFormKey = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  bool? ischecked = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            const CircularProgressIndicator();
          } else if (state is RegAuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.regAuthSuccess),
                backgroundColor: Colors.green,
              ),
            );
            navigateAndFinish(context, const ShopLoginScreen());
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
            log("register error==>> ${state.errorMessage}");
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: kMainColor,
              leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                ),
              ),
              bottom: TabBar(
                tabs: [
                  Tab(
                    text: AppLocalizations.of(context)
                        .translate("register as client"),
                  ),
                  Tab(
                    text: AppLocalizations.of(context)
                        .translate("register as worker"),
                  ),
                ],
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey[300],
              ),
            ),
            backgroundColor: kMainColor,
            body: TabBarView(
              children: [
                // Register as Client
                SingleChildScrollView(
                  child: Form(
                    key: _clientFormKey,
                    child: Column(
                      children: [
                        // FittedBox(
                        //   fit: BoxFit.fill,
                        //   child: Text(
                        //     'Yes Sir',
                        //     style: GoogleFonts.poppins(
                        //       textStyle: TextStyle(
                        //         color: Colors.white,
                        //         letterSpacing: .5,
                        //         fontSize: 45.sp,
                        //         fontWeight: FontWeight.w900,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        const SizedBox(height: 5),
                        Container(
                          width: double.infinity,
                          height: 1000,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(30),
                              topLeft: Radius.circular(30),
                            ),
                            color: Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
                            child: Column(
                              children: [
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.fill,
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .translate("create account"),
                                        style: GoogleFonts.poppins(
                                          textStyle: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                FittedBox(
                                  fit: BoxFit.fill,
                                  child: Text(
                                    AppLocalizations.of(context)
                                        .translate("welcome message"),
                                    style: GoogleFonts.lato(
                                      textStyle: const TextStyle(
                                        color: Color(0xFF7D8FAB),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    controller: nameController,
                                    type: TextInputType.name,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'please enter your name';
                                      }
                                    },
                                    label: AppLocalizations.of(context)
                                        .translate("full name"),
                                    prefix: Icons.person,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    controller: emailController,
                                    type: TextInputType.emailAddress,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'Please enter your email address';
                                      }
                                      final emailRegExp = RegExp(
                                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                      if (!emailRegExp.hasMatch(value)) {
                                        return 'Please enter a valid email address';
                                      }
                                      return null;
                                    },
                                    label: AppLocalizations.of(context).translate("email"),
                                    prefix: Icons.email_outlined,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    controller: phoneController,
                                    type: TextInputType.phone,
                                    validate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your phone number';
                                      }
                                      if (!RegExp(r'^0[0-9]{10}$').hasMatch(value)) {
                                        return 'Please enter a valid phone number';
                                      }
                                      return null;
                                    },
                                    label: AppLocalizations.of(context).translate("phone"),
                                    prefix: Icons.phone,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    isPassword: true,
                                    controller: passwordController,
                                    type: TextInputType.visiblePassword,
                                    suffix: Icons.visibility_off,
                                    validate: (String? value) {
                                      if (value!.isEmpty || value.length < 8) {
                                        return 'password is too short';
                                      }
                                    },
                                    label:
                                    AppLocalizations.of(context).translate("password"),
                                    prefix: Icons.lock_outline,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    isPassword: true,
                                    controller: confirmPasswordController,
                                    type: TextInputType.visiblePassword,
                                    suffix: Icons.visibility_off,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'password is too short';
                                      }
                                    },
                                    label: AppLocalizations.of(context)
                                        .translate("confirm_password"),
                                    prefix: Icons.lock_outline,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                defaultButton(
                                  function: () async {
                                    if (_clientFormKey.currentState!.validate()) {
                                      if (passwordController.text !=
                                          confirmPasswordController.text) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(context)
                                                  .translate("passwords_do_not_match"),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }

                                      if (ischecked != true) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(context)
                                                  .translate("accept_terms_and_conditions"),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }

                                      UserModel user = UserModel(
                                        name: nameController.text,
                                        phone: phoneController.text,
                                        password: passwordController.text,
                                        email: emailController.text,
                                        cityId: "1",
                                        clientId: "1", // Differentiate between client and worker
                                        latitude: "0.33",
                                        longitude: "0.32",
                                      );

                                      await BlocProvider.of<AuthCubit>(context)
                                          .registerUser(user);
                                    }
                                  },
                                  text: AppLocalizations.of(context).translate("register"),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: ischecked,
                                      activeColor: kMainColor,
                                      onChanged: (newbool) {
                                        setState(() {
                                          ischecked = newbool;
                                        });
                                      },
                                    ),
                                    FittedBox(
                                      fit: BoxFit.fitWidth,
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .translate("accept terms"),
                                        style: GoogleFonts.lato(
                                          textStyle: const TextStyle(
                                            color: Color(0xFF7D8FAB),
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FittedBox(
                                  fit: BoxFit.fill,
                                  child: Text(
                                    AppLocalizations.of(context)
                                        .translate("already have acc"),
                                    style: const TextStyle(
                                      color: Color(0xFF7D8FAB),
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  height: 60,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(
                                        CupertinoContextMenu.kOpenBorderRadius),
                                  ),
                                  child: TextButton(
                                    onPressed: () {
                                      navigateTo(context, const ShopLoginScreen());
                                    },
                                    child: FittedBox(
                                      fit: BoxFit.fill,
                                      child: Text(
                                        AppLocalizations.of(context).translate("sign in"),
                                        style: GoogleFonts.poppins(
                                          textStyle: const TextStyle(
                                            color: kMainColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Register as Worker
                SingleChildScrollView(
                  child: Form(
                    key: _workerFormKey,
                    child: Column(
                      children: [
                        // FittedBox(
                        //   fit: BoxFit.fill,
                        //   child: Text(
                        //     'Yes Sir',
                        //     style: GoogleFonts.poppins(
                        //       textStyle: TextStyle(
                        //         color: Colors.white,
                        //         letterSpacing: .5,
                        //         fontSize: 45.sp,
                        //         fontWeight: FontWeight.w900,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        const SizedBox(height: 5),
                        Container(
                          width: double.infinity,
                          height: 1000,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(30),
                              topLeft: Radius.circular(30),
                            ),
                            color: Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
                            child: Column(
                              children: [
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.fill,
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .translate("create account"),
                                        style: GoogleFonts.poppins(
                                          textStyle: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                FittedBox(
                                  fit: BoxFit.fill,
                                  child: Text(
                                    AppLocalizations.of(context)
                                        .translate("welcome message"),
                                    style: GoogleFonts.lato(
                                      textStyle: const TextStyle(
                                        color: Color(0xFF7D8FAB),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    controller: nameController,
                                    type: TextInputType.name,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'please enter your name';
                                      }
                                    },
                                    label: AppLocalizations.of(context)
                                        .translate("full name"),
                                    prefix: Icons.person,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    controller: emailController,
                                    type: TextInputType.emailAddress,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'Please enter your email address';
                                      }
                                      final emailRegExp = RegExp(
                                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                      if (!emailRegExp.hasMatch(value)) {
                                        return 'Please enter a valid email address';
                                      }
                                      return null;
                                    },
                                    label: AppLocalizations.of(context).translate("email"),
                                    prefix: Icons.email_outlined,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    controller: phoneController,
                                    type: TextInputType.phone,
                                    validate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your phone number';
                                      }
                                      if (!RegExp(r'^0[0-9]{10}$').hasMatch(value)) {
                                        return 'Please enter a valid phone number';
                                      }
                                      return null;
                                    },
                                    label: AppLocalizations.of(context).translate("phone"),
                                    prefix: Icons.phone,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    isPassword: true,
                                    controller: passwordController,
                                    type: TextInputType.visiblePassword,
                                    suffix: Icons.visibility_off,
                                    validate: (String? value) {
                                      if (value!.isEmpty || value.length < 8) {
                                        return 'password is too short';
                                      }
                                    },
                                    label:
                                    AppLocalizations.of(context).translate("password"),
                                    prefix: Icons.lock_outline,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: const Color(0xFFE8EFF3),
                                    isPassword: true,
                                    controller: confirmPasswordController,
                                    type: TextInputType.visiblePassword,
                                    suffix: Icons.visibility_off,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'password is too short';
                                      }
                                    },
                                    label: AppLocalizations.of(context)
                                        .translate("confirm_password"),
                                    prefix: Icons.lock_outline,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                defaultButton(
                                  function: () async {
                                    if (_workerFormKey.currentState!.validate()) {
                                      if (passwordController.text !=
                                          confirmPasswordController.text) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(context)
                                                  .translate("passwords_do_not_match"),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }

                                      if (ischecked != true) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(context)
                                                  .translate("accept_terms_and_conditions"),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }

                                      UserModel user = UserModel(
                                        name: nameController.text,
                                        phone: phoneController.text,
                                        password: passwordController.text,
                                        email: emailController.text,
                                        cityId: "1",
                                        clientId: "2", // Differentiate between client and worker
                                        latitude: "0.33",
                                        longitude: "0.32",
                                      );

                                      await BlocProvider.of<AuthCubit>(context)
                                          .registerWorker(user);
                                    }
                                  },
                                  text: AppLocalizations.of(context).translate("register"),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: ischecked,
                                      activeColor: kMainColor,
                                      onChanged: (newbool) {
                                        setState(() {
                                          ischecked = newbool;
                                        });
                                      },
                                    ),
                                    FittedBox(
                                      fit: BoxFit.fitWidth,
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .translate("accept terms"),
                                        style: GoogleFonts.lato(
                                          textStyle: const TextStyle(
                                            color: Color(0xFF7D8FAB),
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FittedBox(
                                  fit: BoxFit.fill,
                                  child: Text(
                                    AppLocalizations.of(context)
                                        .translate("already have acc"),
                                    style: const TextStyle(
                                      color: Color(0xFF7D8FAB),
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  height: 60,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(
                                        CupertinoContextMenu.kOpenBorderRadius),
                                  ),
                                  child: TextButton(
                                    onPressed: () {
                                      navigateTo(context, const ShopLoginScreen());
                                    },
                                    child: FittedBox(
                                      fit: BoxFit.fill,
                                      child: Text(
                                        AppLocalizations.of(context).translate("sign in"),
                                        style: GoogleFonts.poppins(
                                          textStyle: const TextStyle(
                                            color: kMainColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRegisterForm({
    required GlobalKey<FormState> formKey,
    required bool isWorker,
  }) {
    return SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            // FittedBox(
            //   fit: BoxFit.fill,
            //   child: Text(
            //     'Yes Sir',
            //     style: GoogleFonts.poppins(
            //       textStyle: TextStyle(
            //         color: Colors.white,
            //         letterSpacing: .5,
            //         fontSize: 45.sp,
            //         fontWeight: FontWeight.w900,
            //       ),
            //     ),
            //   ),
            // ),
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              height: 1000,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(30),
                  topLeft: Radius.circular(30),
                ),
                color: Colors.white,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        FittedBox(
                          fit: BoxFit.fill,
                          child: Text(
                            AppLocalizations.of(context)
                                .translate("create account"),
                            style: GoogleFonts.poppins(
                              textStyle: const TextStyle(
                                color: Colors.black,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    FittedBox(
                      fit: BoxFit.fill,
                      child: Text(
                        AppLocalizations.of(context)
                            .translate("welcome message"),
                        style: GoogleFonts.lato(
                          textStyle: const TextStyle(
                            color: Color(0xFF7D8FAB),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0xFFE8EFF3),
                      ),
                      child: defaultFormField(
                        fillColor: const Color(0xFFE8EFF3),
                        controller: nameController,
                        type: TextInputType.name,
                        validate: (String? value) {
                          if (value!.isEmpty) {
                            return 'please enter your name';
                          }
                        },
                        label: AppLocalizations.of(context)
                            .translate("full name"),
                        prefix: Icons.person,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFFE8EFF3),
                      ),
                      child: defaultFormField(
                        fillColor: const Color(0xFFE8EFF3),
                        controller: emailController,
                        type: TextInputType.emailAddress,
                        validate: (String? value) {
                          if (value!.isEmpty) {
                            return 'Please enter your email address';
                          }
                          final emailRegExp = RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                          if (!emailRegExp.hasMatch(value)) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                        label: AppLocalizations.of(context).translate("email"),
                        prefix: Icons.email_outlined,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFFE8EFF3),
                      ),
                      child: defaultFormField(
                        fillColor: const Color(0xFFE8EFF3),
                        controller: phoneController,
                        type: TextInputType.phone,
                        validate: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          if (!RegExp(r'^0[0-9]{10}$').hasMatch(value)) {
                            return 'Please enter a valid phone number';
                          }
                          return null;
                        },
                        label: AppLocalizations.of(context).translate("phone"),
                        prefix: Icons.phone,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFFE8EFF3),
                      ),
                      child: defaultFormField(
                        fillColor: const Color(0xFFE8EFF3),
                        isPassword: true,
                        controller: passwordController,
                        type: TextInputType.visiblePassword,
                        suffix: Icons.visibility_off,
                        validate: (String? value) {
                          if (value!.isEmpty || value.length < 8) {
                            return 'password is too short';
                          }
                        },
                        label:
                        AppLocalizations.of(context).translate("password"),
                        prefix: Icons.lock_outline,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFFE8EFF3),
                      ),
                      child: defaultFormField(
                        fillColor: const Color(0xFFE8EFF3),
                        isPassword: true,
                        controller: confirmPasswordController,
                        type: TextInputType.visiblePassword,
                        suffix: Icons.visibility_off,
                        validate: (String? value) {
                          if (value!.isEmpty) {
                            return 'password is too short';
                          }
                        },
                        label: AppLocalizations.of(context)
                            .translate("confirm_password"),
                        prefix: Icons.lock_outline,
                      ),
                    ),
                    const SizedBox(height: 30),
                    defaultButton(
                      function: () async {
                        if (formKey.currentState!.validate()) {
                          if (passwordController.text !=
                              confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)
                                      .translate("passwords_do_not_match"),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (ischecked != true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)
                                      .translate("accept_terms_and_conditions"),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          UserModel user = UserModel(
                            name: nameController.text,
                            phone: phoneController.text,
                            password: passwordController.text,
                            email: emailController.text,
                            cityId: "1",
                            clientId: isWorker ? "2" : "1", // Differentiate between client and worker
                            latitude: "0.33",
                            longitude: "0.32",
                          );

                          await BlocProvider.of<AuthCubit>(context)
                              .registerUser(user);
                        }
                      },
                      text: AppLocalizations.of(context).translate("register"),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: ischecked,
                          activeColor: kMainColor,
                          onChanged: (newbool) {
                            setState(() {
                              ischecked = newbool;
                            });
                          },
                        ),
                        FittedBox(
                          fit: BoxFit.fitWidth,
                          child: Text(
                            AppLocalizations.of(context)
                                .translate("accept terms"),
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                color: Color(0xFF7D8FAB),
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.fill,
                      child: Text(
                        AppLocalizations.of(context)
                            .translate("already have acc"),
                        style: const TextStyle(
                          color: Color(0xFF7D8FAB),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      height: 60,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(
                            CupertinoContextMenu.kOpenBorderRadius),
                      ),
                      child: TextButton(
                        onPressed: () {
                          navigateTo(context, const ShopLoginScreen());
                        },
                        child: FittedBox(
                          fit: BoxFit.fill,
                          child: Text(
                            AppLocalizations.of(context).translate("sign in"),
                            style: GoogleFonts.poppins(
                              textStyle: const TextStyle(
                                color: kMainColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}