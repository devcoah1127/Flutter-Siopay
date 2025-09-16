// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flag/flag_widget.dart';
import 'package:siopay/pages/beneficiaries/add_beneficiary_step2.dart';
import 'package:siopay/utils/custom_dropdown_field.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/purpose_relation_model.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/transfer_response_model.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/res/app_theme.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/l10n/app_localizations.dart';

class AddBeneficiaryPage extends StatefulWidget {
  String? screen;
  AddBeneficiaryPage({super.key, this.screen});

  @override
  State<AddBeneficiaryPage> createState() => _AddBeneficiaryPageState();
}

class _AddBeneficiaryPageState extends State<AddBeneficiaryPage> {
  late Size _size;

  NetworkResult countriesResult = NetworkResult.loading('');

  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final phoneController = TextEditingController();
  String? transactionPurpose;

  final accountNumberController = TextEditingController();
  final ibanController = TextEditingController();
  final bankNameController = TextEditingController();
  final accountHolderNameController = TextEditingController();
  final emailController = TextEditingController();
  Countries? selectedCountryId;
  String? selectedBankAccountType;
  final countryController = TextEditingController();
  final bankPaymentMethodController = TextEditingController();
  bool isLoading = true;
  CountryServiceModel? _destinationCountry;

  CurrencyModel? _destinationCurrency;
  List<CurrencyModel> currencies = [];
  BankData? selectBankField;

  var countryDialCode = '+39';
  String country = 'IT';
  PurposeReasonModel? purposeReasonModel;
  BankListResponse? bankList;
  String? gender;

  String? relationship;
  // Dynamic field controllers
  final Map<String, TextEditingController> _dynamicControllers = {};
  Map<String, String> _dropdownValues = {};
  Map<String, String> _showdropdownValues = {};

  String? phone;
  FeeDataModel? feeDataModel;

  List<c.Countries> fromcountries = [];

// use ID if needed
  final List<String> accountTypes = ['Savings', 'Current'];
  TextEditingController _getController(String fieldName) {
    if (!_dynamicControllers.containsKey(fieldName)) {
      _dynamicControllers[fieldName] = TextEditingController();
      // Create text controllers for associated _text fields
      if (fieldName.toLowerCase().endsWith('_code')) {
        final textFieldName = '${fieldName}_text';
        if (!_dynamicControllers.containsKey(textFieldName)) {
          _dynamicControllers[textFieldName] = TextEditingController();
        }
      }
    }
    return _dynamicControllers[fieldName]!;
  }

  @override
  void initState() {
    super.initState();

    fetchTypes();

    getRelationAndPurpose();
  }

  getBankType() async {
    try {
      var result = await transferService.getBankType({
        'destination_country_id': _destinationCountry?.id,
        'destination_currency': _destinationCurrency?.id ?? ''
      });
      if (result is SuccessState) {
        bankList = result.value;
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {}
  }

  getRelationAndPurpose() async {
    try {
      var result = await transferService.getRelationAndPurpose();
      if (result is SuccessState) {
        purposeReasonModel = result.value;
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {}
  }

  // Future<void> _getCountries() async {
  //   // if (!mounted) return;
  //   // setState(() {
  //   //   countriesResult = NetworkResult.loading('');
  //   // });

  //   try {
  //     final result = await transferService.getCountries();

  //     if (!mounted) return;

  //     if (result is SuccessState) {
  //       fromcountries = result.value.data.countries;
  //       setState(() {
  //         countriesResult = result;
  //       });
  //     } else if (result is ErrorState) {
  //       setState(() {
  //         countriesResult = result;
  //       });
  //       // Optionally show a snackbar or dialog
  //       // ScaffoldMessenger.of(context).showSnackBar(
  //       //   SnackBar(content: Text(result.msg)),
  //       // );
  //     }
  //   } catch (e, stack) {
  //     if (!mounted) return;
  //     setState(() {
  //       countriesResult = NetworkResult.error('Failed to load countries');
  //     });
  //     // Optionally log the error
  //     // print('Error fetching countries: $e\n$stack');
  //   }
  // }

  Future<void> fetchTypes() async {
    isLoading = true;
    feeDataModel = null;
    if (mounted) setState(() {});

    final result = await transferService.getFeeTypes();

    if (result is SuccessState) {
      feeDataModel = result.value;
    }

    if (mounted) setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;

    // if (countriesResult is LoadingState) {
    //   return SizedBox(
    //     width: _size.width,
    //     height: 200.h,
    //     child: const Center(
    //       child: CircularProgressIndicator(),
    //     ),
    //   );
    // }

    // if (countriesResult is ErrorState) {
    //   return SizedBox(
    //     width: _size.width,
    //     child: Center(
    //       child: LoadingError(
    //         callback: _getCountries,
    //         msg: (countriesResult as ErrorState).msg,
    //       ),
    //     ),
    //   );
    // }

    List<Country> countries1 = feeDataModel == null
        ? []
        : feeDataModel!.countries
            .where((name) => name != null) // Remove nulls
            .map((name) => Country(
                  name: (name.name ?? ""),
                  flag: name.emoji ?? "",
                  code: (name.iso2 ?? "").replaceAll("+", ""),
                  dialCode: (name.phoneCode ?? "").replaceAll("+", ""),
                  nameTranslations: {},
                  minLength: 0,
                  maxLength: 12,
                )) // Convert to Country
            .toList();

    return Scaffold(
        appBar: PreferredSize(
          preferredSize: Size(_size.width, 60.h),
          child: MAppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
              ),
            ),
            title: l10n.addNewBeneficiary,
          ),
        ),
        body: Container(
            child: SingleChildScrollView(
                child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                l10n.personalInformation,
                style: theme.regularTxt
                    .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),

              // Align(
              //   alignment: Alignment.center,
              //   child: Text(
              //     'Add New Beneficiary',
              //     style: theme.semiBoldTxt,
              //   ),
              // ),
              Gap(15.h),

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
                          decoration: theme.formDeco
                              .copyWith(hintText: l10n.enterFirstName),
                          autovalidateMode: validationMode,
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
                          decoration: theme.formDeco
                              .copyWith(hintText: l10n.enterLastName),
                          autovalidateMode: validationMode,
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
              Gap(20.h),

              ///PHONE
              FormLabel(label: l10n.phone),
              IntlPhoneField(
                controller: phoneController,
                textInputAction: TextInputAction.next,
                style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                countries: countries1.isEmpty ? countries : countries1,
                decoration: theme.formDeco.copyWith(
                    hintText: '',
                    suffixIcon: IconButton(
                      onPressed: () async {
                        final FlutterNativeContactPicker contactPicker =
                            FlutterNativeContactPicker();

                        Contact? contact = await contactPicker.selectContact();

                        if (contact != null) {
                          phoneController.text = contact.phoneNumbers![0]
                              .replaceAll(countryDialCode, '')
                              .replaceAll(' ', '');
                          setState(() {
                            final names = (contact.fullName ?? '').split(' ');
                            firstnameController.text =
                                names.isNotEmpty ? names.first : '';
                            lastnameController.text = names.length > 1
                                ? names.sublist(1).join(' ')
                                : '';
                          });
                        }
                      },
                      icon: Icon(
                        Icons.contacts_outlined,
                        color: theme.primaryColor,
                      ),
                    )),
                autovalidateMode: validationMode,
                validator: (v) {
                  if (v == null || !v.isValidNumber()) {
                    return 'Enter Phone number';
                  }

                  return null;
                },
                initialCountryCode: 'IT',
                onChanged: (v) {
                  countryDialCode = v.countryCode;
                  country = v.countryISOCode;
                },
                onCountryChanged: (c) {
                  countryDialCode = '+${c.dialCode}';
                  country = c.code;
                },
              ),

              ///RELATIONSHIPS
              FormLabel(label: l10n.relationship),

              Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.grey.withOpacity(.3)),
                  child: CustomDropDownSearch(
                    validator: (p0) {
                      if (p0 == null) {
                        return l10n.selectRelationshipWithBeneficiary;
                      }
                      return null;
                    },
                    searchText: l10n.selectRelationship,
                    hintText: l10n.selectRelationship,
                    maxPopupHeight: 200,
                    showSearchbar: true,
                    filterFn: (p0, p1) {
                      return (p0?.toString() ?? '')
                          .toLowerCase()
                          .contains(p1.toLowerCase());
                    },
                    itemAsString: (val) => val.toString(),
                    selectedItem: relationship,
                    items: transferService.relationships,
                    onChanged: (newValue) {
                      setState(() {
                        relationship = newValue ?? '';
                      });
                    },
                  )),

              Gap(20.h),
              FormLabel(label: l10n.purposeOfTransaction),

              Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.grey.withOpacity(.3)),
                  child: CustomDropDownSearch<String>(
                    validator: (p0) {
                      if (p0 == null) {
                        return l10n.selectPurposeOfTransaction;
                      }
                      return null;
                    },
                    searchText: l10n.selectPurposeOfTransaction,
                    hintText: l10n.selectPurposeOfTransaction,
                    maxPopupHeight: 200,
                    showSearchbar: true,
                    filterFn: (p0, p1) {
                      return (p0?.toString() ?? '')
                          .toLowerCase()
                          .contains(p1.toLowerCase());
                    },
                    itemAsString: (val) => val.toString(),
                    selectedItem: transactionPurpose ?? null,
                    items: purposeReasonModel?.reasons.values.toList() ?? [],
                    onChanged: (newValue) {
                      setState(() {
                        transactionPurpose = newValue ?? '';
                      });
                    },
                  )),
              // CustomDropDownSearch<String>(
              //   items:
              //       purposeReasonModel?.reasons.values.toList() ?? [],
              //   selectedItem: transactionPurpose,
              //   hintText: 'Purpose of Transaction',
              //   validator: (v) {
              //     if (v == null || v.isEmpty) {
              //       return 'Select Purpose of Transaction ';
              //     }
              //     return null;
              //   },
              //   onChanged: (v) {
              //     setState(() {
              //       transactionPurpose = v;
              //     });
              //   },
              // ),
              Gap(20.h),

              ///GENDER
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
                autovalidateMode: validationMode,
                validator: (v) {
                  if (v == null) {
                    return l10n.selectGenderValidation;
                  }

                  return null;
                },
              ),
              Gap(20.h),

              FormLabel(label: l10n.country),

              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: Colors.grey.withOpacity(.3)),
                child: feeDataModel == null
                    ? TextFormField(
                        controller: countryController,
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
                          if (_destinationCountry != null)
                            Padding(
                              padding: EdgeInsets.only(left: 12.w),
                              child: Flag.fromString(
                                _destinationCountry!.id.toString(),
                                width: 25.r,
                                height: 25.r,
                              ),
                            ),
                          Expanded(
                            child: CustomDropDownSearch(
                              validator: (p0) {
                                if (p0 == null) {
                                  return l10n.selectCountry;
                                }
                                return null;
                              },
                              searchText: l10n.searchCountry,
                              hintText: l10n.searchCountry,
                              maxPopupHeight: 250,
                              showSearchbar: true,
                              filterFn: (p0, p1) {
                                return (p0?.toString() ?? '')
                                    .toLowerCase()
                                    .contains(p1.toLowerCase());
                              },
                              itemAsString: (val) => val.toString(),
                              selectedItem: _destinationCountry?.name,
                              items: feeDataModel!.countries
                                  .map((e) => e.name ?? "")
                                  .toList(),
                              onChanged: (newValue) {
                                setState(() {
                                  _destinationCountry = feeDataModel!.countries
                                      .firstWhere((e) => e.name == newValue);

                                  _destinationCurrency = null;
                                  currencies = [];
                                  if (_destinationCountry?.currencyList !=
                                          null &&
                                      _destinationCountry!
                                          .currencyList!.isNotEmpty) {
                                    currencies =
                                        _destinationCountry!.currencyList!;
                                  }
                                });
                              },
                            ),
                          ),
                        ],
                      ),
              ),

              Gap(20.h),

              FormLabel(label: l10n.currency),

              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: Colors.grey.withOpacity(.3)),
                child: Row(
                  children: [
                    if (_destinationCurrency != null)
                      Padding(
                        padding: EdgeInsets.only(left: 12.w),
                        child: Flag.fromString(
                          _destinationCurrency!.id.toString(),
                          width: 25.r,
                          height: 25.r,
                        ),
                      ),
                    Expanded(
                      child: CustomDropDownSearch(
                        validator: (p0) {
                          if (p0 == null) {
                            return l10n.selectCurrency;
                          }
                          return null;
                        },
                        searchText: l10n.searchCurrency,
                        hintText: l10n.searchCurrency,
                        maxPopupHeight: 250,
                        showSearchbar: true,
                        filterFn: (p0, p1) {
                          return (p0?.toString() ?? '')
                              .toLowerCase()
                              .contains(p1.toLowerCase());
                        },
                        itemAsString: (val) => val.toString(),
                        selectedItem: _destinationCurrency?.destinationCurrency,
                        items: currencies
                            .map((e) => e.destinationCurrency ?? "")
                            .toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _destinationCurrency = currencies.firstWhere(
                                (e) => e.destinationCurrency == newValue);

                            getBankType();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              Gap(20.h),

              FormLabel(label: l10n.beneficiaryEmail),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enableSuggestions: true,
                style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                decoration:
                    theme.formDeco.copyWith(hintText: l10n.beneficiaryEmail),
                autovalidateMode: validationMode,
                validator: _validateEmail,
              ),

              Gap(20.h),

              // Text(
              //   "Payment Information",
              //   style: theme.regularTxt
              //       .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
              // ),

              // Gap(20.h),
              // const FormLabel(label: 'Payment Method'),
              // if (bankList != null)
              //   Container(
              //       decoration: BoxDecoration(
              //           borderRadius: BorderRadius.circular(12.r),
              //           color: Colors.grey.withOpacity(.3)),
              //       child: CustomDropDownSearch<String>(
              //         validator: (p0) {
              //           if (p0 == null) {
              //             return 'Select Bank Payment Method';
              //           }
              //           return null;
              //         },
              //         searchText: 'Search Payment Method',
              //         hintText: 'Search Payment Method',
              //         maxPopupHeight: 250,
              //         showSearchbar: true,
              //         filterFn: (p0, p1) {
              //           return (p0?.toString() ?? '')
              //               .toLowerCase()
              //               .contains(p1.toLowerCase());
              //         },
              //         itemAsString: (val) => val.toString(),
              //         selectedItem: selectBankField?.type,
              //         items:
              //             bankList?.bankDetail?.map((e) => e.type).toList() ??
              //                 [],
              //         onChanged: (newValue) {
              //           setState(() {
              //             _dropdownValues = {};
              //             selectBankField = bankList?.bankDetail
              //                 ?.firstWhere((e) => e.type == newValue);
              //           });
              //         },
              //       )),
              // // CustomDropDownSearch(
              // //   validator: (v) {
              //     if (v == null || v.isEmpty) {
              //       return 'Select Bank Payment Method';
              //     }
              //     return null;
              //   },
              //   searchText: 'Search Payment Method',
              //   hintText: 'Search Payment Method',
              //   maxPopupHeight: 250,
              //   showSearchbar: true,
              //   filterFn: (p0, p1) {
              //     return (p0?.toString() ?? '')
              //         .toLowerCase()
              //         .contains(p1.toLowerCase());
              //   },
              //   itemAsString: (val) => val.toString(),
              //       selectedItem: selectBankField?.type,
              //       items: bankList?.bankDetail
              //           ?.map((e) => e.type)
              //           .toList() ??
              //       [],
              //       onChanged: (val) {
              //         setState(() {
              //           if (value != null) {
              //             setState(() {
              //               _dropdownValues[field.fieldName] =
              //                   value;
              //               // Store display text in *_text field
              //               if (field.fieldName
              //                   .toLowerCase()
              //                   .endsWith('_code')) {
              //                 final textFieldName =
              //                     '${field.fieldName}_text';
              //                 _getController(textFieldName);
              //                 final selectedOption =
              //                     options.firstWhere(
              //                   (o) => o.key == value,
              //                   orElse: () => MapEntry(value, value),
              //                 );
              //                 _dynamicControllers[textFieldName]!
              //                     .text = selectedOption.value;
              //               }
              //             });
              //           }
              //         },
              //       )),
              // // DropdownButtonFormField<String>(
              // //   value: _dropdownValues[field.fieldName],
              // //   decoration: theme.formDeco.copyWith(
              // //     labelText: field.fieldName,
              // //     filled: true,
              // //     fillColor: Colors.grey.withOpacity(.3),
              // //   ),
              // //   items: options.map((option) {
              // //     return DropdownMenuItem<String>(
              // //       value: option.key,
              // //       child: Text(option.value),
              // //     );
              // //   }).toList(),
              // //   isExpanded: true,
              // //   onChanged: (value) {
              // //     if (value != null) {
              // //       setState(() {
              // //         _dropdownValues[field.fieldName] =
              // //             value;
              // //         // Store display text in *_text field
              // //         if (field.fieldName
              // //             .toLowerCase()
              // //             .endsWith('_code')) {
              // //           final textFieldName =
              // //               '${field.fieldName}_text';
              // //           _getController(textFieldName);
              // //           final selectedOption =
              // //               options.firstWhere(
              // //             (o) => o.key == value,
              // //             orElse: () =>
              // //                 MapEntry(value, value),
              // //           );
              // //           _dynamicControllers[
              // //                   textFieldName]!
              // //               .text = selectedOption.value;
              // //         }
              // //       });
              // //     }
              // //   },
              // //   validator: (value) =>
              // //       value?.isEmpty ?? true
              // //           ? '${field.fieldName} is required'
              // //           : null,
              // // ),
              //           ],
              //         );
              //       } else {
              //         return Column(
              //           children: [
              //             const SizedBox(height: 16),
              //             TextFormField(
              //               controller: _getController(field.fieldName),
              //               decoration: theme.formDeco.copyWith(
              //                 labelText: field.fieldName,
              //                 filled: true,
              //                 fillColor: Colors.grey.withOpacity(.3),
              //               ),
              //               validator: (value) => value?.isEmpty ?? true
              //                   ? '${field.fieldName} is required'
              //                   : null,
              //             ),
              //           ],
              //         );
              //       }
              //     }).toList(),
              //   ],

              //   // const FormLabel(label: 'Bank Account Type'),
              //   // DropdownButtonFormField(
              //   //   decoration: theme.formDeco
              //   //       .copyWith(hintText: 'Select Bank Account Type'),
              //   //   value: selectedBankAccountType,
              //   //   items: accountTypes
              //   //       .map((e) => DropdownMenuItem(
              //   //           value: e,
              //   //           child: Text(e,
              //   //               style: theme.mediumTxt
              //   //                   .copyWith(fontSize: 16.sp))))
              //   //       .toList(),
              //   // onChanged: (v) {
              //     setState(() {
              //       selectedBankAccountType = v;
              //     });
              //   },
              //   autovalidateMode: validationMode,
              //   validator: (v) {
              //     if (v == null) {
              //       return 'Select Bank Account Type';
              //     }

              //     return null;
              //   },
              // ),
              // Gap(20.h),

              // const FormLabel(label: 'Account Number'),
              // TextFormField(
              //   controller: accountNumberController,
              //   keyboardType: TextInputType.phone,
              //   textInputAction: TextInputAction.next,
              //   enableSuggestions: true,
              //   style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              //   decoration: theme.formDeco
              //       .copyWith(hintText: 'Enter Account Number'),
              //   autovalidateMode: validationMode,
              //   validator: _validateAccountNumber,
              // ),
              // Gap(20.h),
              // // _buildTextField(
              // //     accountNumberController, "Account Number"),
              // // _buildTextField(ibanController, "IBAN"),

              // const FormLabel(label: 'IBAN'),
              // TextFormField(
              //   controller: ibanController,
              //   keyboardType: TextInputType.name,
              //   textInputAction: TextInputAction.next,
              //   enableSuggestions: true,
              //   style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              //   decoration:
              //       theme.formDeco.copyWith(hintText: 'Enter IBAN'),
              //   autovalidateMode: validationMode,
              //   validator: _validateIban,
              // ),
              // Gap(20.h),
              // // _buildTextField(bankNameController, "Bank Name"),

              // const FormLabel(label: "Bank Name"),
              // TextFormField(
              //   controller: bankNameController,
              //   keyboardType: TextInputType.name,
              //   textInputAction: TextInputAction.next,
              //   enableSuggestions: true,
              //   style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              //   decoration:
              //       theme.formDeco.copyWith(hintText: "Bank Name"),
              //   autovalidateMode: validationMode,
              //   validator: (v) {
              //     if (v == null) {
              //       return 'Enter Bank Name';
              //     }

              //     return null;
              //   },
              // ),
              // Gap(20.h),
              // // _buildTextField(
              // //     accountHolderNameController, "Account Holder Name"),

              // const FormLabel(label: "Account Holder Name"),
              // TextFormField(
              //   controller: accountHolderNameController,
              //   keyboardType: TextInputType.name,
              //   textInputAction: TextInputAction.next,
              //   enableSuggestions: true,
              //   style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              //   decoration: theme.formDeco
              //       .copyWith(hintText: "Account Holder Name"),
              //   autovalidateMode: validationMode,
              //   validator: (v) {
              //     if (v == null) {
              //       return 'Enter Account Holder Name';
              //       return null;
              //     }
              //   },
              // ),

              Gap(30.h),

              ///BTN
              TextButton(
                onPressed: () {
                  _validateAndSubmit();
                },
                style: theme.priBtnStyle,
                child: SizedBox(
                  height: theme.kBtnHeight,
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      l10n.next,
                      style: theme.semiBoldTxt.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              )
              // ],
            ]),
          ),
        ))));
  }

  Map<String, dynamic> _collectDynamicFieldValues() {
    final Map<String, dynamic> values = {};

    if (selectBankField != null) {
      for (var field in selectBankField!.fields) {
        final fieldName = field.fieldName.toLowerCase();
        if (![
          'firstname',
          'first_name',
          "name",
          "middle_name",
          'lastname',
          'last_name',
          'email',
          'phone',
          'gender',
          'sender_gender',
          // 'phone_number',
          'relationship',
          "date_of_birth",
          'city',
          "transfer_reason",
          'street',
          "citizenship", 'country',
          'relationship_to_sender'
        ].contains(fieldName)) {
          final isDropdown = field.validations
              .any((v) => v.inputType.toLowerCase() == 'select');

          if (isDropdown) {
            values[field.fieldName] = _dropdownValues[field.fieldName];
          } else {
            values[field.fieldName] = _getController(field.fieldName).text;
          }
        }
      }
    }
    return values;
  }

  Future<void> _validateAndSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // final SimpleFontelicoProgressDialog pr = showPr(context);
    // try {
    // Get network ID from stored mapping
    //   final networkId = networkIds[_serviceOption!];
    //   if (networkId == null) {
    //     throw Exception('Network ID not found for selected service option');
    //   }

    final bankFields = _collectDynamicFieldValues();

    Map<String, dynamic> req = {
      "first_name": firstnameController.text.trim(),
      "last_name": lastnameController.text.trim(),
      "phone":
          countryDialCode + phoneController.text.trim().replaceAll(' ', ''),
      "relationship": relationship,
      "gender": gender,
      "country_id": _destinationCountry?.id,
      "beneficiary_email": emailController.text,
      // "bank_id": selectBankField?.id,
      "reason": transactionPurpose,
      "destination_currency": _destinationCurrency?.destinationCurrency,
    };

    req.addAll(bankFields);

    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AddBeneficiaryStep2(
              data: req,
              destinationCountry: _destinationCountry,
              destinationCurrency: _destinationCurrency,
            )));

    // NetworkResult result = await beneficiaryService.addBeneficiary(req);
    // pr.hide();

    // if (result is SuccessState) {
    //   await showAlert(
    //       msg: 'Beneficiary Added', type: ArtSweetAlertType.success);

    //   Navigator.of(context).pop(true);
    // } else {
    //   showAlert(msg: (result as ErrorState).msg);
    // }
    //   final bankCountryText = _dynamicControllers['bank_country_text']?.text;
    //   final wallet = userService.userDetails.userWallet!.walletServices!.first;

    //   var selectedBeneficiary = beneficiaries
    //       .firstWhere((b) => b.id.toString() == selectedBeneficiaryId);

    //   String onlyDigits =
    //       exchangeRateResponse?.data.replaceAll(RegExp(r'[^\d]'), '') ?? '0';
    //   final validateResult = await transferService.validateTransfer(
    //     walletId: wallet.walletId.toString(),
    //     serviceId: widget.service?.id.toString() ?? '',
    //     destinationPhoneCode: selectedBeneficiary.country?.phoneCode ?? '',
    //     feeType: _feeType ?? 'including_fee',
    //     amountUsd: _amountController.text,
    //     destinationCountryId: _destinationCountry?.id.toString() ?? '',
    //     destinationCurrency: _destinationCurrency?.id.toString() ?? '',
    //     exchangeRateVal: "${exchangeRateResponse?.data1}",
    //     networkId: networkId.toString(),
    //     multipleRateId: _destinationCurrency?.id.toString() ?? '',
    //     serviceRandCode: widget.service?.randCode ?? '',
    //     network: networkId.toString(),
    //     channel: networkId.toString(),
    //     amountInLocal: int.parse(onlyDigits).toString(),
    //     originCurrencyCode: 'EUR',
    //     destinationCurrencyCode:
    //         _destinationCurrency?.destinationCurrency ?? '',
    //     transactionFee: "3",
    //     receivedAmount: _amountController.text,
    //     selectedNetworkName: transferMoneyResponse!.networkName,
    //     firstName: _firstNameController.text,
    //     lastName: _lastNameController.text,
    //     receiptPhone: _phoneController.text,
    //     relationship: relationship ?? '',
    //     transactionReason: transactionPurpose ?? '',
    //     accountType: "${_destinationCurrency?.destinationCurrency}::Bank",
    //     bankName: bankName,
    //     bankCode: bankCode,
    //     bankAccount: bankAccount,
    //     bankNameText: bankNameText,
    //     bankCodeText: bankCodeText,
    //     bankBranchText: bankBranchText,
    //     bankCountryText: bankCountryText,
    //     paymentType: selectedPaymentType ?? '',
    //     beneficiaryId: selectedBeneficiary.id.toString(),
    //     beneficiaryEmail:
    //         _emailController.text.isNotEmpty ? _emailController.text : null,
    //   );
    //   pr.hide();

    //   if (validateResult is SuccessState) {
    //     if (mounted) {
    //       setState(() {}); // Update UI if needed
    //       showAlert(
    //         context: context,
    //         msg: 'Transfer validation successful!',
    //         type: ArtSweetAlertType.success,
    //       );
    //     }
    //   } else {
    //     if (mounted) {
    //       showAlert(
    //         context: context,
    //         msg: (validateResult as ErrorState).msg,
    //       );
    //     }
    //   }
    // } catch (e) {
    //   pr.hide();
    //   if (mounted) {
    //     showAlert(
    //       context: context,
    //       msg: 'An error occurred while submitting the form.',
    //     );
    //   }
    // }
  }

  _submit(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    SimpleFontelicoProgressDialog pr =
        showPr(context, msg: 'Processing. Please wait...');

    Map<String, dynamic> req = {
      // 'name':
      //     '${firstnameController.text.trim()} ${lastnameController.text.trim()}',
      // 'phone':
      //     countryDialCode + phoneController.text.trim().replaceAll(' ', ''),
      // 'relationship': relationship,
      // 'gender': gender,
      // 'country_code': country

      "first_name": firstnameController.text.trim(),
      "last_name": lastnameController.text.trim(),
      "phone":
          countryDialCode + phoneController.text.trim().replaceAll(' ', ''),
      "relationship": relationship,
      "gender": gender,
      "country_id": selectedCountryId?.id,
      "bank_account_type": selectedBankAccountType,
      "account_number": accountNumberController.text,
      "iban": ibanController.text,
      "bank_name": bankNameController.text,
      "account_holder_name": accountHolderNameController.text,
      "beneficiary_email": emailController.text
    };

    NetworkResult result = await beneficiaryService.addBeneficiary(req);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(
          msg: 'Beneficiary Added', type: ArtSweetAlertType.success);

      Navigator.of(context).pop(true);
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        validator: (value) => value!.isEmpty ? "Enter $label" : null,
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? selectedItem,
      Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: selectedItem,
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        validator: (value) => value == null ? "Select $label" : null,
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return "Enter email";
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return "Invalid email format";
    }
    return null;
  }

  @override
  void dispose() {
    firstnameController.dispose();
    lastnameController.dispose();
    phoneController.dispose();
    accountNumberController.dispose();
    ibanController.dispose();
    bankNameController.dispose();
    accountHolderNameController.dispose();
    emailController.dispose();
    countryController.dispose();
    bankPaymentMethodController.dispose();

    // Dispose all dynamic controllers
    for (var controller in _dynamicControllers.values) {
      controller.dispose();
    }
    _dynamicControllers.clear();

    super.dispose();
  }
}
