import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/Auth/forgot_password_screen_worker.dart';
import '../../../cubits/lang_cubit/lang_cubit.dart';
import '../../../cubits/profile_cubit/profile_cubit.dart';
import '../../../cubits/theme_cubit/theme_cubit.dart';
import '../../../models/enums/theme_state.dart';
import '../../../shared/shared/app_localization.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../Auth/forgot_password_screen_clients.dart';
import '../../Auth/login.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;
  bool isTurnedOn = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
    log("IS Worker??? $worker");
  }

  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isDark = prefs.getBool("isDarkMode");
    setState(() {
      _isDarkMode = isDark ?? false;
    });
    print("Loaded theme: ${_isDarkMode ? "Dark Mode" : "Light Mode"}");

    BlocProvider.of<ThemeCubit>(context).changeTheme(
      _isDarkMode ? ThemeStat.Dark : ThemeStat.Light,
    );
  }

  Future<void> _saveTheme(bool isDark) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isDarkMode", isDark);
    print("Saved theme: ${isDark ? "Dark Mode" : "Light Mode"}");
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker==true ? kMainColorWorker : kMainColor,
        title: Text(
          AppLocalizations.of(context).translate("settings"),
          style: GoogleFonts.lato(
            textStyle: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 25.sp,
            ),
          ),
        ),
        leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenSize.width * 0.03),
        child: ListView(
          children: [
            SettingsSection(
              icon: Icons.more,
              sectionName: AppLocalizations.of(context).translate("more"),
              sectionWidgetOne: Column(
                children: [
                  Column(
                    children: [
                      token != null ? InkWell(
                        onTap: () {
                          worker == false ?
                          navigateTo(context, ForgotPasswordScreenClients()) :
                          navigateTo(context, ForgotPasswordScreenWorkers());
                        },
                        child: ListTile(
                          trailing: Icon(Icons.chevron_right,
                              size: screenSize.width * 0.05),
                          title: Text(
                            AppLocalizations.of(context)
                                .translate("change password"),
                            style: TextStyle(fontSize: 20.sp,),
                          ),
                        ),
                      ) : Container(),

                    ],
                  ),
                  ListTile(
                    trailing: const FittedBox(
                      child: Row(
                        children: [
                          LanguageSwitcher()
                        ],
                      ),
                    ),
                    title: Text(
                      AppLocalizations.of(context).translate("language"),
                      style: TextStyle(fontSize: 20.sp),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(
                      AppLocalizations.of(context).translate("dark mode"),
                      style: TextStyle(fontSize: 20.sp),
                    ),
                    value: _isDarkMode,
                    onChanged: (bool value) {
                      setState(() {
                        _isDarkMode = value;
                      });
                      BlocProvider.of<ThemeCubit>(context).changeTheme(
                        value ? ThemeStat.Dark : ThemeStat.Light,
                      );
                      _saveTheme(value);
                    },
                  ),
                  // InkWell(
                  //   onTap: () {
                  //     // Delete Account Api
                  //
                  //     showDialog(
                  //       context: context,
                  //       builder: (BuildContext context) {
                  //         return AlertDialog(
                  //           title: Text(AppLocalizations.of(context).translate('delete_profile')),
                  //           content: Text(AppLocalizations.of(context).translate('confirm_delete_profile')),
                  //           actions: [
                  //             TextButton(
                  //               onPressed: () {
                  //                 Navigator.of(context).pop(); // Close the dialog without any action
                  //               },
                  //               child: Text(AppLocalizations.of(context).translate('no')),
                  //             ),
                  //             TextButton(
                  //               onPressed: () {
                  //                 Navigator.of(context).pop(); // Close the dialog
                  //                 BlocProvider.of<ProfileCubit>(context).deleteProfile();
                  //               },
                  //               child: Text(AppLocalizations.of(context).translate('yes')),
                  //             ),
                  //
                  //           ],
                  //         );
                  //       },
                  //     );
                  //   },
                  //   child: ListTile(
                  //     trailing: FittedBox(
                  //       child: Row(
                  //         children: [
                  //           Icon(Icons.chevron_right,
                  //               size: screenSize.width * 0.05)
                  //         ],
                  //       ),
                  //     ),
                  //     title: Text(
                  //       AppLocalizations.of(context).translate("Delete"),
                  //       style: TextStyle(
                  //         color: Colors.red,
                  //         fontSize: 19.sp,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  token != null ? BlocConsumer<ProfileCubit, ProfileState>(
                    listener: (context, state) {
                      if (state is ProfileDeletedSuccess) {
                        log("User logged out and profile deleted");
                        navigateAndFinish(context, const ShopLoginScreen());
                      } else if (state is ProfileDeletedFailed) {
                        showToast(
                          text: AppLocalizations.of(context).translate('failed_to_delete_profile'),
                          state: ToastStates.ERROR,
                        );
                      }
                    },
                    builder: (context, state) {
                      return state is ProfileLoading
                          ? const CupertinoActivityIndicator()
                          : InkWell(
                        onTap: () {
                          // Delete Account Api
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text(AppLocalizations.of(context).translate('delete_account')),
                                content: Text(AppLocalizations.of(context).translate('confirm_delete_profile')),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop(); // Close the dialog without any action
                                    },
                                    child: Text(AppLocalizations.of(context).translate('no')),
                                  ),
                                  TextButton(
                                    onPressed: () async{
                                      Navigator.of(context).pop(); // Close the dialog
                                      await BlocProvider.of<ProfileCubit>(context).deleteProfile();
                                    },
                                    child: Text(AppLocalizations.of(context).translate('yes')),
                                  ),

                                ],
                              );
                            },
                          );
                        },
                        child: ListTile(
                          trailing: FittedBox(
                            child: Row(
                              children: [
                                Icon(Icons.chevron_right,
                                    size: screenSize.width * 0.05)
                              ],
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context).translate("delete_account"),
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 20.sp,
                            ),
                          ),
                        ),
                      );
                    },
                  ) : Container(),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsSection extends StatelessWidget {
  const SettingsSection(
      {super.key,
      required this.icon,
      this.sectionWidgetOne,
      required this.sectionName,
      this.sectionWidgetTow,
      this.sectionWidgetThree,
      this.sectionWidgetFour});
  final IconData icon;
  final String sectionName;
  final Widget? sectionWidgetOne,
      sectionWidgetTow,
      sectionWidgetThree,
      sectionWidgetFour;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Container(
          //   padding: EdgeInsets.all(screenSize.width * 0.04),
          //   decoration: BoxDecoration(
          //     borderRadius: BorderRadius.circular(8),
          //     border: Border(
          //         bottom: BorderSide(color: Colors.grey.shade300, width: 1)),
          //   ),
          //   child: Row(
          //     children: [
          //       Icon(
          //         icon,
          //         color: worker==true ? kMainColorWorker : kMainColor,
          //         size: screenSize.width * 0.055,
          //       ),
          //       SizedBox(
          //         width: screenSize.width * 0.04,
          //       ),
          //       Text(
          //         sectionName,
          //         style: TextStyle(
          //             fontSize: 22.sp,
          //             fontWeight: FontWeight.bold),
          //       )
          //     ],
          //   ),
          // ),
          SizedBox(
            height: screenSize.height * 0.03,
          ),
          sectionWidgetOne ?? const SizedBox(),
          sectionWidgetTow ?? const SizedBox(),
          sectionWidgetThree ?? const SizedBox(),
          sectionWidgetFour ?? const SizedBox(),
        ],
      ),
    );
  }
}

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return IconButton(
      icon: Icon(Icons.translate_outlined, size: screenSize.width * 0.06),
      onPressed: () => _showLanguageDialog(context),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16), // Add some padding around the dialog
          child: Container(
            width: screenSize.width * 0.9, // 90% of screen width
            height: screenSize.height * 0.5, // 50% of screen height
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 30, 16, 30),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFCEBEB),
                      shape: BoxShape.circle,
                    ),
                    alignment: const AlignmentDirectional(0, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(0),
                      child: const Icon(
                        Icons.translate_outlined,
                        size: 52,
                        color: kMainColor,
                      ),
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).translate("select_language"),
                    textAlign: TextAlign.center,
                    //minFontSize: 22,
                    style: TextStyle(
                      fontFamily: 'SF UI Font',
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 24,
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () async {
                            String langCode = "en";
                            SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                            await prefs.setString("langCode", langCode);
                            context.read<LangCubit>().changeLanguage(langCode);
                            language = langCode;
                            Phoenix.rebirth(context);
                            Navigator.pop(context);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                            backgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Text(
                            'English',
                            style: TextStyle(
                              fontFamily: 'SF UI Font',
                              color: Theme.of(context).primaryColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextButton(
                          onPressed: () async {
                            String langCode = "ar";
                            SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                            await prefs.setString("langCode", langCode);
                            context.read<LangCubit>().changeLanguage(langCode);
                            language = langCode;
                            Phoenix.rebirth(context);
                            Navigator.pop(context);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                            backgroundColor: kMainColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'العربية',
                            style: TextStyle(
                              fontFamily: 'SF UI Font',
                              color: Theme.of(context).cardColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
