import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yes_sir/shared/shared/constants.dart';


import '../../services/forgot_password_services.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import 'login.dart';

class ForgotPasswordScreenWorkers extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  ForgotPasswordScreenWorkers({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker == true ? kMainColorWorker : kMainColor,
        centerTitle: true,
        title: Text(AppLocalizations.of(context).translate("reset password")),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).translate("reset pass info"),
                  style: const TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20.h),
                TextFormField(
                  controller: emailController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context).translate("email_is_required");
                    }
                    bool emailValid = RegExp(
                      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                    ).hasMatch(value);

                    if (!emailValid) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).translate("email"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                    width: double.infinity,
                    child: defaultButton(
                      buttonColor: worker == true ? kMainColorWorker : kMainColor,
                      function: () {
                        final formState = _formKey.currentState;
                        if (formState != null && formState.validate()) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: kMainColor,
                              content: Text(AppLocalizations.of(context)
                                  .translate("confirmation code sent")),
                              duration: const Duration(seconds: 3),
                            ),
                          );
                          navigateTo(
                              context,
                              ChangePasswordScreenWorkers(
                                email: emailController.text,
                              ));
                          resetPasswordServiceWorkers(emailController.text);
                        }
                      },
                      text: AppLocalizations.of(context).translate("next"),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChangePasswordScreenWorkers extends StatefulWidget {
  final String email;

  const ChangePasswordScreenWorkers({super.key, required this.email});

  @override
  State<ChangePasswordScreenWorkers> createState() => _ChangePasswordScreenWorkersState();
}

class _ChangePasswordScreenWorkersState extends State<ChangePasswordScreenWorkers> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController currentPasswordController =
  TextEditingController();

  final TextEditingController newPasswordController = TextEditingController();

  final TextEditingController codeController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    emailController.text = widget.email;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker == true ? kMainColorWorker : kMainColor,
        title: Text(
          AppLocalizations.of(context).translate("change password"),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).translate("enter new pass"),
                  style: const TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20.h),
                TextFormField(
                  controller: emailController,
                  obscureText: false,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).translate("email"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter new password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20.h),
                TextFormField(
                  controller: codeController,
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context).translate("confirm code"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter confirmation code';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20.h),
                TextFormField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context).translate("new password"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter new password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20.h),
                TextFormField(
                  controller: currentPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText:
                    AppLocalizations.of(context).translate("new password"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter new password again';
                    }
                    if (value != newPasswordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20.h),
                SizedBox(
                    width: double.infinity,
                    child: defaultButton(
                      buttonColor: worker == true ? kMainColorWorker : kMainColor,
                      function: () async {
                        print(codeController.text);
                        if (_formKey.currentState!.validate()) {
                          CheckCode checkCode = CheckCode(
                            email: emailController.text,
                            code: codeController.text,
                            password: newPasswordController.text,
                            password_confirmation: currentPasswordController.text,
                          );

                          try {
                            final response = await checkCodeServiceWorkers(checkCode);
                            if (!response.containsKey('errors')) {
                              navigateTo(context, const ShopLoginScreen());
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: kMainColor,
                                  content: Text(AppLocalizations.of(context)
                                      .translate("password changed")),
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(response['errors']['code'][0]),
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.red,
                                content: Text('An error occurred'),
                                duration: Duration(seconds: 3),
                              ),
                            );
                          }
                        }
                      },
                      text: AppLocalizations.of(context).translate("change"),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
