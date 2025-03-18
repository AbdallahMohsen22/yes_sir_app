import 'dart:developer';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/trade_model.dart';
import 'package:yes_sir/services/trade_service.dart';
import '../../cubits/auth_cubit/auth_cubit.dart';
import '../../cubits/cities/city_model.dart';
import '../../cubits/cities/city_service.dart';
import '../../cubits/countries/country_model.dart';
import '../../cubits/countries/country_service.dart';
import '../../models/user_model.dart';
import '../../shared/shared/app_colors.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/assets.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/shared_constants.dart';
import '../maps/map_screen.dart';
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

  TextEditingController clientNameController = TextEditingController();
  TextEditingController clientEmailController = TextEditingController();
  TextEditingController clientPasswordController = TextEditingController();
  TextEditingController clientConfirmPasswordController = TextEditingController();
  TextEditingController clientPhoneController = TextEditingController();
  TextEditingController workerNameController = TextEditingController();
  TextEditingController workerEmailController = TextEditingController();
  TextEditingController workerPasswordController = TextEditingController();
  TextEditingController workerConfirmPasswordController = TextEditingController();
  TextEditingController workerPhoneController = TextEditingController();
  TextEditingController workerIdController = TextEditingController();

  bool? ischecked = false;
  String? deviceToken;

  // Add latitude and longitude variables
  String? _latitude;
  String? _longitude;
  String? _address;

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
          },
        ),
      ),
    );

    if (result != null) {
      Constants.showToast(
        msg: 'Location selected: ${result.latitude}, ${result.longitude}',
        gravity: ToastGravity.BOTTOM,
        color: AppColors.green,
      );
    }
  }

  final CountryService _countryService = CountryService();
  List<CountryData> _countries = [];


  Future<void> _loadCountries() async {
    List<CountryData> countries = await _countryService.fetchCountries();
    setState(() {
      _countries = countries;
    });
  }

  CountryData? _selectedCountryClient,_selectedCountryWorker;
  CityData? _selectedCityClient,_selectedCityWorker;
  List<CityData> _citiesClient = [];
  List<CityData> _citiesWorker = [];
  List<Trade> _trades = [];
  Trade? _selectedTrade;
  // Method to fetch cities based on selected country
  Future<void> _fetchCitiesClient(int countryId) async {
    CityService cityService = CityService();
    List<CityData> cities = await cityService.fetchCities(countryId);
    setState(() {
      _citiesClient = cities;
    });
  }
  Future<void> _fetchCitiesWorker(int countryId) async {
    CityService cityService = CityService();
    List<CityData> cities = await cityService.fetchCities(countryId);
    setState(() {
      _citiesWorker = cities;
    });
  }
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
    _loadCountries();
    _fetchTrades();
  }
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            const CupertinoActivityIndicator();
          } else if (state is RegAuthSuccess) {

            Constants.showToast(msg:state.regAuthSuccess,
                gravity: ToastGravity.BOTTOM,
                color: AppColors.green);

            navigateAndFinish(context, const ShopLoginScreen());
          } else if (state is AuthFailure) {
            Constants.showToast(msg:state.errorMessage,
                gravity: ToastGravity.BOTTOM,
                color: AppColors.red);
            log("register error==>> ${state.errorMessage}");
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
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
            backgroundColor: kMainColor,
            body: TabBarView(
              children: [
                /// Register as Client
                SingleChildScrollView(
                  child: Form(
                    key: _clientFormKey,
                    child: Column(
                      children: [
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
                                const SizedBox(height: 30),

                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: Colors.white,
                                    controller: clientNameController,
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
                                    fillColor: Colors.white,
                                    controller: clientEmailController,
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
                                    fillColor: Colors.white,
                                    controller: clientPhoneController,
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

                                // Country Dropdown
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonFormField<CountryData>(
                                    value: _selectedCountryClient,
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context).translate("select country"),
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
                                    items: _countries.map((CountryData country) {
                                      return DropdownMenuItem<CountryData>(
                                        value: country,
                                        child: Text(country.title_ar ?? ''),
                                      );
                                    }).toList(),
                                    onChanged: (CountryData? newValue) {
                                      setState(() {
                                        _selectedCountryClient = newValue;
                                        _selectedCityClient = null; // Reset selected city when country changes
                                        if (newValue != null) {
                                          _fetchCitiesClient(newValue.id!);
                                        }
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Please select a country';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 15),
                                // City Dropdown
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonFormField<CityData>(
                                    value: _selectedCityClient,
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
                                    items: _citiesClient.map((CityData city) {
                                      return DropdownMenuItem<CityData>(
                                        value: city,
                                        child: Text(city.title_ar ?? ''),
                                      );
                                    }).toList(),
                                    onChanged: (CityData? newValue) {
                                      setState(() {
                                        _selectedCityClient = newValue;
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

                                const SizedBox(height: 15),

                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: Colors.white,
                                    isPassword: true,
                                    controller: clientPasswordController,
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
                                    fillColor: Colors.white,
                                    isPassword: true,
                                    controller: clientConfirmPasswordController,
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
                                const SizedBox(height: 10),
                                // Add a button to fetch location
                                Row(
                                  children: [
                                    // Expanded(
                                    //   child: TextFormField(
                                    //     readOnly: true,
                                    //     decoration: InputDecoration(
                                    //       labelText: 'Selected Address',
                                    //       border: OutlineInputBorder(),
                                    //     ),
                                    //     controller: TextEditingController(text: _address),
                                    //   ),
                                    // ),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ButtonStyle(
                                          backgroundColor: MaterialStateProperty.all<Color>(kMainColor),
                                          padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                                            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                          ),
                                        ),
                                        onPressed: _getCurrentLocation,
                                        label: Text(
                                          AppLocalizations.of(context)
                                              .translate("get current location"),
                                        ),
                                        icon: const Icon(Icons.location_on),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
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
                                const SizedBox(height: 20),
                                defaultButton(
                                  function: () async {
                                    if (_clientFormKey.currentState!.validate()) {
                                      if (clientPasswordController.text !=
                                          clientConfirmPasswordController.text) {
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

                                      if (_latitude == null || _longitude == null) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(context)
                                                  .translate("add_location"),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }
                                      SharedPreferences stringPrefs = await SharedPreferences.getInstance();
                                      deviceToken = stringPrefs.getString("device_token");
                                      UserModel user = UserModel(
                                        name: clientNameController.text,
                                        phone: clientPhoneController.text,
                                        password: clientPasswordController.text,
                                        email: clientEmailController.text,
                                        deviceToken: deviceToken,
                                        cityId: _selectedCityClient?.id.toString(),
                                        latitude: _latitude,
                                        longitude: _longitude,
                                      );

                                      await BlocProvider.of<AuthCubit>(context)
                                          .registerUser(user);
                                    }
                                  },
                                  text: AppLocalizations.of(context).translate("register"),
                                ),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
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

                                    TextButton(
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
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                /// Register as Worker
                SingleChildScrollView(
                  child: Form(
                    key: _workerFormKey,
                    child: Column(
                      children: [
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
                                const SizedBox(height: 30),

                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: Colors.white,
                                    controller: workerNameController,
                                    type: TextInputType.name,
                                    validate: (String? value) {
                                      if (value!.isEmpty) {
                                        return 'please enter your name';
                                      }
                                      return null;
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
                                    fillColor: Colors.white,
                                    controller: workerEmailController,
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
                                    fillColor: Colors.white,
                                    controller: workerPhoneController,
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
                                /// Country Dropdown
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonFormField<CountryData>(
                                    value: _selectedCountryWorker,
                                    decoration: InputDecoration(

                                      labelText: AppLocalizations.of(context).translate("select country"),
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
                                    items: _countries.map((CountryData country) {
                                      return DropdownMenuItem<CountryData>(
                                        value: country,
                                        child: Text(country.title_ar ?? ''),
                                      );
                                    }).toList(),
                                    onChanged: (CountryData? newValue) {
                                      setState(() {
                                        _selectedCountryWorker = newValue;
                                        _selectedCityWorker = null; // Reset selected city when country changes
                                        if (newValue != null) {
                                          _fetchCitiesWorker(newValue.id!);
                                        }
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Please select a country';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 15),

                                /// City Dropdown
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonFormField<CityData>(
                                    value: _selectedCityWorker,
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
                                    items: _citiesWorker.map((CityData city) {
                                      return DropdownMenuItem<CityData>(
                                        value: city,
                                        child: Text(city.title_ar ?? ''),
                                      );
                                    }).toList(),
                                    onChanged: (CityData? newValue) {
                                      setState(() {
                                        _selectedCityWorker = newValue;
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
                                const SizedBox(height: 15),
                                /// Trade Dropdown
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: DropdownButtonFormField<Trade>(
                                    value: _selectedTrade,
                                    decoration: InputDecoration(
                                      labelText: AppLocalizations.of(context).translate("select trade"),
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
                                    items: _trades.map((Trade trade) {
                                      return DropdownMenuItem<Trade>(
                                        value: trade,
                                        child: Text(trade.titleAr ?? ''),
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
                                const SizedBox(height: 15),

                                /// Id number
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: Colors.white,
                                    controller: workerIdController,
                                    type: TextInputType.number,
                                    validate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your id number';
                                      }
                                      return null;
                                    },
                                    label: AppLocalizations.of(context).translate("id_number"),
                                    prefix: FontAwesomeIcons.idCard,
                                  ),
                                ),
                                const SizedBox(height: 15),

                                /// workerPassword
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFFE8EFF3),
                                  ),
                                  child: defaultFormField(
                                    fillColor: Colors.white,
                                    isPassword: true,
                                    controller: workerPasswordController,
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
                                    fillColor: Colors.white,
                                    isPassword: true,
                                    controller: workerConfirmPasswordController,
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

                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all<Color>(kMainColor),
                                    padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                    ),
                                  ),
                                  onPressed: _getCurrentLocation,
                                  label: Text(
                                    AppLocalizations.of(context)
                                        .translate("get current location"),
                                  ),
                                  icon: const Icon(Icons.location_on),
                                ),
                                const SizedBox(height: 15),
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

                                const SizedBox(height: 20),
                                defaultButton(
                                  function: () async {
                                    if (_workerFormKey.currentState!.validate()) {
                                      if (workerPasswordController.text !=
                                          workerConfirmPasswordController.text) {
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
                                      SharedPreferences stringPrefs = await SharedPreferences.getInstance();
                                      deviceToken = stringPrefs.getString("device_token");

                                      UserModel user = UserModel(
                                        name: workerNameController.text,
                                        phone: workerPhoneController.text,
                                        password: workerPasswordController.text,
                                        email: workerEmailController.text,
                                        deviceToken: deviceToken,
                                        cityId: _selectedCityWorker!.id.toString(),
                                        tradeId: _selectedTrade!.id.toString(),
                                        latitude: _latitude,
                                        longitude: _longitude,
                                        idNumber: workerIdController.text,
                                      );

                                      await BlocProvider.of<AuthCubit>(context)
                                          .registerWorker(user);
                                    }
                                  },
                                  text: AppLocalizations.of(context).translate("register"),
                                ),

                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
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

                                    TextButton(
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
                                  ],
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
}