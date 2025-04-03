import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/about_us_cubit/about_us_cubit.dart';
import 'package:yes_sir/cubits/rates_cubit_client/rates_cubit_client.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/contact_us.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/my_profile.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/rates_client.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/rates_worker.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/settings_screen.dart';
import 'package:yes_sir/layout/root_view.dart';
import 'package:yes_sir/shared/shared/assets.dart';
import '../../cubits/cart_cubit/cart_cubit.dart';
import '../../cubits/profile_cubit/profile_cubit.dart';
import '../../models/user_model.dart';
import '../../services/logout_service.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';
import '../Auth/login.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsAndProfileScreen extends StatefulWidget {
  const SettingsAndProfileScreen({super.key});

  @override
  State<SettingsAndProfileScreen> createState() =>
      _SettingsAndProfileScreenState();
}

class _SettingsAndProfileScreenState extends State<SettingsAndProfileScreen> {
  bool? isSignInDone;

  @override
  void initState() {
    super.initState();
    loadsignIn();
    log("IS User worker??? $worker");
    worker ==true ?
    BlocProvider.of<ProfileCubit>(context).getProfileWorker() :
    BlocProvider.of<ProfileCubit>(context).getProfileClient();
  }

  loadsignIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isSignInDone = prefs.getBool("IsSignInDone") ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker==true ? kMainColorWorker : kMainColor,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppLocalizations.of(context).translate("profile and settings"),
            style: GoogleFonts.lato(
              textStyle: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 25,
                fontFamily: 'SF UI Font',
              ),
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            navigateTo(context, const RootView());
          },
        ),
      ),
      body: BlocProvider(
        create: (context) => AboutUsCubit()..getAboutUs(),
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileSuccess) {
              final profile = state.profile.data!;
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding:  EdgeInsets.symmetric(vertical: 5.h,horizontal: 5.h),
                      child: Column(
                        children: [
                          buildProfileHeader(
                            name: profile.name,
                            email: profile.email,
                            phone: profile.phone,
                            photo: profile.photo,
                            cityId: profile.cityId.toString(),
                            lng: profile.longitude.toString(),
                            lat: profile.latitude.toString(),
                            tradeId: profile.tradeId,
                              idNumber: profile.idNumber,
                            wallet: profile.wallet.toString()
                          ),
                          _buildSettingsList(constraints.maxWidth),

                        ],
                      ),
                    ),
                  );
                },
              );
            } else if (state is ProfileLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return BlocConsumer<AboutUsCubit,AboutUsState>(
                    listener: (context,state){},
                    builder: (context,state){
                      if(state is AboutUsSuccess) {
                        final aboutUs = state.about.data;
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.h,vertical: 40.h),
                          child: Column(
                            children: [
                              token != null ? _buildSettingItem(
                                icon: Icons.person,
                                label: AppLocalizations.of(context).translate("my profile"),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const MyProfileScreen()),
                                  );
                                },
                              ) : Container(),
                              worker ==true ?
                              _buildSettingItem(
                                icon: FontAwesomeIcons.solidStar,
                                label: AppLocalizations.of(context).translate("my_rates"),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const RatesWorkerScreen()),
                                  );
                                },
                              )
                                  :
                              _buildSettingItem(
                                icon: FontAwesomeIcons.solidStar,
                                label: AppLocalizations.of(context).translate("my_rates"),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const RatesClientScreen()),
                                  );
                                },
                              ),
                              // _buildSettingItem(
                              //   icon: Icons.location_on,
                              //   label: AppLocalizations.of(context).translate("my addresses"),
                              //   onTap: () {
                              //     Navigator.push(
                              //       context,
                              //       MaterialPageRoute(builder: (context) => const AddresessScreen()),
                              //     );
                              //   },
                              // ),
                              _buildSettingItem(
                                icon: Icons.settings,
                                label: AppLocalizations.of(context).translate("settings"),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
                                  );
                                },
                              ),
                              _buildSettingItem(
                                icon: Icons.chat_bubble,
                                label: AppLocalizations.of(context).translate("contact_us"),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const ContactUs()),
                                  );
                                },
                              ),
                              token != null ? _buildSettingItem(
                                icon: Icons.logout,
                                label: AppLocalizations.of(context).translate("signout"),
                                onTap: () async {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      final screenSize = MediaQuery.of(context).size;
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
                                                    child: Icon(
                                                      Icons.exit_to_app_rounded,
                                                      size: 52,
                                                      color: Theme.of(context).primaryColor,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  AppLocalizations.of(context).translate("are_you_need_to_logout"),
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
                                                          try {
                                                            await logoutService();
                                                            SharedPreferences prefs = await SharedPreferences.getInstance();
                                                            await prefs.remove('token');
                                                            await prefs.setBool('IsSignInDone', false);
                                                            await prefs.remove('name');
                                                            await prefs.remove('email');
                                                            await prefs.setBool("isKeptSignIn", false);
                                                            await prefs.remove('currency');
                                                            await prefs.remove('city_id');
                                                            await prefs.remove('country_id');
                                                            await prefs.remove('worker');
                                                            await prefs.remove('client');
                                                            context.read<CartCubit>().clearCart();

                                                            navigateAndFinish(context, const ShopLoginScreen());
                                                            token = prefs.getString('token');
                                                            log("token removed. Sign out success");
                                                            log("token===>> $token");
                                                          } catch (e) {}
                                                        },
                                                        style: TextButton.styleFrom(
                                                          padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                                                          backgroundColor: Colors.red,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(16),
                                                            side: BorderSide(
                                                              color: Theme.of(context).primaryColor,
                                                              width: 1,
                                                            ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Confirm',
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
                                                          Navigator.pop(context);
                                                        },
                                                        style: TextButton.styleFrom(
                                                          padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                                                          backgroundColor: Theme.of(context).primaryColor,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(16),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Cancel',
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

                                },
                              ) : _buildSettingItem(
                                icon: Icons.logout,
                                label: AppLocalizations.of(context).translate("sign in"),
                                onTap: ()  {
                                  navigateAndFinish(context, const ShopLoginScreen());
                                },
                              ) ,

                              SizedBox(height: 15.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                    onTap: () => launch("${aboutUs!.facebook}"),
                                    child: Image.asset(
                                      AppAssets.facebook,
                                      height: 40,
                                      width: 40,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => launch("${aboutUs!.instagram}"),
                                    child: Image.asset(
                                      AppAssets.instagram,
                                      height: 40,
                                      width: 40,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => launch("${aboutUs!.whatsapp}",),
                                    child: Image.asset(
                                      AppAssets.whatsapp,
                                      height: 40,
                                      width: 40,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => launch("${aboutUs!.website}",),
                                    child: Image.asset(
                                      AppAssets.youtube,
                                      height: 50,
                                      width: 50,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                            ],
                          ),
                        );
                      } else{
                        return Container();
                      }
                    },
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }

  Widget buildProfileHeader({
    required String? name,
    required String? email,
    required String? phone,
    required String? photo,
    required String? cityId,
    required String? lng,
    required String? lat,
    required int? tradeId,
    required String? idNumber,
    required String? wallet,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.h, vertical: 5.h),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey.shade300,
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: photo ?? '',
                    placeholder: (context, url) => const CupertinoActivityIndicator(
                      color: Colors.blueAccent,
                    ),
                    errorWidget: (context, url, error) => const Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.grey,
                    ),
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () async {
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

                    if (image != null) {
                      worker == true
                          ? context.read<ProfileCubit>().updateProfileWorker(
                        UserModel(
                          name: name,
                          email: email,
                          phone: phone,
                          cityId: cityId,
                          latitude: lat,
                          longitude: lng,
                          tradeId: tradeId.toString(),
                          idNumber: idNumber.toString(),
                        ),
                        image.path,
                      )
                          : context.read<ProfileCubit>().updateProfileClient(
                        UserModel(
                          name: name,
                          email: email,
                          phone: phone,
                          cityId: cityId,
                          latitude: lat,
                          longitude: lng,
                        ),
                        image.path,
                      );
                    }
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name ?? "Name",
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            email ?? 'example@email.com',
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.black,
                fontSize: 14,
              ),
            ),
          ),

          // Add the rating summary here
          BlocBuilder<RatesCubitClient, RatesStateClient>(
            builder: (context, state) {
              if (state is RatesLoaded) {
                // Calculate average rating
                final averageRating = state.rates.isNotEmpty
                    ? state.rates.map((r) => r.rate).reduce((a, b) => a + b) / state.rates.length
                    : 0.0;

                return RatingSummaryWidget(
                  averageRating: averageRating,
                  totalRatings: state.rates.length,
                );
              }
              return const SizedBox.shrink();
            },
          ),

          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                AppLocalizations.of(context).translate("wallet"),
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                wallet ?? '0.0',
                style: GoogleFonts.poppins(
                  textStyle: const TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSettingsList(double maxWidth) {
    return BlocConsumer<AboutUsCubit,AboutUsState>(
      listener: (context,state){},
      builder: (context,state){
        if(state is AboutUsSuccess) {
          final aboutUs = state.about.data;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: maxWidth * 0.04,vertical: 1.h),
            child: Column(
              children: [
                token != null ? _buildSettingItem(
                  icon: Icons.person,
                  label: AppLocalizations.of(context).translate("my profile"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyProfileScreen()),
                    );
                  },
                ) : Container(),
                worker ==true ?
                _buildSettingItem(
                  icon: FontAwesomeIcons.solidStar,
                  label: AppLocalizations.of(context).translate("my_rates"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RatesWorkerScreen()),
                    );
                  },
                )
                    :
                _buildSettingItem(
                  icon: FontAwesomeIcons.solidStar,
                  label: AppLocalizations.of(context).translate("my_rates"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RatesClientScreen()),
                    );
                  },
                ),
                // _buildSettingItem(
                //   icon: Icons.location_on,
                //   label: AppLocalizations.of(context).translate("my addresses"),
                //   onTap: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(builder: (context) => const AddresessScreen()),
                //     );
                //   },
                // ),
                _buildSettingItem(
                  icon: Icons.settings,
                  label: AppLocalizations.of(context).translate("settings"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SettingsScreen()),
                    );
                  },
                ),
                _buildSettingItem(
                  icon: Icons.chat_bubble,
                  label: AppLocalizations.of(context).translate("contact_us"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ContactUs()),
                    );
                  },
                ),
                token != null ? _buildSettingItem(
                  icon: Icons.logout,
                  label: AppLocalizations.of(context).translate("signout"),
                  onTap: () async {
                    showDialog(
                      context: context,
                      builder: (context) {
                        final screenSize = MediaQuery.of(context).size;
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
                                        Icons.exit_to_app_rounded,
                                        size: 52,
                                        color: kMainColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("are_you_need_to_logout"),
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
                                            try {
                                              await logoutService();
                                              SharedPreferences prefs = await SharedPreferences.getInstance();
                                              await prefs.remove('token');
                                              await prefs.setBool('IsSignInDone', false);
                                              await prefs.remove('name');
                                              await prefs.remove('email');
                                              await prefs.setBool("isKeptSignIn", false);
                                              await prefs.remove('currency');
                                              await prefs.remove('city_id');
                                              await prefs.remove('country_id');
                                              await prefs.remove('worker');
                                              await prefs.remove('client');
                                              context.read<CartCubit>().clearCart();

                                              navigateAndFinish(context, const ShopLoginScreen());
                                              token = prefs.getString('token');
                                              log("token removed. Sign out success");
                                              log("token===>> $token");
                                            } catch (e) {}
                                          },
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                                            backgroundColor: kMainColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16),
                                              side: const BorderSide(
                                                color: kMainColor,
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                          child: const Text(
                                            'Confirm',
                                            style: TextStyle(
                                              fontFamily: 'SF UI Font',
                                              color: Colors.white,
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
                                            'Cancel',
                                            style: TextStyle(
                                              fontFamily: 'SF UI Font',
                                              color: Theme.of(context).primaryColor,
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

                  },
                ) : _buildSettingItem(
                  icon: Icons.logout,
                  label: AppLocalizations.of(context).translate("sign in"),
                  onTap: ()  {
                    navigateAndFinish(context, const ShopLoginScreen());
                  },
                ) ,

                SizedBox(height: 15.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      onTap: () => launch("${aboutUs!.facebook}"),
                      child: Image.asset(
                        AppAssets.facebook,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    InkWell(
                      onTap: () => launch("${aboutUs!.instagram}"),
                      child: Image.asset(
                        AppAssets.instagram,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    InkWell(
                      onTap: () => launch("${aboutUs!.whatsapp}",),
                      child: Image.asset(
                        AppAssets.whatsapp,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    InkWell(
                      onTap: () => launch("${aboutUs!.website}",),
                      child: Image.asset(
                        AppAssets.youtube,
                        height: 50,
                        width: 50,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

              ],
            ),
          );
        } else{
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: maxWidth * 0.04,vertical: 20.h),
            child: Column(
              children: [
                _buildSettingItem(
                  icon: Icons.person,
                  label: AppLocalizations.of(context).translate("my profile"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyProfileScreen()),
                    );
                  },
                ),
                worker ==true ?
                _buildSettingItem(
                  icon: FontAwesomeIcons.solidStar,
                  label: AppLocalizations.of(context).translate("my_rates"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RatesWorkerScreen()),
                    );
                  },
                )
                    :
                _buildSettingItem(
                  icon: FontAwesomeIcons.solidStar,
                  label: AppLocalizations.of(context).translate("my_rates"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RatesClientScreen()),
                    );
                  },
                ),

                // _buildSettingItem(
                //   icon: Icons.location_on,
                //   label: AppLocalizations.of(context).translate("my addresses"),
                //   onTap: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(builder: (context) => const AddresessScreen()),
                //     );
                //   },
                // ),
                _buildSettingItem(
                  icon: Icons.settings,
                  label: AppLocalizations.of(context).translate("settings"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SettingsScreen()),
                    );
                  },
                ),
                _buildSettingItem(
                  icon: Icons.chat_bubble,
                  label: AppLocalizations.of(context).translate("contact_us"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ContactUs()),
                    );
                  },
                ),
                _buildSettingItem(
                  icon: Icons.logout,
                  label: AppLocalizations.of(context).translate("signout"),
                  onTap: () async {
                    showDialog(
                      context: context,
                      builder: (context) {
                        final screenSize = MediaQuery.of(context).size;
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
                                      child: Icon(
                                        Icons.exit_to_app_rounded,
                                        size: 52,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("are_you_need_to_logout"),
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
                                            try {
                                              await logoutService();
                                              SharedPreferences prefs = await SharedPreferences.getInstance();
                                              await prefs.remove('token');
                                              await prefs.setBool('IsSignInDone', false);
                                              await prefs.remove('name');
                                              await prefs.remove('email');
                                              await prefs.setBool("isKeptSignIn", false);
                                              context.read<CartCubit>().clearCart();

                                              navigateAndFinish(context, const ShopLoginScreen());
                                              token = prefs.getString('token');
                                              log("token removed. Sign out success");
                                              log("token===>> $token");
                                            } catch (e) {}
                                          },
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                                            backgroundColor: Colors.red,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16),
                                              side: BorderSide(
                                                color: Theme.of(context).primaryColor,
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            'Confirm',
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
                                            Navigator.pop(context);
                                          },
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
                                            backgroundColor: Theme.of(context).primaryColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                          ),
                                          child: Text(
                                            'Cancel',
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

                  },
                ),

                const SizedBox(height: 50),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      //onTap: () => launch("https://www.facebook.com/bookinglab1"),
                      child: Image.asset(
                        AppAssets.facebook,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    InkWell(
                      //onTap: () => launch("https://www.instagram.com/booking.lab/"),
                      child: Image.asset(
                        AppAssets.instagram,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    InkWell(
                      //onTap: () => launch("https://www.youtube.com/channel/UC9WM6s5L_CFwLnTRyjaL7ng",),
                      child: Image.asset(
                        AppAssets.whatsapp,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    InkWell(
                      //onTap: () => launch("https://www.youtube.com/channel/UC9WM6s5L_CFwLnTRyjaL7ng",),
                      child: Image.asset(
                        AppAssets.youtube,
                        height: 40,
                        width: 40,
                      ),
                    ),

                  ],
                ),
                const SizedBox(height: 10),

              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin:  EdgeInsets.symmetric(vertical: 5.h),
        padding:  EdgeInsets.all(12.h),
        decoration: BoxDecoration(
          color: worker==true ? kMainColorWorker : kMainColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.poppins(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'SF UI Font',
                ),
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
          ],
        ),
      ),
    );
  }
}

class RatingSummaryWidget extends StatelessWidget {
  final double averageRating;
  final int totalRatings;

  const RatingSummaryWidget({
    super.key,
    required this.averageRating,
    required this.totalRatings,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Star rating display
          Row(
            children: List.generate(5, (index) {
              return Icon(
                index < averageRating.floor()
                    ? Icons.star
                    : (index < averageRating ? Icons.star_half : Icons.star_border),
                color: Colors.amber,
                size: 20,
              );
            }),
          ),
          const SizedBox(width: 8),
          // Rating text
          Text(
            '${averageRating.toStringAsFixed(1)} (${totalRatings.toString()})',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}