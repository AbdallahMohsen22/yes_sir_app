import 'dart:developer';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:yes_sir/cubits/cities/city_model.dart';
import 'package:yes_sir/cubits/cities/city_service.dart';
import 'package:yes_sir/cubits/countries/country_model.dart';
import 'package:yes_sir/cubits/countries/country_service.dart';
import 'package:yes_sir/layout/root_view.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../cubits/make_order/make_order_cuibt.dart';
import '../../cubits/make_order/make_order_state.dart';
import '../../models/one_service_model.dart';
import '../../provider/cart_provider.dart';
import '../../shared/shared/app_colors.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/shared_constants.dart';
import '../maps/map_screen.dart';

class ReservationDetails extends StatefulWidget {
  final List<ServiceModel> cartItems;

  const ReservationDetails({super.key, required this.cartItems});

  @override
  _ReservationDetailsState createState() => _ReservationDetailsState();
}

class _ReservationDetailsState extends State<ReservationDetails> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController addressController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController noteController = TextEditingController();
  bool _canAddProduct = false; // Default value for can_add_product
 // bool _addToReport = false; // Default value for add_to_report
  File? _selectedImage; // To store the selected image
  final ImagePicker _picker = ImagePicker();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        // Format the time as HH:mm
        timeController.text = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }
  Future<void> _showImagePickerModal() async {
    await showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(AppLocalizations.of(context).translate("camera")),
                onTap: () {
                  Navigator.pop(context); // Close the modal
                  _pickImage(ImageSource.camera); // Open camera
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(AppLocalizations.of(context).translate("gallery")),
                onTap: () {
                  Navigator.pop(context); // Close the modal
                  _pickImage(ImageSource.gallery); // Open gallery
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String? _latitude;
  String? _longitude;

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
          Constants.showToast(msg:'تم الحصول علي موقعك',
              gravity: ToastGravity.BOTTOM,
              color: AppColors.green);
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
  CountryData? _selectedCountry;
  CityData? _selectedCity;
  List<CityData> _cities = [];

  Future<void> _fetchCities(int countryId) async {
    CityService cityService = CityService();
    List<CityData> cities = await cityService.fetchCities(countryId);
    setState(() {
      _cities = cities;
    });
  }

  @override
  void initState() {
    super.initState();
    // Set the current date and time
    dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    timeController.text = DateFormat('HH:mm').format(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      log("IS User worker??? $worker");
      log("City_id??? $city_id");
      log("Country_id??? $country_id");
    });
    _loadCountries();
    _fetchCities(country_id!).then((_) {
      // Set the initial city after fetching cities
      if (city_id != null) {
        _selectedCity = _cities.firstWhere(
              (city) => city.id == city_id,
          orElse: () => CityData(), // Handle the case where no match is found
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    // Group services by trade_id
    final Map<int, List<ServiceModel>> groupedServices = {};
    for (var item in widget.cartItems) {
      final tradeId = item.data!.tradeId!;
      if (!groupedServices.containsKey(tradeId)) {
        groupedServices[tradeId] = [];
      }
      groupedServices[tradeId]!.add(item);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Text(AppLocalizations.of(context).translate("make_order")),
      ),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is OrderSuccess) {

            Constants.showToast(msg:'Order Created Successfully!',
                gravity: ToastGravity.BOTTOM,
                color: AppColors.green);

            navigateAndFinish(context, const RootView());
            cartProvider.clearCart();
          } else if (state is OrderFailure) {

            Constants.showToast(msg:'Error: ${state.error}',
                gravity: ToastGravity.BOTTOM,
                color: AppColors.red);
          }
        },
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CupertinoActivityIndicator());
          }
          return SingleChildScrollView(
            child: Padding(
              padding:  EdgeInsets.symmetric(horizontal: 25.h,vertical: 15.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var tradeId in groupedServices.keys)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(
                          //   AppLocalizations.of(context).translate("trade") + " $tradeId",
                          //   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          // ),
                          //const SizedBox(height: 8),
                          for (var item in groupedServices[tradeId]!)
                            ServiceItem(
                              serviceName: language== "en" ? item.data?.titleEn ?? "": item.data?.titleAr ?? "",
                              price: item.data!.price ?? 0,
                              quantity: item.data!.quantity ?? 0,
                              // onQuantityChanged: (quantity) {
                              //   cartProvider.updateQuantity(
                              //     serviceId: item.data!.id.toString(),
                              //     quantity: quantity,
                              //   );
                              // },
                            ),
                          const SizedBox(height: 16),
                        ],
                      ),

                    Text(
                      AppLocalizations.of(context).translate("order details"),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),

                    ///add address
                    Text(
                      "*${AppLocalizations.of(context).translate("address")}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: const Color(0xFFE8EFF3),
                            ),
                            child: defaultFormField(
                              fillColor: Colors.white,
                              controller: addressController,
                              type: TextInputType.name,
                              validate: (String? value) {
                                if (value!.isEmpty) {
                                  return 'please enter your address';
                                }
                                return null;
                              },
                              label: AppLocalizations.of(context).translate("add_address"),
                               prefix: Icons.location_city_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                            onPressed: _getCurrentLocation,
                            icon: const Icon(Icons.location_on,size: 30,color: Colors.blue,),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),

                    /// City Dropdown
                    Text(
                      "*${AppLocalizations.of(context).translate("city")}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: DropdownButtonFormField<CityData>(
                        value: _selectedCity, // Initial value
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).translate("select city"),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.black),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: Colors.blue, width: 2),
                          ),
                        ),
                        items: _cities.map((CityData city) {
                          return DropdownMenuItem<CityData>(
                            value: city,
                            child: Text(city.title_ar ?? ''),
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
                    const SizedBox(height: 16),

                    ///arrival_date
                    Text(
                      "*${AppLocalizations.of(context).translate("arrival_date")}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: dateController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        hintText: AppLocalizations.of(context).translate("enter_date"),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () => _selectDate(context),
                        ),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 16),

                    ///arrival time
                    Text(
                      "*${AppLocalizations.of(context).translate("arrival_time")}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: timeController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        hintText: AppLocalizations.of(context).translate("enter_time"),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.access_time),
                          onPressed: () => _selectTime(context),
                        ),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 16),

                    ///Notes
                    Text(
                       AppLocalizations.of(context).translate("details"),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      decoration:  InputDecoration(
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        hintText: AppLocalizations.of(context).translate("add_details"),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    CheckboxListTile(
                      title: Text(AppLocalizations.of(context).translate("can_add_product")),
                      value: _canAddProduct,
                      onChanged: (value) {
                        setState(() {
                          _canAddProduct = value ?? false;
                        });
                      },
                      activeColor: kMainColor,
                    ),
                    // CheckboxListTile(
                    //   title: Text(AppLocalizations.of(context).translate("add_to_report")),
                    //   value: _addToReport,
                    //   onChanged: (value) {
                    //     setState(() {
                    //       _addToReport = value ?? false;
                    //     });
                    //   },
                    //   activeColor: kMainColor,
                    // ),
                    const SizedBox(height: 16),

                    /// Photo Upload Section
                    Text(
                      AppLocalizations.of(context).translate("upload_photo"),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: GestureDetector(
                        onTap: _showImagePickerModal, // Trigger the image picker modal
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: _selectedImage != null
                              ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                              : const Icon(
                            Icons.add_a_photo,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),


                    defaultButton(
                      function: () async {
                        if (addressController.text.isEmpty ||
                            dateController.text.isEmpty ||
                            timeController.text.isEmpty
                            //|| noteController.text.isEmpty
                        ) {
                          Constants.showToast(
                            msg: 'Please enter all fields',
                            gravity: ToastGravity.BOTTOM,
                            color: AppColors.red,
                          );
                          return;
                        }



                        // Create orders for each group of services
                        for (var tradeId in groupedServices.keys) {
                          final services = groupedServices[tradeId]!;

                          await context.read<OrderCubit>().makeOrder(
                            tradeId: tradeId,
                            note: noteController.text,
                            photo: _selectedImage,
                            visitDate: dateController.text,
                            visitTime: timeController.text,
                            realAddress: addressController.text,
                            lat: _latitude ?? latitude!.toString(),
                            lng: _longitude ?? longitude!.toString(),
                            cityId: _selectedCity?.id ?? city_id,
                            canAddProduct: _canAddProduct ? 1 : 0, // Send 1 if selected, 0 if not
                            addToReport:1,            //_addToReport ? 1 : 0,        // Send 1 if selected, 0 if not
                            services: services.map((item) => {
                              "service_id": item.data!.id,
                              "quantity": item.data!.quantity,
                            }).toList(),
                          );

                          log("tradeId: $tradeId || services: $services");
                          log("latitude: ${_latitude ?? latitude!.toString()} || longitude: ${_longitude ?? _longitude!.toString()}");
                          log("_selectedCity: ${_selectedCity!.id}");
                        }
                      },
                      text: AppLocalizations.of(context).translate("make_order"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ServiceItem extends StatelessWidget {
  final String serviceName;
  final int price;
  final int quantity;
  //final Function(int) onQuantityChanged;

  const ServiceItem({
    required this.serviceName,
    required this.price,
    required this.quantity,
    //required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(.9),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(serviceName),
            Text('$price * $quantity = ${price * quantity}'),
            //QuantitySelector(onQuantityChanged: onQuantityChanged),
          ],
        ),
      ),
    );
  }
}

class QuantitySelector extends StatelessWidget {
  final Function(int) onQuantityChanged;

  const QuantitySelector({required this.onQuantityChanged});

  @override
  Widget build(BuildContext context) {
    int quantity = 0;

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: () {
            if (quantity > 0) {
              quantity--;
              onQuantityChanged(quantity);
            }
          },
        ),
        Text('$quantity'),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            quantity++;
            onQuantityChanged(quantity);
          },
        ),
      ],
    );
  }
}