import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yes_sir/cubits/contact_us_cubit/contact_us_cubit.dart';
import 'package:yes_sir/cubits/contact_us_cubit/contact_us_state.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../../cubits/profile_cubit/profile_cubit.dart';
import '../../Auth/login.dart';
import '../../Auth/register.dart';

class ContactUs extends StatelessWidget {
  const ContactUs({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker==true ? kMainColorWorker : kMainColor,
        title: Text(AppLocalizations.of(context).translate("contact_us")),
      ),
      body: BlocProvider(
        create: (context) => ContactUsCubit(Dio()),
        child: BlocConsumer<ContactUsCubit, ContactUsState>(
          listener: (context, state) {
            if (state is ContactUsSuccess) {
              showToast(
                text: state.response["msg"],
                state: ToastStates.SUCCESS,
              );

            } else if (state is ContactUsFailure) {
              showToast(
                text: state.error,
                state: ToastStates.ERROR,
              );
            }
          },
          builder: (context, state) {
            return BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, profileState) {
                if (profileState is ProfileSuccess) {
                  final profile = profileState.profile.data!;
                  return SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.h),
                      child: ContactUsForm(
                        profileId: profile.id,
                        profileName: profile.name,
                        profileEmail: profile.email,
                        profilePhone: profile.phone
                      ),
                    ),
                  );
                } else if (profileState is ProfileLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            defaultButton(
                              height: MediaQuery.of(context).size.height * 0.059,
                              width: MediaQuery.of(context).size.width * 0.5,
                              function: () async {
                                navigateTo(context, const ShopLoginScreen());
                              },
                              text: AppLocalizations.of(context).translate("login"),
                              isUpperCase: true,
                            ),
                            SizedBox(height: MediaQuery.of(context).size.height * 0.015),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.5,
                              height: MediaQuery.of(context).size.height * 0.055,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(color: kMainColor),
                                  borderRadius: BorderRadius.circular(CupertinoContextMenu.kOpenBorderRadius),
                                ),
                                child: TextButton(
                                  onPressed: () {
                                    navigateTo(context, const ShopRegisterScreen());
                                  },
                                  child: FittedBox(
                                    fit: BoxFit.fill,
                                    child: Text(
                                      AppLocalizations.of(context).translate("create account"),
                                      style: GoogleFonts.poppins(
                                        textStyle: TextStyle(
                                          color: kMainColor,
                                          fontSize: MediaQuery.of(context).size.width * 0.04,
                                          fontWeight: FontWeight.w900,
                                        ),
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
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }
}

class ContactUsForm extends StatefulWidget {
  final int? profileId;
  final String? profileName;
  final String? profileEmail;
  final String? profilePhone;

  const ContactUsForm({super.key, this.profileId, this.profileName, this.profileEmail, this.profilePhone, });

  @override
  _ContactUsFormState createState() => _ContactUsFormState();
}

class _ContactUsFormState extends State<ContactUsForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();


  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final contactUsCubit = context.read<ContactUsCubit>();

      if (client == true) {
        contactUsCubit.contactUsClient(
          clientId: widget.profileId!, // Replace with actual client ID
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          title: _titleController.text,
          body: _bodyController.text,
        );
        log("clientId==>>${widget.profileId}");
      } else {
        contactUsCubit.contactUsWorker(
          workerId: widget.profileId!, // Replace with actual worker ID
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          title: _titleController.text,
          body: _bodyController.text,
        );
        log("workerId==>>${widget.profileId}");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [

          // Name Field
          TextFormField(
            controller: _nameController..text = widget.profileName ?? "",
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate("full name"),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "This field is required";
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),
          // Email Field
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            controller: _emailController..text = widget.profileEmail ?? "",
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate("email"),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "This field is required";
              }
              if (!value.contains("@")) {
                return AppLocalizations.of(context).translate("invalid_email");
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),
          // Phone Field
          TextFormField(
            keyboardType: TextInputType.phone,
            controller: _phoneController..text = widget.profilePhone ?? "",
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate("phone"),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "This field is required";
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),
          // Title Field
          TextFormField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate("title"),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "This field is required";
              }
              if (value.length < 10) {
                return "Title must be at least 10 characters";
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),

          // Body Field
          TextFormField(
            controller: _bodyController,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context).translate("message"),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "This field is required";
              }
              if (value.length < 20) {
                return "Message must be at least 20 characters";
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),

          // Submit Button
          defaultButton(
            buttonColor: worker==true ? kMainColorWorker : kMainColor,
              function: _submitForm,
              text: AppLocalizations.of(context).translate("submit")
          ),
        ],
      ),
    );
  }
}