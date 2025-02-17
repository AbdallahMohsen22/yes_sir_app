import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../cubits/address_cubit/address_cubit.dart';
import '../../../models/address_model.dart';
import '../../../shared/shared/app_localization.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../Auth/login.dart';
import '../../Auth/register.dart';

class AddresessScreen extends StatefulWidget {
  const AddresessScreen({Key? key}) : super(key: key);

  @override
  _AddresessScreenState createState() => _AddresessScreenState();
}

class _AddresessScreenState extends State<AddresessScreen> {
  final titleController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void initState() {
    BlocProvider.of<AddressCubit>(context).getAllAddresess();
    log("token===>>$token");
    super.initState();
  }

  @override
  void dispose() {
    titleController.dispose();
    addressController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;

    return BlocConsumer<AddressCubit, AddressState>(
      listener: (context, state) {
        if (state is AddAddressSuccess) {
          Navigator.pop(context);
          context.read<AddressCubit>().getAllAddresess();
        }
        if (state is DeleteAddressSuccess) {
          context.read<AddressCubit>().getAllAddresess();
        }
      },

      builder: (context, state) {
        if (state is GetAddressLoading) {
          return _buildLoading();
        } else if (state is GetAddressSuccess) {
          final addresses = state.allAdresess?.data;
          if (addresses == null || addresses.isEmpty) {
            return _buildEmptyAddressesUI(context, screenSize);
          }
          return Scaffold(
            floatingActionButton: const MovableFloatingButton(),
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(AppLocalizations.of(context).translate("address book")),
            ),
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: screenSize.width * 0.05),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _showAddAddressBottomSheet(context),
                      child: Container(
                        margin: const EdgeInsets.only(top: 16, bottom: 24),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.add, color: Theme.of(context).primaryColor),
                            Text(
                              AppLocalizations.of(context).translate("add new address"),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 24),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: addresses.length,
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${AppLocalizations.of(context).translate("address title")}: ${addresses[index].title}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${AppLocalizations.of(context).translate("phone")}: ${addresses[index].phone}',
                                  ),
                                  Text(
                                    '${AppLocalizations.of(context).translate("address")}: ${addresses[index].address}',
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        context.read<AddressCubit>()
                                            .deleteAddress(addresses[index].id!);
                                        context.read<AddressCubit>().getAllAddresess();
                                      }
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else {
          if (token == null) {
            return _buildLoginOrSignupUI(context, screenHeight, screenWidth);
          }
          return _buildEmptyAddressesUI(context, screenSize);
        }
      },
    );
  }


  Widget _buildLoading() {
    return const Center(
      child: CupertinoActivityIndicator(),
    );
  }


  Widget _buildLoginOrSignupUI(BuildContext context, double screenHeight, double screenWidth) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(AppLocalizations.of(context).translate("address book")),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            defaultButton(
              height: screenHeight * 0.059,
              width: screenWidth * 0.5,
              function: () => navigateTo(context, const ShopLoginScreen()),
              text: AppLocalizations.of(context).translate("login"),
              isUpperCase: true,
            ),
            SizedBox(height: screenHeight * 0.015),
            SizedBox(
              width: screenWidth * 0.5,
              height: screenHeight * 0.055,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: kMainColor),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextButton(
                  onPressed: () => navigateTo(context, const ShopRegisterScreen()),
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: Text(
                      AppLocalizations.of(context).translate("create account"),
                      style: GoogleFonts.poppins(
                        textStyle: TextStyle(
                          color: kMainColor,
                          fontSize: screenWidth * 0.04,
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
    );
  }


  Widget _buildEmptyAddressesUI(BuildContext context, Size screenSize) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(AppLocalizations.of(context).translate("address book")),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenSize.width * 0.05),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _showAddAddressBottomSheet(context),
                child: Container(
                  margin: const EdgeInsets.only(top: 16, bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.add, color: Theme.of(context).primaryColor),
                      Text(
                        AppLocalizations.of(context).translate("add new address"),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 24),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    AppLocalizations.of(context).translate("no addresses"),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xffF54D40),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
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



  void _showAddAddressBottomSheet(BuildContext context) {
    var formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: titleController,
                    labelText:
                    AppLocalizations.of(context).translate("address title"),
                    prefixIcon: Icons.title,
                    validator: (text) => text == null || text.trim().isEmpty
                        ? 'Please enter the title'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: phoneController,
                    labelText: AppLocalizations.of(context).translate("phone"),
                    prefixIcon: Icons.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      // Check if the phone number starts with 0 and has exactly 11 digits
                      if (!RegExp(r'^0[0-9]{10}$').hasMatch(value)) {
                        return 'Please enter a valid phone number';
                      }
                      return null; // Validation passed
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: addressController,
                    labelText: AppLocalizations.of(context).translate("address"),
                    prefixIcon: Icons.location_on,
                    validator: (text) => text == null || text.trim().isEmpty
                        ? 'Please enter address'
                        : null,

                  ),
                  const SizedBox(height: 16),
                  defaultButton(
                    function: () {
                      if (formKey.currentState!.validate()) {
                        if (titleController.text.isNotEmpty &&
                            phoneController.text.isNotEmpty &&
                            addressController.text.isNotEmpty) {
                          AddressModel address = AddressModel(
                            address: addressController.text,
                            phone: phoneController.text,
                            title: titleController.text,
                          );

                          BlocProvider.of<AddressCubit>(context)
                              .addAddress(address);
                        }
                      }
                    },
                    text: AppLocalizations.of(context).translate("add address"),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    String? Function(String?)? validator,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey,
        ),
      ),
      child: TextFormField(
        controller: controller,
        validator: validator,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(prefixIcon),
          contentPadding: const EdgeInsets.fromLTRB(18.0, 10.0, 18.0, 10.0),
          labelText: labelText,
          labelStyle: const TextStyle(fontStyle: FontStyle.italic),
        ),
        keyboardType: TextInputType.name,
      ),
    );
  }
}