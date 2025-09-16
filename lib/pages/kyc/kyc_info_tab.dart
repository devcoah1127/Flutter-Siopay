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
import 'package:siopay/l10n/app_localizations.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/user.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/models/country.dart' as c;

class KycInfoTab extends StatefulWidget {
  const KycInfoTab(
      {super.key,
      required this.callback,
      required this.back,
      required this.kycStatus});
  final KycStatus kycStatus;
  final Function callback;
  final Function back;

  @override
  State<KycInfoTab> createState() => _KycInfoTabState();
}

class _KycInfoTabState extends State<KycInfoTab> {
  late UserDetails user;

  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;
  bool madeChanges = false;

  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final otherNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final nationalityController = TextEditingController();
  final placeOfBirthController = TextEditingController();
  DateTime birthday = DateTime.now();
  final occupationController = TextEditingController();
  final fiscalController = TextEditingController();

  bool obscured = true;
  bool changePassword = false;

  List<c.Country> _countries = [];
  c.Country? selectedCountry;
  c.Country? placeOfBirth;
  String? gender;

  bool canEdit = false;

  @override
  void initState() {
    super.initState();

    _countries = countries
        .map((e) => c.Country(
              id: int.parse(e.dialCode),
              name: e.name,
              code: e.code,
            ))
        .toList();

    user = userService.userDetails;
    firstnameController.text = user.firstname;
    lastnameController.text = user.lastname;
    phoneController.text = user.phone;
    emailController.text = user.email;

    if (widget.kycStatus.info) {
      canEdit = false;
      setForm();
    } else {
      canEdit = true;
    }

    canEdit = !widget.kycStatus.info;
  }

  setForm() {
    var savedData = jsonDecode(widget.kycStatus.data['info']);

    firstnameController.text = savedData['firstname'] ?? user.firstname;
    lastnameController.text = savedData['lastname'] ?? user.lastname;
    otherNameController.text = savedData['othername'] ?? '';
    addressController.text = savedData['address'];

    nationalityController.text = savedData['nationality'];
    selectedCountry = _countries.firstWhere((e) =>
        e.name.toLowerCase() ==
        savedData['nationality'].toString().toLowerCase());
    placeOfBirthController.text = savedData['place_of_birth'];
    placeOfBirth = _countries.firstWhere((e) =>
        e.name.toLowerCase() ==
        savedData['place_of_birth'].toString().toLowerCase());
    occupationController.text = savedData['occupation'];
    fiscalController.text = savedData['fiscal_code'];
    gender = savedData['gender'];

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.sizeOf(context);

    return Scaffold(
      resizeToAvoidBottomInset: true, // This is true by default, but make sure!
      body: SafeArea(
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  if (canEdit)
                    Text(
                      '*Please enter names as it appears on given ID document',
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
                            const FormLabel(label: 'First Name'),
                            TextFormField(
                              controller: firstnameController,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              enableSuggestions: true,
                              enabled: canEdit,
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                              decoration: theme.formDeco.copyWith(
                                  prefixIcon: Icon(
                                    Icons.person,
                                    color: theme.primaryColor,
                                  ),
                                  hintText: 'First name'),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Enter name';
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
                            const FormLabel(label: 'Last Name'),
                            TextFormField(
                              controller: lastnameController,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              enableSuggestions: true,
                              enabled: canEdit,
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                              decoration: theme.formDeco.copyWith(
                                  prefixIcon: Icon(
                                    Icons.person,
                                    color: theme.primaryColor,
                                  ),
                                  hintText: 'Last name'),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Enter last name';
                                }

                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(20.h),

                  const FormLabel(label: 'Other Names (optional)'),
                  SizedBox(
                    width: _size.width * .6,
                    child: TextFormField(
                      controller: otherNameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      enableSuggestions: true,
                      enabled: canEdit,
                      style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                      decoration: theme.formDeco.copyWith(
                        prefixIcon: Icon(
                          Icons.person,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  Gap(20.h),

                  ///EMAIL FIELD
                  const FormLabel(label: 'Email'),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: false,
                    enableSuggestions: true,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                        hintText: 'Email',
                        prefixIcon: Icon(
                          Icons.email,
                          color: theme.primaryColor,
                        )),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Enter email';
                      }

                      if (!Utils.isEmail(val)) {
                        return 'Invalid Email';
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///PHONE FIELD
                  const FormLabel(label: 'Phone No.'),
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
                        return 'Enter phone';
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///ADDRESS FIELD
                  const FormLabel(label: 'Address'),
                  TextFormField(
                    controller: addressController,
                    keyboardType: TextInputType.streetAddress,
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    enabled: canEdit,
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
                        return 'Enter address';
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  ///NATIONALITY FIELD
                  const FormLabel(label: 'Nationality'),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: Row(
                      children: [
                        if (selectedCountry != null)
                          Padding(
                            padding: EdgeInsets.only(left: 12.w),
                            child: Flag.fromString(
                              selectedCountry!.code,
                              width: 25.r,
                              height: 25.r,
                            ),
                          ),
                        Expanded(
                          child: canEdit
                              ? CustomDropdown.search(
                                  hintText: 'Nationality',
                                  hintStyle: theme.regularTxt
                                      .copyWith(color: Colors.grey.shade700),
                                  items: _countries.map((e) => e.name).toList(),
                                  listItemBuilder: (_, str) {
                                    return Row(
                                      key: Key(str),
                                      children: [
                                        Flag.fromString(
                                          _countries
                                              .firstWhere((e) => e.name == str)
                                              .code,
                                          width: 25.r,
                                          height: 25.r,
                                        ),
                                        Gap(10.w),
                                        Text(str, style: theme.mediumTxt)
                                      ],
                                    );
                                  },
                                  controller: nationalityController,
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                  errorBorderSide:
                                      const BorderSide(color: Colors.red),
                                  fillColor: Colors.transparent,
                                  onChanged: (val) {
                                    setState(() {
                                      selectedCountry = _countries
                                          .firstWhere((e) => val == e.name);
                                    });
                                  },
                                  selectedStyle: theme.mediumTxt,
                                )
                              : Padding(
                                  padding: EdgeInsets.all(12.w),
                                  child: Text(
                                    selectedCountry!.name,
                                    style: theme.mediumTxt
                                        .copyWith(fontSize: 16.sp),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  Gap(20.h),

                  const FormLabel(label: 'Place of Birth'),
                  Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: Row(
                      children: [
                        if (placeOfBirth != null)
                          Padding(
                            padding: EdgeInsets.only(left: 12.w),
                            child: Flag.fromString(
                              placeOfBirth!.code,
                              width: 25.r,
                              height: 25.r,
                            ),
                          ),
                        Expanded(
                          child: canEdit
                              ? CustomDropdown.search(
                                  hintText: 'Place of Birth',
                                  hintStyle: theme.regularTxt
                                      .copyWith(color: Colors.grey.shade700),
                                  items: _countries.map((e) => e.name).toList(),
                                  listItemBuilder: (_, str) {
                                    return Row(
                                      key: Key(str),
                                      children: [
                                        Flag.fromString(
                                          _countries
                                              .firstWhere((e) => e.name == str)
                                              .code,
                                          width: 25.r,
                                          height: 25.r,
                                        ),
                                        Gap(10.w),
                                        Text(str, style: theme.mediumTxt)
                                      ],
                                    );
                                  },
                                  controller: placeOfBirthController,
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none,
                                  errorBorderSide:
                                      const BorderSide(color: Colors.red),
                                  fillColor: Colors.transparent,
                                  onChanged: (val) {
                                    setState(() {
                                      placeOfBirth = _countries
                                          .firstWhere((e) => val == e.name);
                                    });
                                  },
                                  selectedStyle: theme.mediumTxt,
                                )
                              : Padding(
                                  padding: EdgeInsets.all(12.h),
                                  child: Text(
                                    placeOfBirth!.name,
                                    style: theme.mediumTxt
                                        .copyWith(fontSize: 16.sp),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  Gap(20.h),

                  const FormLabel(label: 'Occupation'),
                  TextFormField(
                    controller: occupationController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    enabled: canEdit,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.work,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                    ),
                    validator: (val) {
                      return null;
                    },
                  ),
                  Gap(20.h),

                  const FormLabel(label: 'Fiscal Code'),
                  TextFormField(
                    controller: fiscalController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    enableSuggestions: true,
                    enabled: canEdit,
                    style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                    decoration: theme.formDeco.copyWith(
                      prefixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Gap(10.w),
                          Icon(
                            Icons.perm_identity,
                            color: theme.primaryColor,
                          ),
                          Gap(10.w),
                        ],
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Enter Fiscal code';
                      }

                      if (val.trim().length != 16) {
                        return 'Invalid Fiscal Code';
                      }

                      return null;
                    },
                  ),
                  Gap(20.h),

                  const FormLabel(label: 'Gender'),
                  canEdit
                      ? DropdownButtonFormField(
                          decoration: theme.formDeco
                              .copyWith(hintText: 'Select Gender'),
                          value: gender,
                          items: ['Male', 'Female']
                              .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e,
                                      style: theme.mediumTxt
                                          .copyWith(fontSize: 16.sp))))
                              .toList(),
                          onTap: canEdit ? null : () {},
                          onChanged: (v) {
                            setState(() {
                              gender = v;
                            });
                          },
                        )
                      : Container(
                          width: _size.width,
                          decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(.3),
                              borderRadius: BorderRadius.circular(12.r)),
                          child: Padding(
                            padding: EdgeInsets.all(12.h),
                            child: Text(
                              gender!,
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            ),
                          ),
                        ),
                  Gap(20.h),

                  Gap(40.h),
                  TextButton(
                    onPressed: () {
                      if (canEdit) {
                        _save(context);
                      } else {
                        widget.callback();
                      }
                    },
                    style: theme.priBtnStyle,
                    child: SizedBox(
                      width: double.infinity,
                      height: theme.kBtnHeight,
                      child: Center(
                        child: Text(
                          canEdit ? l10n.submit : l10n.next,
                          style:
                              theme.semiBoldTxt.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  Gap(30.h),
                ],
              ),
            ),
          ),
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

    SimpleFontelicoProgressDialog pr = showPr(context);

    var req = {
      'firstname': firstnameController.text.trim(),
      'lastname': lastnameController.text.trim(),
      'othername': otherNameController.text.trim(),
      'email': emailController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'nationality': selectedCountry!.name,
      'place_of_birth': placeOfBirth!.name,
      'occupation': occupationController.text.trim(),
      'fiscal_code': fiscalController.text.trim(),
      'gender': gender
    };

    NetworkResult result = await userService.updateKycInfo(req);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(
          msg: l10n.infoSubmitted,
          txt: l10n.continueToNextStep,
          type: ArtSweetAlertType.success);

      widget.kycStatus.info = true;
      canEdit = false;

      widget.callback();
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
  }
}
