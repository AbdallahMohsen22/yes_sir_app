import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yes_sir/layout/orders/payment_form_screen.dart';

import '../../cubits/address_cubit/address_cubit.dart';
import '../../cubits/profile_cubit/profile_cubit.dart';
import '../../models/address_model.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key});

  @override
  _ShippingAddressScreenState createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  @override
  void initState() {
    super.initState();
    log("IS User worker??? $worker");
    worker ==true ? BlocProvider.of<ProfileCubit>(context).getProfileWorker() : BlocProvider.of<ProfileCubit>(context).getProfileClient();
  }

  bool saveShippingAddress = false;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final zipController = TextEditingController();
  final cityController = TextEditingController();
  final addressTitleController = TextEditingController();
  final addressController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading) {
          return const Center(child: CupertinoActivityIndicator());
        } else if (state is ProfileSuccess) {
          final profile = state.profile.data!;
          nameController.text = profile.name!;
          phoneController.text = profile.phone!;
          emailController.text = profile.email!;
          return Scaffold(
            floatingActionButton: const MovableFloatingButton(),
            appBar: AppBar(
              title: const Text("Checkout"),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {},
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        StepIndicator(isActive: true, label: "Delivery"),
                        StepIndicator(isActive: true, label: "Address"),
                        StepIndicator(isActive: false, label: "Payment"),
                      ],
                    ),
                    const SizedBox(height: 20),
                    defaultFormField(
                        label: 'Full Name',
                        controller: nameController,
                        fillColor: const Color(0xffE3EBF0),
                        type: TextInputType.name,
                        validate: (s) {
                          if (s == null) {
                            return 'Please enter Full Name';
                          }
                          return null;
                        }),
                    const SizedBox(height: 20),
                    defaultFormField(
                      label: "Email Address",
                      controller: emailController,
                      fillColor: const Color(0xffE3EBF0),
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
                    ),
                    const SizedBox(height: 20),
                    defaultFormField(
                      label: "Phone",
                      controller: phoneController,
                      fillColor: const Color(0xffE3EBF0),
                      type: TextInputType.phone,
                      validate: (value) {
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
                    const SizedBox(height: 40),
                    defaultFormField(
                      label: "Address Title",
                      controller: addressTitleController,
                      fillColor: const Color(0xffE3EBF0),
                      type: TextInputType.text,
                      // validate: () {},
                    ),
                    const SizedBox(height: 20),
                    defaultFormField(
                      label: "Address",
                      controller: addressController,
                      fillColor: const Color(0xffE3EBF0),
                      type: TextInputType.text,
                      // validate: () {},
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: defaultFormField(
                            label: "Zip Code",
                            controller: zipController,
                            fillColor: const Color(0xffE3EBF0),
                            type: TextInputType.text,
                            // validate: () {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: defaultFormField(
                            label: "City",
                            controller: cityController,
                            fillColor: const Color(0xffE3EBF0),
                            type: TextInputType.text,
                            // validate: () {},
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    buildDropdownField("Country", "Choose your country"),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      value: saveShippingAddress,
                      onChanged: (value) {
                        setState(() {
                          saveShippingAddress = value!;
                        });
                      },
                      title: const Text("Save shipping address"),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    const SizedBox(height: 20),
                    BlocListener<AddressCubit, AddressState>(
                      listener: (context, state) {
                        if (state is AddAddressSuccess) {
                          // الانتقال إلى صفحة الدفع عند النجاح
                          navigateTo(context, const PaymentFormScreen());
                        } else if (state is AddAddressFaluire) {
                          // طباعة لتأكيد الوصول إلى حالة الفشل
                          print("Failed to add address");

                          // إظهار AlertDialog عند الفشل
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text("Error"),
                                content: const Text("Error Add Address"),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text("OK"),
                                  ),
                                ],
                              );
                            },
                          );
                        }
                      },
                      child: defaultButton(
                        function: () async {
                          if (addressTitleController.text.isNotEmpty &&
                              phoneController.text.isNotEmpty &&
                              addressController.text.isNotEmpty) {
                            AddressModel address = AddressModel(
                              address: addressController.text,
                              phone: phoneController.text,
                              title: addressTitleController.text,
                            );

                            await BlocProvider.of<AddressCubit>(context)
                                .addAddress(address);
                          }
                        },
                        text: 'Next',
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }

  // Widget buildTextField(String label, String hint, {bool readOnly = false}) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(label,
  //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
  //       SizedBox(height: 5),

  //     ],
  //   );
  // }

  Widget buildDropdownField(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          items: const [
            DropdownMenuItem(value: "Egypt", child: Text("Egypt")),
          ],
          onChanged: (value) {},
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xffE3EBF0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            hintText: hint,
          ),
        ),
      ],
    );
  }
}

class StepIndicator extends StatelessWidget {
  final bool isActive;
  final String label;

  const StepIndicator({super.key, required this.isActive, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isActive ? const Color(0xff0E6328) : Colors.grey,
          child: isActive
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isActive ? const Color(0xff0E6328) : Colors.grey)),
      ],
    );
  }
}
