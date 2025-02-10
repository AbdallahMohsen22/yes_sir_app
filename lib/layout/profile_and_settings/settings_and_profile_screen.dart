import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/addresses_screen.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/my_profile.dart';
import 'package:yes_sir/layout/profile_and_settings/widgets/settings_screen.dart';
import '../../cubits/cart_cubit/cart_cubit.dart';
import '../../cubits/profile_cubit/profile_cubit.dart';
import '../../models/user_model.dart';
import '../../services/logout_service.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';
import '../Auth/login.dart';
import '../chat/chat_screen.dart';
import '../orders/orders_screen.dart';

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
    context.read<ProfileCubit>().getProfile();
  }

  loadsignIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isSignInDone = prefs.getBool("IsSignInDone") ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kMainColor,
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
        ),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileSuccess) {
              final profile = state.profile.data!;

              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding:  EdgeInsets.symmetric(vertical: 20.h,horizontal: 5.h),
                      child: Column(
                        children: [
                          // _buildProfileHeader(
                          //   name: profile.name,
                          //   email: profile.email,
                          //   phone: profile.phone,
                          //   photo: profile.photo,
                          //   maxWidth: constraints.maxWidth,
                          // ),
                          _buildSettingsList(constraints.maxWidth),
                        ],
                      ),
                    ),
                  );
                },
              );
            } else if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildProfileHeader(
                          name: "Name",
                          email: "Email",
                          phone: "Phone",
                          photo: "",
                          maxWidth: constraints.maxWidth,
                        ),
                        _buildSettingsList(constraints.maxWidth),
                      ],
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader({
    required String? name,
    required String? email,
    required String? phone,
    required String? photo,
    required double maxWidth,
  }) {
    double avatarRadius = maxWidth * 0.12;
    double editButtonSize = maxWidth * 0.09;
    double fontSize = maxWidth * 0.045;
    double emailFontSize = maxWidth * 0.035;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: maxWidth * 0.04),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: kMainColor,
        ),
        padding: EdgeInsets.all(maxWidth * 0.04),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: Colors.grey.shade300,
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: photo ?? '',
                      placeholder: (context, url) =>
                      const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.blueAccent,
                      ),
                      errorWidget: (context, url, error) => Icon(
                        Icons.person,
                        size: avatarRadius,
                        color: Colors.grey,
                      ),
                      width: avatarRadius * 2,
                      height: avatarRadius * 2,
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
                      final XFile? image =
                      await picker.pickImage(source: ImageSource.gallery);

                      if (image != null) {
                        context.read<ProfileCubit>().updateProfile(
                          UserModel(
                            name: name,
                            email: email,
                            phone: phone,
                          ),
                          image.path,
                        );
                      }
                    },
                    child: Container(
                      width: editButtonSize,
                      height: editButtonSize,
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
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: editButtonSize * 0.6,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: maxWidth * 0.025),
            Text(
              name ?? "Name",
              style: GoogleFonts.poppins(
                textStyle: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              email ?? 'example@email.com',
              style: GoogleFonts.poppins(
                textStyle: TextStyle(
                  color: Colors.white70,
                  fontSize: emailFontSize,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsList(double maxWidth) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: maxWidth * 0.04),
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
          _buildSettingItem(
            icon: Icons.shopping_basket_outlined,
            label: AppLocalizations.of(context).translate("my orders"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrdersScreen()),
              );
            },
          ),
          _buildSettingItem(
            icon: Icons.location_on,
            label: AppLocalizations.of(context).translate("my addresses"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddresessScreen()),
              );
            },
          ),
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
            label: AppLocalizations.of(context).translate("support center"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatScreen()),
              );
            },
          ),
          _buildSettingItem(
            icon: Icons.logout,
            label: AppLocalizations.of(context).translate("signout"),
            onTap: () async {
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
          ),
        ],
      ),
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
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kSecondaryColor,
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