import 'dart:convert';

import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/models/user.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/auth/login_page.dart';
import 'package:siopay/utils/custom_dropdown_field.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/models/country.dart' as c;
import 'package:siopay/l10n/app_localizations.dart';

class DSKycInfoTab extends StatefulWidget {
  const DSKycInfoTab({super.key, required this.callback, required this.back});
  final Function callback;
  final Function back;

  @override
  State<DSKycInfoTab> createState() => _DSKycInfoTabState();
}

class _DSKycInfoTabState extends State<DSKycInfoTab>
    with AutomaticKeepAliveClientMixin {
  late UserDetails user;
  late KycStatus kycStatus;

  static const List<Map<String, String>> occupationList = [
    {'label': 'Crop Farmer', 'value': 'crop_farmer'},
    {'label': 'Construction Managers', 'value': 'construction_managers'},
    {'label': 'Engineering Managers', 'value': 'engineering_managers'},
    {'label': 'Manufacturers', 'value': 'manufacturers'},
    {'label': 'ICT Managers', 'value': 'ict_managers'},
    {'label': 'Electrical Engineers', 'value': 'electrical_engineers'},
    {'label': 'Electronics Engineers', 'value': 'electronics_engineers'},
  ];
  static const List<Map<String, String>> sourceOfFundList = [
    {'label': 'Inheritance', 'value': 'inheritance'},
    {'label': 'Pension fund', 'value': 'pension_fund'},
    {'label': 'Savings', 'value': 'savings'},
    {'label': 'Salary', 'value': 'salary'},
    {'label': 'Property sales', 'value': 'property_sales'},
    {'label': 'Dividend payment', 'value': 'dividend_payment'},
  ];

  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;
  bool madeChanges = false;

  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final otherNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  DateTime birthday = DateTime.now();
  final addressController = TextEditingController();
  final nationalityController = TextEditingController();
  final birthCityController = TextEditingController();
  final birthCountryController = TextEditingController();
  final birthStateController = TextEditingController();
  c.States? selectedBirthState;
  List<c.States> availableStates = [];

  final nationalityFieldController = TextEditingController();
  final placeOfBirthController = TextEditingController();
  final occupationController = TextEditingController();
  final sourceOfFundController = TextEditingController();

  // Residence address fields
  c.Countries? selectedResidenceCountry;
  c.States? selectedResidenceState;
  c.Cities? selectedResidenceCity;
  List<c.States> availableResidenceStates = [];
  List<c.Cities> availableResidenceCities = [];
  final residenceCountryController = TextEditingController();
  final residenceStateController = TextEditingController();
  final residenceCityController = TextEditingController();
  final postalCodeController = TextEditingController();
  final streetNoController = TextEditingController();

  bool obscured = true;
  bool changePassword = false;

  // List<c.Country> _countries = [];
  c.Countries? selectedCountry;
  c.Countries? placeOfBirth;
  c.Cities? selectedBirthCity;
  String? gender;
  String? occuption;
  String? sourceOfFund;

  static List<c.Countries> fromcountries = [];
  List<c.Cities> availableCities = [];
  NetworkResult countriesResult = NetworkResult.loading('');
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    user = userService.userDetails;
    kycStatus = kycService.kycStatus;
    selectedResidenceCountry = null;
    selectedResidenceState = null;
    selectedResidenceCity = null;

    selectedCountry = null;
    placeOfBirth = null;
    selectedBirthCity = null;
    selectedBirthState = null;

    // _countries = countries
    //     .map((e) => c.Country(
    //           id: int.parse(e.dialCode),
    //           name: e.name,
    //           code: e.code,
    //         ))
    //     .toList();
    if (kycStatus.info) {
      setForm();
    } else {
      firstnameController.text = user.firstname;
      lastnameController.text = user.lastname;
      phoneController.text = user.phone;
      emailController.text = user.email;
    }
    _getCountries();
  }

  Future<void> _getCountries() async {
    try {
      final result = await transferService.getCountries();

      if (!mounted) return;

      if (result is SuccessState) {
        fromcountries = result.value.data.countries;

        setState(() {
          setCountryForm();
        });
      } else if (result is ErrorState) {
        setState(() {
          countriesResult = result;
        });
      }
    } catch (e, stack) {
      if (!mounted) return;
      setState(() {
        countriesResult = NetworkResult.error('Failed to load countries');
      });
    }
  }

  setForm() {
    var savedData = kycStatus.data['info'];

    if (savedData == null) return;

    if (savedData is String) {
      Map<String, dynamic> data = jsonDecode(savedData);

      firstnameController.text = data['firstname'] ?? user.firstname;
      lastnameController.text = data['lastname'] ?? user.lastname;
      phoneController.text = data['phone'] ?? user.phone;
      emailController.text = data['email'] ?? user.email;
      addressController.text = data['address'] ?? '';

      // New fields
      nationalityFieldController.text = data['nationality'] ?? '';
      placeOfBirthController.text = data['place_of_birth'] ?? '';
      occuption = data['occupation'] ?? '';
      sourceOfFund = data['source_of_fund'] ?? '';

      // Residence fields
      try {
        selectedResidenceCountry = fromcountries.firstWhere(
            (e) => e.id == int.parse(data['residence_country'].toString()),
            orElse: () => c.Countries());
        residenceCountryController.text = selectedResidenceCountry?.name ?? '';
        availableResidenceStates = selectedResidenceCountry?.states ?? [];
        if (data['residence_state'] != null) {
          selectedResidenceState = availableResidenceStates.firstWhere(
              (e) => e.id == int.parse(data['residence_state'].toString()));
          residenceStateController.text = selectedResidenceState?.name ?? '';
          availableResidenceCities = selectedResidenceCountry?.city ?? [];
          if (data['residence_city'] != null) {
            selectedResidenceCity = availableResidenceCities.firstWhere(
                (e) => e.id == int.parse(data['residence_city'].toString()));
            residenceCityController.text = selectedResidenceCity?.name ?? '';
          }
        }
        postalCodeController.text = data['postal_code']?.toString() ?? '';
        streetNoController.text = data['street_no']?.toString() ?? '';
      } catch (_) {}

      birthday =
          data['dob'] == null ? DateTime.now() : DateTime.parse(data['dob']);
      dobController.text = data['dob'] ??
          Utils.formatDateNoTimeDD(birthday.toString(), format: 'yyyy-MM-dd');
      try {
        // fromcountries
        //                       .firstWhere(
        //                         (c) => c.id == item.beneficiary?.countryId,
        //                         orElse: () => c.Countries(),
        //                       )
        //                       ?.name ??
        //                   ''
        selectedCountry = fromcountries
            .firstWhere((e) => e.id == int.parse(data['nationality']));
        nationalityController.text = selectedCountry?.name ?? '';
      } catch (_) {}

      try {
        placeOfBirth = fromcountries
            .firstWhere((e) => e.id == int.parse(data['birth_country']));
        birthCountryController.text = placeOfBirth?.name ?? '';
        availableStates = placeOfBirth?.states ?? [];
        // Set the selected birth state if it exists
        if (data['birth_state'] != null) {
          try {
            selectedBirthState = availableStates
                .firstWhere((e) => e.id == int.parse(data['birth_state']));
            birthStateController.text = selectedBirthState?.name ?? '';
          } catch (_) {}
        }
        // Update available cities for the selected birth state
        availableCities = placeOfBirth?.city ?? [];
        // Set the selected birth city if it exists
        if (data['birth_city'] != null) {
          try {
            selectedBirthCity = availableCities
                .firstWhere((e) => e.id == int.parse(data['birth_city']));
            birthCityController.text = selectedBirthCity?.name ?? '';
          } catch (_) {}
        }
      } catch (_) {}

      gender = data['gender'] == 'M' ? 'Male' : 'Female';
    } else if (savedData is Map<String, dynamic>) {
      firstnameController.text =
          savedData["info"]['firstname'] ?? user.firstname;
      lastnameController.text = savedData["info"]['lastname'] ?? user.lastname;
      addressController.text = savedData["info"]['address'] ?? '';
      phoneController.text = savedData["info"]['phone'] ?? user.phone;
      emailController.text = savedData["info"]['email'] ?? user.email;
      // New fields
      nationalityFieldController.text = savedData["info"]['nationality'] ?? '';
      placeOfBirthController.text = savedData["info"]['place_of_birth'] ?? '';
      occuption = savedData["info"]['occupation'] ?? '';
      sourceOfFund = savedData["info"]['source_of_fund'] ?? '';

      // Residence fields
      try {
        selectedResidenceCountry = fromcountries.firstWhere((e) =>
            e.id ==
            int.parse(savedData["info"]['residence_country'].toString()));
        residenceCountryController.text = selectedResidenceCountry?.name ?? '';
        availableResidenceStates = selectedResidenceCountry?.states ?? [];
        if (savedData["info"]['residence_state'] != null) {
          selectedResidenceState = availableResidenceStates.firstWhere((e) =>
              e.id ==
              int.parse(savedData["info"]['residence_state'].toString()));
          residenceStateController.text = selectedResidenceState?.name ?? '';
          availableResidenceCities = selectedResidenceCountry?.city ?? [];
          if (savedData["info"]['residence_city'] != null) {
            selectedResidenceCity = availableResidenceCities.firstWhere((e) =>
                e.id ==
                int.parse(savedData["info"]['residence_city'].toString()));
            residenceCityController.text = selectedResidenceCity?.name ?? '';
          }
        }
        postalCodeController.text =
            savedData["info"]['postal_code']?.toString() ?? '';
        streetNoController.text =
            savedData["info"]['street_no']?.toString() ?? '';
      } catch (_) {}

      birthday = savedData["info"]['dob'] == null
          ? DateTime.now()
          : DateTime.parse(savedData["info"]['dob']);
      dobController.text = savedData["info"]['dob'] ??
          Utils.formatDateNoTimeDD(birthday.toString(), format: 'yyyy-MM-dd');
      try {
        // fromcountries
        //                       .firstWhere(
        //                         (c) => c.id == item.beneficiary?.countryId,
        //                         orElse: () => c.Countries(),
        //                       )
        //                       ?.name ??
        //                   ''
        selectedCountry = fromcountries.firstWhere(
            (e) => e.id == int.parse(savedData["info"]['nationality']));
        nationalityController.text = selectedCountry?.name ?? '';
      } catch (_) {}

      try {
        placeOfBirth = fromcountries.firstWhere(
            (e) => e.id == int.parse(savedData["info"]['birth_country']));
        birthCountryController.text = placeOfBirth?.name ?? '';
        availableStates = placeOfBirth?.states ?? [];
        // Set the selected birth state if it exists
        if (savedData["info"]['birth_state'] != null) {
          try {
            selectedBirthState = availableStates.firstWhere(
                (e) => e.id == int.parse(savedData["info"]['birth_state']));
            birthStateController.text = selectedBirthState?.name ?? '';
          } catch (_) {}
        }
        // Update available cities for the selected birth state
        availableCities = placeOfBirth?.city ?? [];
        // Set the selected birth city if it exists
        if (savedData["info"]['birth_city'] != null) {
          try {
            selectedBirthCity = availableCities.firstWhere(
                (e) => e.id == int.parse(savedData["info"]['birth_city']));
            birthCityController.text = selectedBirthCity?.name ?? '';
          } catch (_) {}
        }
      } catch (_) {}

      gender = savedData["info"]['gender'] == 'M' ? 'Male' : 'Female';

      // New fields
    }
    setState(() {});
  }

  setCountryForm() {
    var savedData = kycStatus.data['info'];

    if (savedData == null) return;

    if (savedData is String) {
      Map<String, dynamic> data = jsonDecode(savedData);

      // Residence fields
      try {
        selectedResidenceCountry = fromcountries.firstWhere(
            (e) => e.id == int.parse(data['residence_country'].toString()),
            orElse: () => c.Countries());
        residenceCountryController.text = selectedResidenceCountry?.name ?? '';
        availableResidenceStates = selectedResidenceCountry?.states ?? [];
        if (data['residence_state'] != null) {
          selectedResidenceState = availableResidenceStates.firstWhere(
              (e) => e.id == int.parse(data['residence_state'].toString()));
          residenceStateController.text = selectedResidenceState?.name ?? '';
          availableResidenceCities = selectedResidenceCountry?.city ?? [];
          if (data['residence_city'] != null) {
            selectedResidenceCity = availableResidenceCities.firstWhere(
                (e) => e.id == int.parse(data['residence_city'].toString()));
            residenceCityController.text = selectedResidenceCity?.name ?? '';
          }
        }
      } catch (_) {}

      try {
        selectedCountry = fromcountries
            .firstWhere((e) => e.id == int.parse(data['nationality']));
        nationalityController.text = selectedCountry?.name ?? '';
      } catch (_) {}

      try {
        placeOfBirth = fromcountries
            .firstWhere((e) => e.id == int.parse(data['birth_country']));
        birthCountryController.text = placeOfBirth?.name ?? '';
        availableStates = placeOfBirth?.states ?? [];
        // Set the selected birth state if it exists
        if (data['birth_state'] != null) {
          try {
            selectedBirthState = availableStates
                .firstWhere((e) => e.id == int.parse(data['birth_state']));
            birthStateController.text = selectedBirthState?.name ?? '';
          } catch (_) {}
        }
        // Update available cities for the selected birth state
        availableCities = placeOfBirth?.city ?? [];
        // Set the selected birth city if it exists
        if (data['birth_city'] != null) {
          try {
            selectedBirthCity = availableCities
                .firstWhere((e) => e.id == int.parse(data['birth_city']));
            birthCityController.text = selectedBirthCity?.name ?? '';
          } catch (_) {}
        }
      } catch (_) {}
    } else if (savedData is Map<String, dynamic>) {
      // Residence fields
      try {
        selectedResidenceCountry = fromcountries.firstWhere((e) =>
            e.id ==
            int.parse(savedData["info"]['residence_country'].toString()));
        residenceCountryController.text = selectedResidenceCountry?.name ?? '';
        availableResidenceStates = selectedResidenceCountry?.states ?? [];
        if (savedData["info"]['residence_state'] != null) {
          selectedResidenceState = availableResidenceStates.firstWhere((e) =>
              e.id ==
              int.parse(savedData["info"]['residence_state'].toString()));
          residenceStateController.text = selectedResidenceState?.name ?? '';
          availableResidenceCities = selectedResidenceCountry?.city ?? [];
          if (savedData["info"]['residence_city'] != null) {
            selectedResidenceCity = availableResidenceCities.firstWhere((e) =>
                e.id ==
                int.parse(savedData["info"]['residence_city'].toString()));
            residenceCityController.text = selectedResidenceCity?.name ?? '';
          }
        }
      } catch (_) {}

      try {
        // fromcountries
        //                       .firstWhere(
        //                         (c) => c.id == item.beneficiary?.countryId,
        //                         orElse: () => c.Countries(),
        //                       )
        //                       ?.name ??
        //                   ''
        selectedCountry = fromcountries.firstWhere(
            (e) => e.id == int.parse(savedData["info"]['nationality']));
        nationalityController.text = selectedCountry?.name ?? '';
      } catch (_) {}

      try {
        placeOfBirth = fromcountries.firstWhere(
            (e) => e.id == int.parse(savedData["info"]['birth_country']));
        birthCountryController.text = placeOfBirth?.name ?? '';
        availableStates = placeOfBirth?.states ?? [];
        // Set the selected birth state if it exists
        if (savedData["info"]['birth_state'] != null) {
          try {
            selectedBirthState = availableStates.firstWhere(
                (e) => e.id == int.parse(savedData["info"]['birth_state']));
            birthStateController.text = selectedBirthState?.name ?? '';
          } catch (_) {}
        }
        // Update available cities for the selected birth state
        availableCities = placeOfBirth?.city ?? [];
        // Set the selected birth city if it exists
        if (savedData["info"]['birth_city'] != null) {
          try {
            selectedBirthCity = availableCities.firstWhere(
                (e) => e.id == int.parse(savedData["info"]['birth_city']));
            birthCityController.text = selectedBirthCity?.name ?? '';
          } catch (_) {}
        }
      } catch (_) {}

      // New fields
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: fromcountries.length == 0
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SizedBox.expand(
              child: _body(context),
            ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    super.build(context); // for AutomaticKeepAliveClientMixin
    return SingleChildScrollView(
      controller: _scrollController,
      physics: theme.bouncingPhysics,
      // padding: theme.screenPadding,
      child: Form(
        key: _formKey,
        autovalidateMode: validationMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.namesAsOnIdDocument,
                    style: theme.mediumTxt,
                  ),
                  Gap(20.h),

                  ///NAME FIELD
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FormLabel(label: l10n.firstName),
                            TextFormField(
                              controller: firstnameController,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              enableSuggestions: true,
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                              decoration: theme.formDeco.copyWith(
                                  prefixIcon: Icon(
                                    Icons.person,
                                    color: theme.primaryColor,
                                  ),
                                  hintText: l10n.firstName),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return l10n.enterName;
                                }

                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      Gap(10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FormLabel(label: l10n.lastName),
                            TextFormField(
                              controller: lastnameController,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              enableSuggestions: true,
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                              decoration: theme.formDeco.copyWith(
                                  prefixIcon: Icon(
                                    Icons.person,
                                    color: theme.primaryColor,
                                  ),
                                  hintText: l10n.lastName),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return l10n.enterLastName;
                                }

                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Gap(20.h),

                  // const FormLabel(label: 'Other Names (optional)'),
                  // SizedBox(
                  //   width: _size.width * .6,
                  //   child: TextFormField(
                  //     controller: otherNameController,
                  //     keyboardType: TextInputType.name,
                  //     textInputAction: TextInputAction.next,
                  //     enableSuggestions: true,
                  //     style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  //     decoration: theme.formDeco.copyWith(
                  //       prefixIcon: Icon(
                  //         Icons.person,
                  //         color: theme.primaryColor,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Gap(20.h),

                  ///EMAIL FIELD
                  FormLabel(label: l10n.email),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: false,
                    enableSuggestions: true,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                        hintText: l10n.email,
                        prefixIcon: Icon(
                          Icons.email,
                          color: theme.primaryColor,
                        )),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.enterEmail;
                      }

                      if (!Utils.isEmail(val)) {
                        return l10n.invalidEmail;
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///PHONE FIELD
                  FormLabel(label: l10n.phoneNo),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    enabled: false,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      hintText: '*********',
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.phone,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                          /*Text(
                          '+234 ',
                          style: theme.mediumTxt
                      ),*/
                        ],
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.enterPhone;
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///DOB FIELD
                  FormLabel(label: l10n.dateOfBirth),
                  InkWell(
                    onTap: () async {
                      var res = await showDatePicker(
                        context: context,
                        firstDate: DateTime(1900, 1, 1),
                        currentDate: birthday,
                        lastDate: DateTime(2050, 1, 1),
                      );

                      if (res is DateTime) {
                        birthday = res;

                        setState(() {
                          dobController.text = Utils.formatDateNoTimeDD(
                              res.toString(),
                              format: 'yyy-MM-dd');
                        });
                      }
                    },
                    child: TextFormField(
                      controller: dobController,
                      keyboardType: TextInputType.datetime,
                      textInputAction: TextInputAction.next,
                      enableSuggestions: true,
                      enabled: false,
                      style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                      decoration: theme.formDeco.copyWith(
                        prefixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Gap(10.w),
                            Icon(
                              Icons.calendar_month,
                              color: theme.primaryColor,
                            ),
                            Gap(10.w),
                          ],
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return l10n.enterDateOfBirth;
                        }

                        return null;
                      },
                    ),
                  ),
                  Gap(20.h),

                  FormLabel(label: l10n.birthCountry),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: fromcountries.isEmpty
                        ? TextFormField(
                            controller: birthCountryController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.loadingCountries,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.flag,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              if (placeOfBirth != null)
                                Padding(
                                  padding: EdgeInsets.only(left: 12.w),
                                  child: Flag.fromString(
                                    placeOfBirth!.id.toString(),
                                    width: 25.r,
                                    height: 25.r,
                                  ),
                                ),
                              Expanded(
                                child: CustomDropDownSearch(
                                  validator: (p0) {
                                    if (p0 == null) {
                                      return l10n.selectBirthCountry;
                                    }
                                    return null;
                                  },
                                  searchText: l10n.searchBirthCountry,
                                  hintText: l10n.searchBirthCountry,
                                  maxPopupHeight: 250,
                                  showSearchbar: true,
                                  filterFn: (p0, p1) {
                                    return (p0?.toString() ?? '')
                                        .toLowerCase()
                                        .contains(p1.toLowerCase());
                                  },
                                  itemAsString: (val) => val.toString(),
                                  selectedItem: placeOfBirth?.name,
                                  items: fromcountries
                                      .map((e) => e.name ?? "")
                                      .toList(),
                                  onChanged: (newValue) {
                                    setState(() {
                                      placeOfBirth = fromcountries.firstWhere(
                                          (e) => newValue == e.name);
                                      availableStates =
                                          placeOfBirth?.states ?? [];
                                      selectedBirthState = null;
                                      birthStateController.clear();
                                      availableCities =
                                          placeOfBirth?.city ?? [];
                                      selectedBirthCity = null;
                                      birthCityController.clear();
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                  Gap(20.h),
                  FormLabel(label: l10n.birthState),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: placeOfBirth == null
                        ? TextFormField(
                            controller: birthStateController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.selectBirthCountryFirst,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.location_city,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : availableStates.isEmpty
                            ? TextFormField(
                                controller: birthStateController,
                                enabled: false,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp),
                                decoration: theme.formDeco.copyWith(
                                  hintText: l10n.noStatesAvailable,
                                  prefixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Gap(10.w),
                                      Icon(
                                        Icons.location_city,
                                        color: theme.primaryColor,
                                      ),
                                      Gap(10.w),
                                    ],
                                  ),
                                ),
                              )
                            : CustomDropDownSearch(
                                validator: (p0) {
                                  if (p0 == null) {
                                    return l10n.selectBirthState;
                                  }
                                  return null;
                                },
                                searchText: l10n.searchBirthState,
                                hintText: l10n.searchBirthState,
                                maxPopupHeight: 200,
                                showSearchbar: true,
                                filterFn: (p0, p1) {
                                  return (p0?.toString() ?? '')
                                      .toLowerCase()
                                      .contains(p1.toLowerCase());
                                },
                                itemAsString: (val) => val.toString(),
                                selectedItem: selectedBirthState?.name,
                                items: availableStates
                                    .map((e) => e.name ?? "")
                                    .toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedBirthState = availableStates
                                        .firstWhere((e) => newValue == e.name);
                                    birthStateController.text =
                                        selectedBirthState?.name ?? '';

                                    // birthCityController.clear();
                                  });
                                },
                              ),
                  ),
                  Gap(20.h),

                  FormLabel(label: l10n.birthCity),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: placeOfBirth == null
                        ? TextFormField(
                            controller: birthCityController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.selectBirthCountryFirst,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.location_pin,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : availableCities.isEmpty
                            ? TextFormField(
                                controller: birthCityController,
                                enabled: false,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp),
                                decoration: theme.formDeco.copyWith(
                                  hintText: l10n.noCitiesAvailable,
                                  prefixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Gap(10.w),
                                      Icon(
                                        Icons.location_pin,
                                        color: theme.primaryColor,
                                      ),
                                      Gap(10.w),
                                    ],
                                  ),
                                ),
                              )
                            : CustomDropDownSearch(
                                validator: (p0) {
                                  if (p0 == null) {
                                    return l10n.selectBirthCity;
                                  }
                                  return null;
                                },
                                searchText: l10n.searchBirthCity,
                                hintText: l10n.searchBirthCity,
                                maxPopupHeight: 200,
                                showSearchbar: true,
                                filterFn: (p0, p1) {
                                  return (p0?.toString() ?? '')
                                      .toLowerCase()
                                      .contains(p1.toLowerCase());
                                },
                                itemAsString: (val) => val.toString(),
                                selectedItem: selectedBirthCity?.name,
                                items: availableCities
                                    .map((e) => e.name ?? "")
                                    .toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedBirthCity = availableCities
                                        .firstWhere((e) => newValue == e.name);
                                  });
                                },
                              ),
                  ),
                  Gap(10.h),
                ],
              ),
            ),

            Container(
              height: 1,
              color: Colors.black,
            ),
            // Gap(10.h),

            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gap(10.h),
                  FormLabel(label: l10n.gender),
                  DropdownButtonFormField(
                    decoration:
                        theme.formDeco.copyWith(hintText: l10n.selectGender),
                    value: gender,
                    items: [
                      DropdownMenuItem(
                        value: 'Male',
                        child: Text(l10n.male,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp)),
                      ),
                      DropdownMenuItem(
                        value: 'Female',
                        child: Text(l10n.female,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp)),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() {
                        gender = v;
                      });
                    },
                    validator: (v) {
                      if (v == null) {
                        return l10n.selectGenderValidation;
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///ADDRESS FIELD
                  FormLabel(label: l10n.address),
                  TextFormField(
                    controller: addressController,
                    keyboardType: TextInputType.streetAddress,
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.location_pin,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.enterAddress;
                      }
                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///RESIDENCE COUNTRY FIELD
                  FormLabel(label: l10n.residenceCountry),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: fromcountries.isEmpty
                        ? TextFormField(
                            controller: residenceCountryController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.loadingCountries,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.flag,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              if (selectedResidenceCountry != null)
                                Padding(
                                  padding: EdgeInsets.only(left: 12.w),
                                  child: Flag.fromString(
                                    selectedResidenceCountry!.id.toString(),
                                    width: 25.r,
                                    height: 25.r,
                                  ),
                                ),
                              Expanded(
                                child: CustomDropDownSearch(
                                  validator: (p0) {
                                    if (p0 == null) {
                                      return l10n.selectResidenceCountry;
                                    }
                                    return null;
                                  },
                                  searchText: l10n.searchResidenceCountry,
                                  hintText: l10n.searchResidenceCountry,
                                  maxPopupHeight: 250,
                                  showSearchbar: true,
                                  filterFn: (p0, p1) {
                                    return (p0?.toString() ?? '')
                                        .toLowerCase()
                                        .contains(p1.toLowerCase());
                                  },
                                  itemAsString: (val) => val.toString(),
                                  selectedItem: selectedResidenceCountry?.name,
                                  items: fromcountries
                                      .map((e) => e.name ?? '')
                                      .toList(),
                                  onChanged: (newValue) {
                                    setState(() {
                                      selectedResidenceCountry =
                                          fromcountries.firstWhere(
                                              (e) => newValue == e.name);
                                      residenceCountryController.text =
                                          selectedResidenceCountry?.name ?? '';
                                      availableResidenceStates =
                                          selectedResidenceCountry?.states ??
                                              [];
                                      selectedResidenceState = null;
                                      residenceStateController.clear();

                                      availableResidenceCities =
                                          selectedResidenceCountry?.city ?? [];
                                      selectedResidenceCity = null;
                                      residenceCityController.clear();
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                  Gap(20.h),

                  ///RESIDENCE STATE FIELD
                  FormLabel(label: l10n.residenceState),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: selectedResidenceCountry == null
                        ? TextFormField(
                            controller: residenceStateController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.selectResidenceCountryFirst,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.location_city,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : availableResidenceStates.isEmpty
                            ? TextFormField(
                                controller: residenceStateController,
                                enabled: false,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp),
                                decoration: theme.formDeco.copyWith(
                                  hintText: l10n.noStatesAvailable,
                                  prefixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Gap(10.w),
                                      Icon(
                                        Icons.location_city,
                                        color: theme.primaryColor,
                                      ),
                                      Gap(10.w),
                                    ],
                                  ),
                                ),
                              )
                            : CustomDropDownSearch(
                                validator: (p0) {
                                  if (p0 == null) {
                                    return l10n.selectResidenceState;
                                  }
                                  return null;
                                },
                                searchText: l10n.searchResidenceState,
                                hintText: l10n.searchResidenceState,
                                maxPopupHeight: 200,
                                showSearchbar: true,
                                filterFn: (p0, p1) {
                                  return (p0?.toString() ?? '')
                                      .toLowerCase()
                                      .contains(p1.toLowerCase());
                                },
                                itemAsString: (val) => val.toString(),
                                selectedItem: selectedResidenceState?.name,
                                items: availableResidenceStates
                                    .map((e) => e.name ?? '')
                                    .toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedResidenceState =
                                        availableResidenceStates.firstWhere(
                                            (e) => newValue == e.name);
                                    residenceStateController.text =
                                        selectedResidenceState?.name ?? '';
                                  });
                                },
                              ),
                  ),
                  Gap(20.h),

                  ///RESIDENCE CITY FIELD
                  FormLabel(label: l10n.residenceCity),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: selectedResidenceCountry == null
                        ? TextFormField(
                            controller: residenceCityController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.selectResidenceCountryFirst,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.location_pin,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : availableResidenceCities.isEmpty
                            ? TextFormField(
                                controller: residenceCityController,
                                enabled: false,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp),
                                decoration: theme.formDeco.copyWith(
                                  hintText: l10n.noCitiesAvailable,
                                  prefixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Gap(10.w),
                                      Icon(
                                        Icons.location_pin,
                                        color: theme.primaryColor,
                                      ),
                                      Gap(10.w),
                                    ],
                                  ),
                                ),
                              )
                            : CustomDropDownSearch(
                                validator: (p0) {
                                  if (p0 == null) {
                                    return l10n.selectResidenceCity;
                                  }
                                  return null;
                                },
                                searchText: l10n.searchResidenceCity,
                                hintText: l10n.searchResidenceCity,
                                maxPopupHeight: 200,
                                showSearchbar: true,
                                filterFn: (p0, p1) {
                                  return (p0?.toString() ?? '')
                                      .toLowerCase()
                                      .contains(p1.toLowerCase());
                                },
                                itemAsString: (val) => val.toString(),
                                selectedItem: selectedResidenceCity?.name,
                                items: availableResidenceCities
                                    .map((e) => e.name ?? '')
                                    .toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    selectedResidenceCity =
                                        availableResidenceCities.firstWhere(
                                            (e) => newValue == e.name);
                                    residenceCityController.text =
                                        selectedResidenceCity?.name ?? '';
                                  });
                                },
                              ),
                  ),
                  Gap(20.h),

                  ///POSTAL CODE FIELD
                  FormLabel(label: l10n.postalCode),
                  TextFormField(
                    controller: postalCodeController,
                    keyboardType: TextInputType.numberWithOptions(signed: true),
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.local_post_office,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                      hintText: l10n.postalCode,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.enterPostalCode;
                      }
                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///STREET NO FIELD
                  FormLabel(label: l10n.streetNo),
                  TextFormField(
                    controller: streetNoController,
                    keyboardType: TextInputType.numberWithOptions(signed: true),
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.home,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                      hintText: l10n.streetNo,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.enterStreetNo;
                      }
                      return null;
                    },
                  ),
                  Gap(10.h),
                ],
              ),
            ),
            Container(
              height: 1,
              color: Colors.black,
            ),
            // Gap(10.h),

            ///PLACE OF BIRTH FIELD (TextFormField)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ///NATIONALITY FIELD (TextFormField)
                  FormLabel(label: l10n.nationality),

                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: fromcountries.isEmpty
                        ? TextFormField(
                            controller: nationalityController,
                            enabled: false,
                            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            decoration: theme.formDeco.copyWith(
                              hintText: l10n.loadingCountries,
                              prefixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Gap(10.w),
                                  Icon(
                                    Icons.flag,
                                    color: theme.primaryColor,
                                  ),
                                  Gap(10.w),
                                ],
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              if (selectedCountry != null)
                                Padding(
                                  padding: EdgeInsets.only(left: 12.w),
                                  child: Flag.fromString(
                                    selectedCountry!.id.toString(),
                                    width: 25.r,
                                    height: 25.r,
                                  ),
                                ),
                              Expanded(
                                child: CustomDropDownSearch(
                                  validator: (p0) {
                                    if (p0 == null) {
                                      return l10n.selectNationality;
                                    }
                                    return null;
                                  },
                                  searchText: l10n.searchNationality,
                                  hintText: l10n.searchNationality,
                                  maxPopupHeight: 200,
                                  showSearchbar: true,
                                  // Removed invalid 'hintColor' parameter
                                  filterFn: (p0, p1) {
                                    return (p0?.toString() ?? '')
                                        .toLowerCase()
                                        .contains(p1.toLowerCase());
                                  },
                                  itemAsString: (val) => val.toString(),
                                  selectedItem: selectedCountry?.name,
                                  items: fromcountries
                                      .map((e) => e.name ?? "")
                                      .toList(),
                                  onChanged: (newValue) {
                                    if (newValue != null) {
                                      //      store.dispatch(getCasteFromReligion(newValue.id!.toString()));
                                    }
                                    setState(() {
                                      selectedCountry =
                                          fromcountries.firstWhere(
                                              (e) => newValue == e.name);
                                      ;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                  Gap(10.h),
                  FormLabel(label: l10n.placeOfBirth),
                  TextFormField(
                    controller: placeOfBirthController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.location_city,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                      hintText: l10n.placeOfBirth,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return l10n.enterPlaceOfBirth;
                      }
                      return null;
                    },
                  ),
                  Gap(10.h),
                ],
              ),
            ),
            Container(
              height: 1,
              color: Colors.black,
            ),

            ///OCCUPATION FIELD
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormLabel(label: l10n.occupation),
                  DropdownButtonFormField(
                    decoration: theme.formDeco
                        .copyWith(hintText: l10n.selectOccupation),
                    value: occuption != null &&
                            occupationList
                                .any((item) => item['value'] == occuption)
                        ? occuption
                        : null,
                    items: occupationList
                        .map((item) => DropdownMenuItem(
                            value: item['value'],
                            child: Text(item['label']!,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp))))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        occuption = v ?? "";
                      });
                    },
                    validator: (v) {
                      if (v == null) {
                        return l10n.selectOccupationValidation;
                      }

                      return null;
                    },
                  ),
                  // DropdownButtonFormField(
                  //   value: occupationController.text.isNotEmpty
                  //       ? occupationController.text
                  //       : null,
                  //   decoration: theme.formDeco.copyWith(
                  //     prefixIcon: Row(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         Gap(10.w),
                  //         Icon(
                  //           Icons.work,
                  //           color: theme.primaryColor,
                  //         ),
                  //         Gap(10.w),
                  //       ],
                  //     ),
                  //     hintText: 'Occupation',
                  //   ),
                  //   items: [
                  //     'Crop Farmer',
                  //     'Construction Managers',
                  //     'Engineering Managers',
                  //     'Manufacturers',
                  //     'ICT Managers',
                  //     'Electrical Engineers',
                  //     'Electronics Engineers',
                  //   ]
                  //       .map((occupation) => DropdownMenuItem<String>(
                  //             value: occupation,
                  //             child: Text(occupation,
                  //                 style: theme.mediumTxt
                  //                     .copyWith(fontSize: 16.sp)),
                  //           ))
                  //       .toList(),
                  //   onChanged: (val) {
                  //     setState(() {
                  //       occupationController.text = val ?? '';
                  //     });
                  //   },
                  //   validator: (val) {
                  //     if (val == null || val.trim().isEmpty) {
                  //       return 'Enter occupation';
                  //     }
                  //     return null;
                  //   },
                  // ),
                  Gap(20.h),

                  ///SOURCE OF FUND FIELD
                  FormLabel(label: l10n.sourceOfFund),

                  DropdownButtonFormField(
                    decoration: theme.formDeco
                        .copyWith(hintText: l10n.selectSourceOfFund),
                    value: sourceOfFund != null &&
                            sourceOfFundList
                                .any((item) => item['value'] == sourceOfFund)
                        ? sourceOfFund
                        : null,
                    items: sourceOfFundList
                        .map((item) => DropdownMenuItem(
                            value: item['value'],
                            child: Text(item['label']!,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp))))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        sourceOfFund = v ?? "";
                      });
                    },
                    validator: (v) {
                      if (v == null) {
                        return l10n.selectSourceOfFundValidation;
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),

            Gap(65.h),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
              child: TextButton(
                onPressed: () {
                  _save(context);
                },
                style: theme.priBtnStyle,
                child: SizedBox(
                  width: double.infinity,
                  height: theme.kBtnHeight,
                  child: Center(
                    child: Text(
                      l10n.submit,
                      style: theme.semiBoldTxt.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Gap(50.h),
          ],
        ),
      ),
    );
  }

  _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    if (placeOfBirth == null) {
      showAlert(msg: l10n.pleaseSelectBirthCountry);
      return;
    }

    if (selectedBirthState == null && availableStates.isNotEmpty) {
      showAlert(msg: l10n.pleaseSelectBirthState);
      return;
    }

    if (selectedBirthCity == null && availableCities.isNotEmpty) {
      showAlert(msg: l10n.pleaseSelectBirthCity);
      return;
    }

    SimpleFontelicoProgressDialog pr = showPr(context);

    var req = {
      "external_id": user.email,
      "email": emailController.text,
      "phone": phoneController.text,
      "info": {
        "full_name":
            "${firstnameController.text.trim()} ${lastnameController.text.trim()}",
        "first_name": firstnameController.text.trim(),
        "last_name": lastnameController.text.trim(),
        "dob": dobController.text.trim(),
        "gender": gender![0].toUpperCase(),
        "citizenship": selectedCountry!.name.toString(),
        "birth_country": placeOfBirth!.name.toString(),
        "birth_state": selectedBirthState?.name.toString() ?? "",
        "birth_city": selectedBirthCity?.name.toString() ?? "",
        "country": user.country.toUpperCase(),
        "address": addressController.text.trim(),
        "nationality": selectedCountry!.name.toString(),
        "place_of_birth": placeOfBirthController.text.trim(),
        "occupation": occuption,
        "source_of_fund": sourceOfFund,
        "addresses": {
          "residence": {
            "country": selectedResidenceCountry?.name?.toString() ?? '',
            "city": selectedResidenceCity?.name?.toString() ?? '',
            "postal_code": postalCodeController.text.trim(),
            "street": streetNoController.text.trim()
          }
        },
        "custom_fields": {}
      },
      "aml_screening_enabled": false,
      "applicant_type": "Person",
      "search_options": {
        "risk_scores": ["Low"],
        "tags": ["Finance"],
        "sources": ["EU_FINANCIAL"],
        "fuzziness": true,
        "phonetics": true,
        "mode": 0
      }
    };

    var applicationId = kycStatus.applicantId;

    applicationId ??= kycService.kycStatus.applicantId;

    NetworkResult result = await kycService.updateKycInfo(req, applicationId);

    if (result is SuccessState) {
      var syncResult = await _toSioApi();

      if (syncResult is SuccessState) {
        NetworkResult verificationResult =
            await kycService.kycCreateVerification({
          "applicant_id": kycService.kycStatus.applicantId,
          "profile_id": "1ef1e5f3-f9c6-6891-be91-3d6f750be31b",
          "applicant_country": userService.userDetails.country.toUpperCase(),
          "expiration_minutes": 240,
          /*"sandbox_result": {
                      "status": "verified",
                      "errors": {
                        "document_mrz": [
                          1001
                        ],
                        "face_comparison": [
                          1001
                        ],
                        "poa": [
                          1001
                        ],
                        "liveness": [
                          1001
                        ]
                      }
                    }*/
        });

        if (verificationResult is SuccessState) {
          var r = await _updateApplicantId();
          pr.hide();

          await showAlert(
              msg: l10n.infoSubmitted,
              txt: l10n.continueToNextStep,
              type: ArtSweetAlertType.success);

          kycStatus.info = true;

          widget.callback();
        } else {
          pr.hide();
          showAlert(msg: (verificationResult as ErrorState).msg);
        }
      } else {
        pr.hide();
        showAlert(msg: (syncResult as ErrorState).msg);
      }
    } else {
      pr.hide();
      showAlert(msg: (result as ErrorState).msg);
    }
  }

  Future<NetworkResult> _toSioApi() async {
    var req = {
      'firstname': firstnameController.text.trim(),
      'lastname': lastnameController.text.trim(),
      'othername': otherNameController.text.trim(),
      'email': emailController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      // 'citizenship': selectedCountry!.id.toString(),
      'birth_country': placeOfBirth!.id.toString(),
      'birth_state': selectedBirthState?.id.toString() ?? "",
      'birth_city': selectedBirthCity?.id.toString() ?? "",
      'gender': gender![0].toUpperCase(),
      'dob': dobController.text.trim(),
      "nationality": selectedCountry!.id.toString(),
      "place_of_birth": placeOfBirthController.text.trim(),
      "occupation": occuption,
      "source_of_fund": sourceOfFund,
      "residence_country": selectedResidenceCountry?.id?.toString() ?? '',
      "residence_state": selectedResidenceState?.id?.toString() ?? '',
      "residence_city": selectedResidenceCity?.id?.toString() ?? '',
      "postal_code": postalCodeController.text.trim(),
      "street_no": streetNoController.text.trim(),
    };

    return await userService.updateKycInfo(req);
  }

  Future<NetworkResult> _updateApplicantId() async {
    return await userService
        .updateKycApplicantId(kycService.kycStatus.applicantId.toString());
  }
}
