// ignore_for_file: unused_local_variable

import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yes_sir/cubits/cities/city_model.dart';
import 'package:yes_sir/cubits/cities/city_service.dart';
import 'package:yes_sir/cubits/countries/country_model.dart';
import 'package:yes_sir/cubits/countries/country_service.dart';
import '../../../cubits/profile_cubit/profile_cubit.dart';
import '../../../models/trade_model.dart';
import '../../../models/user_model.dart';
import '../../../services/trade_service.dart';
import '../../../shared/shared/app_colors.dart';
import '../../../shared/shared/app_localization.dart';
import '../../../shared/shared/assets.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../../shared/shared/shared_constants.dart';
import '../../Auth/login.dart';
import '../../Auth/register.dart';
import '../../maps/map_screen.dart';
import 'package:yes_sir/models/profile_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final workerIdController = TextEditingController();
  // Add latitude and longitude variables
  String? _latitude;
  String? _longitude;

  // Function to get the current position
  // Future<void> _getCurrentLocation() async {
  //   // Check if location services are enabled
  //   bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //   if (!serviceEnabled) {
  //
  //     Constants.showToast(msg:'Location services are disabled. Please enable them',
  //         gravity: ToastGravity.BOTTOM,
  //         color: AppColors.red);
  //     return;
  //   }
  //
  //   // Check location permissions
  //   LocationPermission permission = await Geolocator.checkPermission();
  //   if (permission == LocationPermission.denied) {
  //     permission = await Geolocator.requestPermission();
  //     if (permission == LocationPermission.denied) {
  //
  //       Constants.showToast(msg:'Location permissions are denied.',
  //           gravity: ToastGravity.BOTTOM,
  //           color: AppColors.red);
  //       return;
  //     }
  //   }
  //
  //   if (permission == LocationPermission.deniedForever) {
  //
  //     Constants.showToast(msg:'Location permissions are permanently denied.',
  //         gravity: ToastGravity.BOTTOM,
  //         color: AppColors.red);
  //
  //     return;
  //   }
  //
  //   // Fetch the current position
  //   try {
  //     Position position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high,
  //     );
  //
  //     setState(() {
  //       _latitude = position.latitude.toString();
  //       _longitude = position.longitude.toString();
  //     });
  //
  //     Constants.showToast(msg:'تم الحصول علي موقعك',
  //         gravity: ToastGravity.BOTTOM,
  //         color: AppColors.green);
  //   } catch (e) {
  //
  //     Constants.showToast(msg:'Failed to fetch location: $e',
  //         gravity: ToastGravity.BOTTOM,
  //         color: AppColors.red);
  //   }
  // }
  Future<void> _getCurrentLocation() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapScreen(
          onLocationSelected: (location) {
            setState(() {
              _latitude = location.latitude.toString();
              _longitude = location.longitude.toString();
            });
            log("_latitude==>$_latitude  || _longitude==>$_longitude");
          },
        ),
      ),
    );

    if (result != null) {
      Constants.showToast(msg:'تم الحصول علي موقعك',
          gravity: ToastGravity.BOTTOM,
          color: AppColors.green);
    }
    // Force a rebuild to ensure the new coordinates are used
    setState(() {});
  }


  final CountryService _countryService = CountryService();
  List<CountryData?> _countries = [];


  Future<void> _loadCountries() async {
    List<CountryData> countries = await _countryService.fetchCountries();
    setState(() {
      _countries = countries;
    });
  }
  CountryData? _selectedCountry;
  CityData? _selectedCity;
  List<CityData?> _cities = [];

  Future<void> _fetchCities(int countryId) async {
    CityService cityService = CityService();
    List<CityData> cities = await cityService.fetchCities(countryId);
    setState(() {
      _cities = cities;
    });
  }

  List<Trade?> _trades = [];
  Trade? _selectedTrade;
  Future<void> _fetchTrades() async {
    try {
      final trades = await fetchTrades();
      setState(() {
        _trades = trades;
      });
    } catch (e) {
      print('Error fetching trades: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      log("IS User worker??? $worker");
      log("City_id??? $city_id");
      log("Country_id??? $country_id");
      worker ==true ?
      BlocProvider.of<ProfileCubit>(context).getProfileWorker() :
      BlocProvider.of<ProfileCubit>(context).getProfileClient();
    });
    _loadCountries();
    _fetchTrades();
    _fetchCities(country_id!).then((_) {
      // Set the initial city after fetching cities
      if (city_id != null) {
        _selectedCity = _cities.firstWhere(
              (city) => city?.id == city_id,
          orElse: () => CityData(), // Handle the case where no match is found
        );
      }
    });
  }

  void _initializeProfileData(Data profile) {
    // Initialize trade
    if (profile.tradeId != null) {
      try {
        _selectedTrade = _trades.firstWhere((trade) => trade?.id == profile.tradeId);
      } catch (e) {
        _selectedTrade = null; // Handle the case where no match is found
      }
    }

    // Initialize country
    if (profile.countryId != null) {
      try {
        _selectedCountry = _countries.firstWhere((country) => country?.id == profile.countryId);
        //_fetchCitiesWorker(profile.countryId!);
      } catch (e) {
        _selectedCountry = null; // Handle the case where no match is found
      }
    }

    // // Initialize city
    // if (profile.cityId != null && _selectedCountry != null) {
    //   _fetchCitiesWorker(_selectedCountry!.id!).then((_) {
    //     setState(() {
    //       try {
    //         _selectedCity = _cities.firstWhere((city) => city?.id == profile.cityId);
    //       } catch (e) {
    //         _selectedCity = null; // Handle the case where no match is found
    //       }
    //     });
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdateSuccess) {
          _showUpdateDialog(context);
        }else if (state is ProfileFaluire){
          // Constants.showToast(
          //   msg: state.errMessage,
          //   gravity: ToastGravity.BOTTOM,
          //   color: Colors.red,
          // );
          log(state.errMessage);
        }
      },
      builder: (context, state) {
        if (state is ProfileFaluire) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: kMainColor,
              title: Text(
                AppLocalizations.of(context).translate("my profile"),
                style: const TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              leading: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back_ios),
              ),
            ),
            body: token != null
                ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppAssets.noSignal,
                      height: 100,
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Text(
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xffF54D40),
                          fontSize: 18,
                          fontWeight: FontWeight.w500),
                      AppLocalizations.of(context).translate("no profile"),
                    ),
                  ],
                ),
              ),
            )
                : Padding(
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

        if (state is ProfileLoading) {
          return const Center(
            child: CupertinoActivityIndicator(),
          );
        } else if (state is ProfileSuccess) {
          final profile = state.profile.data!;
          _initializeProfileData(profile);
          nameController.text = profile.name ?? "";
          phoneController.text = profile.phone ?? "";
          emailController.text = profile.email ?? "";
          _latitude = profile.latitude.toString();
          _longitude = profile.longitude.toString();
          return Scaffold(
            appBar: AppBar(
              backgroundColor: worker==true ? kMainColorWorker : kMainColor,
              leading: IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.arrow_back_ios)),
              title: Text(
                AppLocalizations.of(context).translate("my profile"),
                style: const TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: false,
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  buildProfileHeader(
                    name: profile.name,
                    email: profile.email,
                    phone: profile.phone,
                    photo: profile.photo,
                    cityId: profile.cityId.toString(),
                    lng: profile.longitude.toString(),
                    lat: profile.latitude.toString()
                  ),
                  Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: SafeArea(
                      child: Form(
                        key: formKey,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            children: [
                              _buildTextField(
                                controller: nameController,
                                labelText: AppLocalizations.of(context).translate("full name"),
                                prefixIcon: FontAwesomeIcons.user,
                                validator: (text) {
                                  if (text == null || text.trim().isEmpty) {
                                    return 'Please enter Full name';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20.h),
                              _buildTextField(
                                controller: phoneController,
                                labelText: AppLocalizations.of(context).translate("phone"),
                                prefixIcon: FontAwesomeIcons.phone,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your phone number';
                                  }
                                  if (!RegExp(r'^0[0-9]{10}$').hasMatch(value)) {
                                    return 'Please enter a valid phone number';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20.h),
                              _buildTextField(
                                controller: emailController,
                                labelText: AppLocalizations.of(context).translate("email"),
                                prefixIcon: Icons.email_outlined,
                                validator: (String? value) {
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
                              SizedBox(height: 20.h),
                              _buildTextField(
                                controller: passwordController,
                                labelText: AppLocalizations.of(context).translate("password"),
                                prefixIcon: Icons.lock_outlined,
                              ),
                              SizedBox(height: 20.h),
                              _buildTextField(
                                controller: confirmPasswordController,
                                labelText: AppLocalizations.of(context).translate("confirm_password"),
                                prefixIcon: Icons.lock_outlined,
                              ),
                              SizedBox(height: 20.h),

                              if(worker==true)...[

                                /// Id number
                                _buildTextField(
                                  controller: workerIdController..text = profile.idNumber ?? '',
                                  labelText: AppLocalizations.of(context).translate("id_number"),
                                  prefixIcon: FontAwesomeIcons.idCard,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your id number';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 20.h),

                                /// Trade Dropdown
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonFormField<Trade>(
                                    value: _selectedTrade,
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context).translate("select_trade"),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Colors.grey), // Default outline border color
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Colors.grey), // Non-focused border color
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(color: Colors.blue, width: 2), // Focused border color
                                      ),
                                    ),
                                    items: _trades.map((Trade? trade) {
                                      return DropdownMenuItem<Trade>(
                                        value: trade,
                                        child: Text(trade?.titleAr ?? ''),
                                      );
                                    }).toList(),
                                    onChanged: (Trade? newValue) {
                                      setState(() {
                                        _selectedTrade = newValue;
                                      });
                                      log("_selectedTrade==>>${_selectedTrade?.id}");
                                      //widget.onTradeSelected(newValue?.id); // Pass the selected trade ID to the parent
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Please select a trade';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                SizedBox(height: 20.h),
                              ],

                              /// Country Dropdown
                              // Container(
                              //   decoration: BoxDecoration(
                              //     borderRadius: BorderRadius.circular(12),
                              //     color: Colors.white,
                              //   ),
                              //   child: DropdownButtonFormField<CountryData>(
                              //     value: _selectedCountry,
                              //     decoration: InputDecoration(
                              //       labelText: AppLocalizations.of(context).translate("select country"),
                              //       border: OutlineInputBorder(
                              //         borderRadius: BorderRadius.circular(12),
                              //         borderSide: const BorderSide(color: Colors.grey), // Default outline border color
                              //       ),
                              //       enabledBorder: OutlineInputBorder(
                              //         borderRadius: BorderRadius.circular(12),
                              //         borderSide: const BorderSide(color: Colors.grey), // Non-focused border color
                              //       ),
                              //       focusedBorder: OutlineInputBorder(
                              //         borderRadius: BorderRadius.circular(20),
                              //         borderSide: const BorderSide(color: Colors.blue, width: 2), // Focused border color
                              //       ),
                              //       //contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // Adjust padding as needed
                              //     ),
                              //     items: _countries.map((CountryData? country) {
                              //       return DropdownMenuItem<CountryData>(
                              //         value: country,
                              //         child: Text(country?.title_ar ?? ''),
                              //       );
                              //     }).toList(),
                              //     onChanged: (CountryData? newValue) {
                              //       setState(() {
                              //         _selectedCountry = newValue;
                              //         _selectedCity = null; // Reset selected city when country changes
                              //         if (newValue != null) {
                              //           _fetchCities(newValue.id!);
                              //         }
                              //       });
                              //     },
                              //     validator: (value) {
                              //       if (value == null) {
                              //         return 'Please select a country';
                              //       }
                              //       return null;
                              //     },
                              //   ),
                              // ),
                              // SizedBox(height: 20.h),

                              /// City Dropdown
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white,
                                ),
                                child: DropdownButtonFormField<CityData>(
                                  value: _selectedCity,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context).translate("select city"),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Colors.grey), // Default outline border color
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: Colors.grey), // Non-focused border color
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      borderSide: const BorderSide(color: Colors.blue, width: 2), // Focused border color
                                    ),
                                    //contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // Adjust padding as needed
                                  ),
                                  items: _cities.map((CityData? city) {
                                    return DropdownMenuItem<CityData>(
                                      value: city,
                                      child: Text(city?.title_ar ?? ''),
                                    );
                                  }).toList(),
                                  onChanged: (CityData? newValue) {
                                    setState(() {
                                      _selectedCity = newValue;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null) {
                                      return 'Please select a city';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),

                              ///update current location
                              ElevatedButton.icon(
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all<Color>(worker==true ? kMainColorWorker : kMainColor,),
                                  padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                  ),
                                ),
                                onPressed: _getCurrentLocation,
                                label: Text(
                                  AppLocalizations.of(context).translate("update current location"),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                icon: const Icon(Icons.location_on,color: Colors.white,),
                              ),
                              const SizedBox(height: 20.0),

                              defaultButton(
                                buttonColor: worker==true ? kMainColorWorker : kMainColor,
                                function: () {
                                  if (formKey.currentState!.validate()) {
                                    if (passwordController.text.isNotEmpty &&
                                        passwordController.text != confirmPasswordController.text) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            AppLocalizations.of(context).translate("passwords_do_not_match"),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      return;
                                    }
                                    if (_latitude.toString().isEmpty &&
                                        _longitude.toString().isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            AppLocalizations.of(context).translate("determine_your_location_first"),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      return;
                                    }
                                    UserModel profileClient = UserModel(
                                      name: nameController.text,
                                      phone: phoneController.text,
                                      email: emailController.text,
                                      password: passwordController.text,
                                      latitude: _latitude,
                                      longitude: _longitude,
                                      cityId: _selectedCity?.id.toString(),
                                      countryId: _selectedCountry?.id.toString(),
                                    );
                                    UserModel profileWorker = UserModel(
                                      name: nameController.text,
                                      phone: phoneController.text,
                                      email: emailController.text,
                                      password: passwordController.text,
                                      latitude: _latitude,
                                      longitude: _longitude,
                                      cityId: _selectedCity?.id.toString(),
                                      countryId: _selectedCountry?.id.toString(),
                                      tradeId: _selectedTrade?.id.toString(),
                                      idNumber: workerIdController.text,
                                    );
                                    log("_latitude==>>$_latitude || _longitude==>>$_longitude");
                                    log("trade_id==>>${_selectedTrade.toString()} || id_number==>>${workerIdController.text}");
                                    worker==true?
                                    BlocProvider.of<ProfileCubit>(context).updateProfileWorker(profileWorker, ""):
                                    BlocProvider.of<ProfileCubit>(context).updateProfileClient(profileClient, "");
                                  }
                                },
                                text: AppLocalizations.of(context).translate("update"),
                              ),
                              const SizedBox(height: 20.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is ProfileUpdateSuccess) {
          return const SizedBox.shrink();
        } else if (state is ProfileFaluire) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back_ios),
              ),
            ),
            body: Center(child: Text(state.errMessage)),
          );
        } else {
          return Center(
            child: Scaffold(
              appBar: AppBar(),
              body: Text(
                AppLocalizations.of(context).translate("profile failed"),
              ),
            ),
          );
        }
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
        style: GoogleFonts.lato(
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 17,
            color: Colors.black,
          ),
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(
            prefixIcon,
            color: worker==true ? kMainColorWorker : kMainColor,
            size: 30,
          ),
          contentPadding: const EdgeInsets.fromLTRB(18.0, 10.0, 18.0, 10.0),
          labelText: labelText,
          labelStyle: GoogleFonts.lato(
            textStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
        ),
        keyboardType: TextInputType.name,
      ),
    );
  }

  void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate("success")),
          content: Text(AppLocalizations.of(context).translate("profile update success")),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();

                worker ==true ?
                BlocProvider.of<ProfileCubit>(context).getProfileWorker() :
                BlocProvider.of<ProfileCubit>(context).getProfileClient();
              },
            ),
          ],
        );
      },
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
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 10),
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
                      worker ==true ? context.read<ProfileCubit>().updateProfileWorker(
                        UserModel(
                          name: name,
                          email: email,
                          phone: phone,
                          cityId: cityId,
                          latitude: lat,
                          longitude: lng,
                        ),
                        image.path,)
                          :
                      context.read<ProfileCubit>().updateProfileClient(
                        UserModel(
                          name: name,
                          email: email,
                          phone: phone,
                          cityId: cityId,
                          latitude: lat,
                          longitude: lng,
                        ),
                        image.path,);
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
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            email ?? 'example@email.com',
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}