import 'dart:developer';
import 'dart:io';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/company_model.dart';
import 'package:yes_sir/models/trade_model.dart';
import 'package:yes_sir/services/trade_service.dart';
import 'package:yes_sir/widgets/ui_helper.dart';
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
import 'package:file_picker/file_picker.dart';

class ShopRegisterScreen extends StatefulWidget {
  const ShopRegisterScreen({super.key});

  @override
  State<ShopRegisterScreen> createState() => _ShopRegisterScreenState();
}

class _ShopRegisterScreenState extends State<ShopRegisterScreen> {
  // Separate form keys for each tab
  final GlobalKey<FormState> _clientFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _workerFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _companyClientFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _companyWorkerFormKey = GlobalKey<FormState>();

  /// client
  TextEditingController clientNameController = TextEditingController();
  TextEditingController clientEmailController = TextEditingController();
  TextEditingController clientPasswordController = TextEditingController();
  TextEditingController clientConfirmPasswordController = TextEditingController();
  TextEditingController clientPhoneController = TextEditingController();

  /// client company
  TextEditingController clientCompanyNameController = TextEditingController();
  TextEditingController clientCompanyEmailController = TextEditingController();
  TextEditingController clientCompanyPasswordController = TextEditingController();
  TextEditingController clientCompanyConfirmPasswordController = TextEditingController();
  TextEditingController clientCompanyMobileNumberController = TextEditingController();

  TextEditingController clientCompanyActivityController = TextEditingController();
  TextEditingController clientCompanyCodeNumberController = TextEditingController();
  TextEditingController clientCompanyLandlineNumberController = TextEditingController();
  TextEditingController clientCompanyOwnerController = TextEditingController();
  TextEditingController clientCompanyResponsibleNameController = TextEditingController();


  /// worker
  TextEditingController workerNameController = TextEditingController();
  TextEditingController workerEmailController = TextEditingController();
  TextEditingController workerPasswordController = TextEditingController();
  TextEditingController workerConfirmPasswordController = TextEditingController();
  TextEditingController workerPhoneController = TextEditingController();
  TextEditingController workerIdController = TextEditingController();

  /// worker company
  TextEditingController companyNameController = TextEditingController();
  TextEditingController activityController = TextEditingController();
  TextEditingController codeNumberController = TextEditingController();
  TextEditingController companyEmailController = TextEditingController();
  TextEditingController mobileNumberController = TextEditingController();
  TextEditingController landlineNumberController = TextEditingController();
  TextEditingController ownerController = TextEditingController();
  TextEditingController responsibleNameController = TextEditingController();
  TextEditingController companyPasswordController = TextEditingController();
  TextEditingController companyConfirmPasswordController = TextEditingController();

// For document handling
  File? _clientDocument1;
  File? _clientDocument2;
  File? _clientDocument3;
  File? _workerDocument1;
  File? _workerDocument2;
  File? _workerDocument3;
  String? _clientDocument1Url;
  String? _clientDocument2Url;
  String? _clientDocument3Url;
  String? _workerDocument1Url;
  String? _workerDocument2Url;
  String? _workerDocument3Url;

  bool? ischecked = false;
  bool _isCompanyRegistration = false;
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
    context.closeKeyboard();
  }

  final CountryService _countryService = CountryService();
  List<CountryData> _countries = [];


  Future<void> _loadCountries() async {
    List<CountryData> countries = await _countryService.fetchCountries();
    setState(() {
      _countries = countries;
    });
  }

  CountryData? _selectedCountryClient,_selectedCountryWorker,_selectedCountryClientCompany;
  CityData? _selectedCityClient,_selectedCityWorker,_selectedCityClientCompany;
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
                    icon: Image.asset(
                      AppAssets.user,
                      width: 30.w,
                      height: 30.h,
                    ),
                    text: AppLocalizations.of(context).translate("login as client"),
                  ),
                  Tab(
                    icon: SvgPicture.asset(AppAssets.worker, width: 30.w, height: 30.h),
                    text: AppLocalizations.of(context).translate("login as worker"),
                  ),
                  // Tab(
                  //   icon: _isCompanyRegistration
                  //     ? SvgPicture.asset(AppAssets.company, width: 50.w, height: 30.h)
                  //     : SvgPicture.asset(AppAssets.worker, width: 30.w, height: 30.h),
                  //   text: _isCompanyRegistration
                  //       ? AppLocalizations.of(context).translate("login_as_company")
                  //       : AppLocalizations.of(context).translate("login as worker"),
                  // ),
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

                /// Combined Client/Company Registration
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            /// Worker option
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isCompanyRegistration = false;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: !_isCompanyRegistration,
                                    onChanged: (value) {
                                      setState(() {
                                        _isCompanyRegistration = !value!;
                                      });
                                    },
                                    activeColor: Colors.white,
                                    checkColor: kMainColor,
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("one_worker"),
                                    style: TextStyle(
                                      color: !_isCompanyRegistration ? Colors.white : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 20), // Add some spacing

                            /// Company option
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isCompanyRegistration = true;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: _isCompanyRegistration,
                                    onChanged: (value) {
                                      setState(() {
                                        _isCompanyRegistration = value!;
                                      });
                                    },
                                    activeColor: Colors.white,
                                    checkColor: kMainColor,
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("login_as_company"),
                                    style: TextStyle(
                                      color: _isCompanyRegistration ? Colors.white : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      _isCompanyRegistration
                      ?Form(
                        key: _companyClientFormKey,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              //height: 1000,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(30),
                                  topLeft: Radius.circular(30),
                                ),
                                color: Colors.white,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 25),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.fill,
                                          child: Text(
                                            AppLocalizations.of(context)
                                                .translate("register_company"),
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

                                    // Company Name
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyNameController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Company name is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("company_name"),
                                      prefix: Icons.business,
                                    ),
                                    const SizedBox(height: 15),

                                    // Activity Field
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyActivityController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Activity name is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("activity_name"),
                                      prefix: Icons.work_outline,
                                    ),
                                    const SizedBox(height: 15),

                                    // Code Number
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyCodeNumberController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Company code is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("company_code"),
                                      prefix: Icons.numbers,
                                    ),
                                    const SizedBox(height: 15),

                                    // Email
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyEmailController,
                                      type: TextInputType.emailAddress,
                                      validate: (value) {
                                        if (value!.isEmpty) return 'Email is required';
                                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                            .hasMatch(value)) {
                                          return 'Enter a valid email company';
                                        }
                                        return null;
                                      },
                                      label: AppLocalizations.of(context).translate("email_company"),
                                      prefix: Icons.email_outlined,
                                    ),
                                    const SizedBox(height: 15),

                                    // Mobile Number
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyMobileNumberController,
                                      type: TextInputType.phone,
                                      validate: (value) {
                                        if (value!.isEmpty) return 'Mobile number is required';
                                        return null;
                                      },
                                      label: AppLocalizations.of(context).translate("mobile_number_company"),
                                      prefix: Icons.phone_android,
                                    ),
                                    const SizedBox(height: 15),

                                    // Landline Number
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyLandlineNumberController,
                                      type: TextInputType.phone,
                                      validate: (value) {
                                        if (value!.isEmpty) return 'Landline is required';
                                        if (!RegExp(r'^[0-9]{7,15}$').hasMatch(value)) {
                                          return 'Enter a valid landline number';
                                        }
                                        return null;
                                      },
                                      label: AppLocalizations.of(context).translate("landline_number_company"),
                                      prefix: Icons.phone,
                                    ),
                                    const SizedBox(height: 15),

                                    // Owner Name
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyOwnerController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Owner name is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("owner_name"),
                                      prefix: Icons.person_outline,
                                    ),
                                    const SizedBox(height: 15),

                                    // Responsible Person
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: clientCompanyResponsibleNameController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Responsible person is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("responsible_person"),
                                      prefix: Icons.person_pin,
                                    ),
                                    const SizedBox(height: 15),

                                    // Document Uploads
                                    _buildClientDocumentUploadField(
                                      label: AppLocalizations.of(context).translate("commercial_license_1"),
                                      docNumber: 1,
                                      currentFile: _clientDocument1,
                                    ),
                                    _buildClientDocumentUploadField(
                                      label: AppLocalizations.of(context).translate("commercial_license_2"),
                                      docNumber: 2,
                                      currentFile: _clientDocument2,
                                    ),
                                    _buildClientDocumentUploadField(
                                      label: AppLocalizations.of(context).translate("commercial_license_3"),
                                      docNumber: 3,
                                      currentFile: _clientDocument3,
                                    ),

                                    const SizedBox(height: 15),

                                    // Country Dropdown
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: Colors.white,
                                      ),
                                      child: DropdownButtonFormField<CountryData>(
                                        value: _selectedCountryClientCompany,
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
                                            _selectedCountryClientCompany = newValue;
                                            _selectedCityClientCompany = null; // Reset selected city when country changes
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
                                        value: _selectedCityClientCompany,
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
                                            _selectedCityClientCompany = newValue;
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
                                        controller: clientCompanyPasswordController,
                                        type: TextInputType.visiblePassword,
                                        suffix: Icons.visibility_off,
                                        validate: (String? value) {
                                          if (value!.isEmpty || value.length < 8) {
                                            return 'password is too short';
                                          }
                                          return null;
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
                                        controller: clientCompanyConfirmPasswordController,
                                        type: TextInputType.visiblePassword,
                                        suffix: Icons.visibility_off,
                                        validate: (String? value) {
                                          if (value!.isEmpty) {
                                            return 'password is too short';
                                          }
                                          return null;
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
                                              backgroundColor: WidgetStateProperty.all<Color>(kMainColor),
                                              padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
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

                                    // Register Button
                                    defaultButton(
                                      function: _registerCompanyClient,
                                      text: AppLocalizations.of(context)
                                          .translate("register_company"),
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
                      )
                      :Form(
                        key: _clientFormKey,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              //height: 1000,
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
                                          return null;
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
                                          return null;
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
                                              backgroundColor: WidgetStateProperty.all<Color>(kMainColor),
                                              padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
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
                                                      .translate("add_location_first"),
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
                    ],
                  ),
                ),


                /// Combined Worker/Company Registration
                SingleChildScrollView(
                  child: Column(
                    children: [// Replace the Switch with a Checkbox version
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            /// Worker option
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isCompanyRegistration = false;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: !_isCompanyRegistration,
                                    onChanged: (value) {
                                      setState(() {
                                        _isCompanyRegistration = !value!;
                                      });
                                    },
                                    activeColor: Colors.white,
                                    checkColor: kMainColor,
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("one_worker"),
                                    style: TextStyle(
                                      color: !_isCompanyRegistration ? Colors.white : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 20), // Add some spacing

                            /// Company option
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isCompanyRegistration = true;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: _isCompanyRegistration,
                                    onChanged: (value) {
                                      setState(() {
                                        _isCompanyRegistration = value!;
                                      });
                                    },
                                    activeColor: Colors.white,
                                    checkColor: kMainColor,
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("login_as_company"),
                                    style: TextStyle(
                                      color: _isCompanyRegistration ? Colors.white : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Show either worker or company form based on toggle
                      _isCompanyRegistration
                          ? Form(
                        key: _companyWorkerFormKey,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(30),
                                  topLeft: Radius.circular(30),
                                ),
                                color: Colors.white,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 25),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.fill,
                                          child: Text(
                                            AppLocalizations.of(context)
                                                .translate("register_company"),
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

                                    // Company Name
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: companyNameController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Company name is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("company_name"),
                                      prefix: Icons.business,
                                    ),
                                    const SizedBox(height: 15),

                                    // Activity Field
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: activityController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Activity name is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("activity_name"),
                                      prefix: Icons.work_outline,
                                    ),
                                    const SizedBox(height: 15),

                                    // Code Number
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: codeNumberController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Company code is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("company_code"),
                                      prefix: Icons.numbers,
                                    ),
                                    const SizedBox(height: 15),

                                    // Email
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: companyEmailController,
                                      type: TextInputType.emailAddress,
                                      validate: (value) {
                                        if (value!.isEmpty) return 'Email is required';
                                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                            .hasMatch(value)) {
                                          return 'Enter a valid email company';
                                        }
                                        return null;
                                      },
                                      label: AppLocalizations.of(context).translate("email_company"),
                                      prefix: Icons.email_outlined,
                                    ),
                                    const SizedBox(height: 15),

                                    // Mobile Number
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: mobileNumberController,
                                      type: TextInputType.phone,
                                      validate: (value) {
                                        if (value!.isEmpty) return 'Mobile number is required';
                                        return null;
                                      },
                                      label: AppLocalizations.of(context).translate("mobile_number_company"),
                                      prefix: Icons.phone_android,
                                    ),
                                    const SizedBox(height: 15),

                                    // Landline Number
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: landlineNumberController,
                                      type: TextInputType.phone,
                                      validate: (value) {
                                        if (value!.isEmpty) return 'Landline is required';
                                        if (!RegExp(r'^[0-9]{7,15}$').hasMatch(value)) {
                                          return 'Enter a valid landline number';
                                        }
                                        return null;
                                      },
                                      label: AppLocalizations.of(context).translate("landline_number_company"),
                                      prefix: Icons.phone,
                                    ),
                                    const SizedBox(height: 15),

                                    // Owner Name
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: ownerController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Owner name is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("owner_name"),
                                      prefix: Icons.person_outline,
                                    ),
                                    const SizedBox(height: 15),

                                    // Responsible Person
                                    defaultFormField(
                                      fillColor: Colors.white,
                                      controller: responsibleNameController,
                                      type: TextInputType.text,
                                      validate: (value) => value!.isEmpty
                                          ? 'Responsible person is required'
                                          : null,
                                      label: AppLocalizations.of(context).translate("responsible_person"),
                                      prefix: Icons.person_pin,
                                    ),
                                    const SizedBox(height: 15),

                                    // Document Uploads
                                    _buildWorkerDocumentUploadField(
                                      label: AppLocalizations.of(context).translate("commercial_license_1"),
                                      docNumber: 1,
                                      currentFile: _workerDocument1,
                                    ),
                                    _buildWorkerDocumentUploadField(
                                      label: AppLocalizations.of(context).translate("commercial_license_2"),
                                      docNumber: 2,
                                      currentFile: _workerDocument2,
                                    ),
                                    _buildWorkerDocumentUploadField(
                                      label: AppLocalizations.of(context).translate("commercial_license_3"),
                                      docNumber: 3,
                                      currentFile: _workerDocument3,
                                    ),

                                    const SizedBox(height: 20),

                                    // Terms Checkbox
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: ischecked,
                                          activeColor: kMainColor,
                                          onChanged: (value) => setState(() => ischecked = value),
                                        ),
                                        Expanded(
                                          child: Text(
                                            AppLocalizations.of(context)
                                                .translate("accept_terms_and_conditions"),
                                            style: TextStyle(color: Colors.grey[700]),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),

                                    // Register Button
                                    defaultButton(
                                      function: _registerCompanyWorker,
                                      text: AppLocalizations.of(context)
                                          .translate("register_company"),
                                    ),
                                    const SizedBox(height: 20),

                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          : Form(
                        key: _workerFormKey,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              //height: 1000,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(30),
                                  topLeft: Radius.circular(30),
                                ),
                                color: Colors.white,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 25),
                                child: Column(
                                  children: [
                                    //const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.fill,
                                          child: Text(
                                            AppLocalizations.of(context)
                                                .translate("create_account_worker"),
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
                                          return null;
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
                                          return null;
                                        },
                                        label: AppLocalizations.of(context)
                                            .translate("confirm_password"),
                                        prefix: Icons.lock_outline,
                                      ),
                                    ),

                                    const SizedBox(height: 10),
                                    ElevatedButton.icon(
                                      style: ButtonStyle(
                                        backgroundColor: WidgetStateProperty.all<Color>(kMainColor),
                                        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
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
                                          if (_latitude == null || _longitude == null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  AppLocalizations.of(context)
                                                      .translate("add_location_first"),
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
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _registerCompanyWorker() async {
    if (!_companyWorkerFormKey.currentState!.validate()) return;
    if (ischecked != true) {
      Constants.showToast(
        msg: AppLocalizations.of(context)
            .translate("accept_terms_and_conditions"),
        gravity: ToastGravity.BOTTOM,
        color: AppColors.red,
      );
      return;
    }

    // if (_latitude == null || _longitude == null) {
    //   Constants.showToast(
    //     msg: AppLocalizations.of(context).translate("select_location_first"),
    //     gravity: ToastGravity.BOTTOM,
    //     color: AppColors.red,
    //   );
    //   return;
    // }

    // if (_document1 == null || _document2 == null || _document3 == null) {
    //   Constants.showToast(
    //     msg: AppLocalizations.of(context)
    //         .translate("upload_all_required_documents"),
    //     gravity: ToastGravity.BOTTOM,
    //     color: AppColors.red,
    //   );
    //   return;
    // }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CupertinoActivityIndicator(),
      ),
    );

    try {

      SharedPreferences prefs = await SharedPreferences.getInstance();
      final deviceToken = prefs.getString("device_token");

      final company = CompanyModel(
        name: companyNameController.text,
        activity: activityController.text,
        code_number: codeNumberController.text,
        email: companyEmailController.text,
        mobile_number: mobileNumberController.text,
        landline_number: landlineNumberController.text,
        document_1: _workerDocument1,
        document_2: _workerDocument2,
        document_3: _workerDocument3,
        owner: ownerController.text,
        responsible_name: responsibleNameController.text,
        deviceToken: deviceToken,
      );


      await BlocProvider.of<AuthCubit>(context).registerCompanyWorker(company);
      context.closeKeyboard();

      // Close loading dialog if still mounted
      if (mounted) Navigator.of(context).pop();

    } catch (e) {
      // Close loading dialog if still mounted
      if (mounted) Navigator.of(context).pop();

      Constants.showToast(
        msg: 'Registration failed: ${e.toString()}',
        gravity: ToastGravity.BOTTOM,
        color: AppColors.red,
      );
      log("Errrro${e.toString()}");
    }
  }

  Future<void> _registerCompanyClient() async {
    if (!_companyClientFormKey.currentState!.validate()) return;
    if (clientCompanyPasswordController.text !=
        clientCompanyConfirmPasswordController.text) {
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
      Constants.showToast(
        msg: AppLocalizations.of(context)
            .translate("accept_terms_and_conditions"),
        gravity: ToastGravity.BOTTOM,
        color: AppColors.red,
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .translate("add_location_first"),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // if (_document1 == null || _document2 == null || _document3 == null) {
    //   Constants.showToast(
    //     msg: AppLocalizations.of(context)
    //         .translate("upload_all_required_documents"),
    //     gravity: ToastGravity.BOTTOM,
    //     color: AppColors.red,
    //   );
    //   return;
    // }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CupertinoActivityIndicator(),
      ),
    );

    try {

      SharedPreferences prefs = await SharedPreferences.getInstance();
      final deviceToken = prefs.getString("device_token");

      final company = CompanyModel(
        isCompany: "1",
        name: clientCompanyNameController.text,
        email: clientCompanyEmailController.text,
        mobile_number: clientCompanyMobileNumberController.text,
        password: clientCompanyPasswordController.text,
        activity: clientCompanyActivityController.text,
        code_number: clientCompanyCodeNumberController.text,
        cityId: _selectedCityClientCompany?.id.toString(),
        latitude: _latitude,
        longitude: _longitude,
        landline_number: clientCompanyLandlineNumberController.text,
        document_1: _clientDocument1,
        document_2: _clientDocument2,
        document_3: _clientDocument3,
        owner: clientCompanyOwnerController.text,
        responsible_name: clientCompanyResponsibleNameController.text,
        deviceToken: deviceToken,
      );


      await BlocProvider.of<AuthCubit>(context).registerCompanyUser(company);
      context.closeKeyboard();

      // Close loading dialog if still mounted
      if (mounted) Navigator.of(context).pop();

    } catch (e) {
      // Close loading dialog if still mounted
      if (mounted) Navigator.of(context).pop();

      Constants.showToast(
        msg: 'Registration failed: ${e.toString()}',
        gravity: ToastGravity.BOTTOM,
        color: AppColors.red,
      );
      log("Errrro${e.toString()}");
    }
  }

  //  this method to handle document picking
  Future<void> _pickClientDocument(int docNumber) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      final file = File(result.files.single.path!);
      setState(() {
        switch (docNumber) {
          case 1:
            _clientDocument1 = file;
            break;
          case 2:
            _clientDocument2 = file;
            break;
          case 3:
            _clientDocument3 = file;
            break;
        }
      });

      // Here you would typically upload the file to your server
      // and get the URL which you would store in _document1Url, etc.
    }
  }

  //  this method to handle document picking
  Future<void> _pickWorkerDocument(int docNumber) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      final file = File(result.files.single.path!);
      setState(() {
        switch (docNumber) {
          case 1:
            _clientDocument1 = file;
            break;
          case 2:
            _clientDocument2 = file;
            break;
          case 3:
            _clientDocument3 = file;
            break;
        }
      });

      // Here you would typically upload the file to your server
      // and get the URL which you would store in _document1Url, etc.
    }
  }

  //  this widget for document upload fields
  Widget _buildClientDocumentUploadField({
    required String label,
    required int docNumber,
    File? currentFile,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _pickClientDocument(docNumber),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.attach_file, color: kMainColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    currentFile?.path.split('/').last ?? AppLocalizations.of(context).translate("select_file"),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (currentFile != null)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        switch (docNumber) {
                          case 1:
                            _clientDocument1 = null;
                            _clientDocument1Url = null;
                            break;
                          case 2:
                            _clientDocument2 = null;
                            _clientDocument2Url = null;
                            break;
                          case 3:
                            _clientDocument3 = null;
                            _clientDocument3Url = null;
                            break;
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  //  this widget for document upload fields
  Widget _buildWorkerDocumentUploadField({
    required String label,
    required int docNumber,
    File? currentFile,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _pickWorkerDocument(docNumber),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.attach_file, color: kMainColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    currentFile?.path.split('/').last ?? AppLocalizations.of(context).translate("select_file"),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (currentFile != null)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        switch (docNumber) {
                          case 1:
                            _clientDocument1 = null;
                            _clientDocument1Url = null;
                            break;
                          case 2:
                            _clientDocument2 = null;
                            _clientDocument2Url = null;
                            break;
                          case 3:
                            _clientDocument3 = null;
                            _clientDocument3Url = null;
                            break;
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}