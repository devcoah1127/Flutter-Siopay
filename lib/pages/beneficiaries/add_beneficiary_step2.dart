// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:siopay/utils/custom_dropdown_field.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/purpose_relation_model.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/transfer_response_model.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/m_app_bar.dart';

class AddBeneficiaryStep2 extends StatefulWidget {
  Map<String, dynamic>? data;
  CountryServiceModel? destinationCountry;
  CurrencyModel? destinationCurrency;

  AddBeneficiaryStep2(
      {super.key,
      this.data,
      this.destinationCountry,
      this.destinationCurrency});

  @override
  State<AddBeneficiaryStep2> createState() => _AddBeneficiaryPageState();
}

class _AddBeneficiaryPageState extends State<AddBeneficiaryStep2> {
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

    getBankType();
  }

  getBankType() async {
    try {
      var result = await transferService.getBankType({
        'destination_country_id': widget.destinationCountry?.id,
        'destination_currency': widget.destinationCurrency?.id ?? ''
      });
      if (result is SuccessState) {
        bankList = result.value;
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);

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
            title: "Add New Beneficiary",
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
                "Payment Information",
                style: theme.regularTxt
                    .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),

              Gap(20.h),
              const FormLabel(label: 'Payment Method'),
              if (bankList != null)
                Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.withOpacity(.3)),
                    child: CustomDropDownSearch<String>(
                      validator: (p0) {
                        if (p0 == null) {
                          return 'Select Bank Payment Method';
                        }
                        return null;
                      },
                      searchText: 'Search Payment Method',
                      hintText: 'Search Payment Method',
                      maxPopupHeight: 250,
                      showSearchbar: true,
                      filterFn: (p0, p1) {
                        return (p0?.toString() ?? '')
                            .toLowerCase()
                            .contains(p1.toLowerCase());
                      },
                      itemAsString: (val) => val.toString(),
                      selectedItem: selectBankField?.type,
                      items:
                          bankList?.bankDetail?.map((e) => e.type).toList() ??
                              [],
                      onChanged: (newValue) {
                        setState(() {
                          _dropdownValues = {};
                          selectBankField = bankList?.bankDetail
                              ?.firstWhere((e) => e.type == newValue);
                        });
                      },
                    )),
              // CustomDropDownSearch(
              //   validator: (v) {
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
              //   selectedItem: selectBankField?.type,
              //   items: bankList?.bankDetail
              //           ?.map((e) => e.type)
              //           .toList() ??
              //       [],
              //   onChanged: (val) {
              //     setState(() {
              //       selectBankField = bankList?.bankDetail
              //           ?.firstWhere((e) => e.type == val);
              //     });
              //   },
              // ),
              // DropdownButtonFormField(
              //   decoration: theme.formDeco
              //       .copyWith(hintText: 'Select Bank Payment Method'),
              //   value: selectBankField,
              //   items: bankList?.bankDetail
              //       ?.map((e) => DropdownMenuItem(
              //           value: e,
              //           child: Text(e.type,
              //               style: theme.mediumTxt
              //                   .copyWith(fontSize: 16.sp))))
              //       .toList(),
              //   onChanged: (v) {
              //     setState(() {
              //       selectBankField = v;
              //     });
              //   },
              //   autovalidateMode: validationMode,
              //   validator: (v) {
              //     if (v == null) {
              //       return 'Select Bank Payment Method';
              //     }

              //     return null;
              //   },
              // ),
              if (selectBankField != null) ...[
                // Dynamic fields section
                if (selectBankField != null) ...[
                  ...selectBankField!.fields
                      .where((field) => ![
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
                          ].contains(field.fieldName.toLowerCase()))
                      .map((field) {
                    final isDropdown = field.validations
                        .any((v) => v.inputType.toLowerCase() == 'select');

                    if (isDropdown) {
                      final options = field.validations
                          .where((v) => v.validationValue != null)
                          .expand((v) {
                        try {
                          if (v.validationValue == null)
                            return <MapEntry<String, String>>[];

                          try {
                            final Map<String, dynamic> parsedJson =
                                jsonDecode(v.validationValue!);
                            if (parsedJson.containsKey('in')) {
                              if (parsedJson['in'] is List) {
                                return (parsedJson['in'] as List).map((e) =>
                                    MapEntry(e.toString(), e.toString()));
                              } else if (parsedJson['in'] is Map) {
                                final map = parsedJson['in'] as Map;
                                return map.entries.map((e) => MapEntry(
                                    e.key.toString(), e.value.toString()));
                              }
                            } else {
                              if (field.fieldName == "mobile_provider") {
                                for (var e in parsedJson.entries) {
                                  if ((widget.destinationCountry?.name ?? "")
                                      .startsWith(e.key)) {
                                    final map = e.value as Map;

                                    if (map.containsKey('in')) {
                                      if (map['in'] is Map) {
                                        final map1 = map['in'] as Map;

                                        return map1.entries.map((e) => MapEntry(
                                            e.key.toString(),
                                            e.value.toString()));
                                      }
                                    }
                                  }
                                }
                                return [];
                              }
                            }
                          } catch (_) {
                            if (v.validationValue!.contains(',')) {
                              return v.validationValue!
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .map((e) => MapEntry(e, e));
                            }
                          }
                        } catch (e) {
                          debugPrint('Error processing validation value: $e');
                        }
                        return <MapEntry<String, String>>[];
                      }).toList();

                      return Column(
                        children: [
                          const SizedBox(height: 16),

                          Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  color: Colors.grey.withOpacity(.3)),
                              child: CustomDropDownSearch<String>(
                                validator: (value) => value?.isEmpty ?? true
                                    ? '${field.fieldName} is required'
                                    : null,
                                searchText: 'Search ${field.fieldName} ',
                                hintText: field.fieldName,
                                maxPopupHeight: 250,
                                showSearchbar: true,
                                filterFn: (p0, p1) {
                                  return (p0.toString() ?? '')
                                      .toLowerCase()
                                      .contains(p1.toLowerCase());
                                },
                                itemAsString: (val) => val.toString(),
                                selectedItem:
                                    field.fieldName == "mobile_provider" ||
                                            field.fieldName == "country"
                                        ? _showdropdownValues[field.fieldName]
                                        : _dropdownValues[field.fieldName],
                                items: options
                                    .map((e) => e.value as String)
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      if (field.fieldName ==
                                              "mobile_provider" ||
                                          field.fieldName == "country") {
                                        _dropdownValues[field.fieldName] =
                                            options
                                                .firstWhere(
                                                    (e) => e.value == value)
                                                .key;
                                      } else {
                                        _dropdownValues[field.fieldName] =
                                            value;
                                      }

                                      _showdropdownValues[field.fieldName] =
                                          value;
                                      // Store display text in *_text field
                                      if (field.fieldName
                                          .toLowerCase()
                                          .endsWith('_code')) {
                                        final textFieldName =
                                            '${field.fieldName}_text';
                                        _getController(textFieldName);
                                        final selectedOption =
                                            options.firstWhere(
                                          (o) => o.key == value,
                                          orElse: () => MapEntry(value, value),
                                        );
                                        _dynamicControllers[textFieldName]!
                                            .text = selectedOption.value;
                                      }
                                    });
                                  }
                                },
                              )),
                          // DropdownButtonFormField<String>(
                          //   value: _dropdownValues[field.fieldName],
                          //   decoration: theme.formDeco.copyWith(
                          //     labelText: field.fieldName,
                          //     filled: true,
                          //     fillColor: Colors.grey.withOpacity(.3),
                          //   ),
                          //   items: options.map((option) {
                          //     return DropdownMenuItem<String>(
                          //       value: option.key,
                          //       child: Text(option.value),
                          //     );
                          //   }).toList(),
                          //   isExpanded: true,
                          //   onChanged: (value) {
                          //     if (value != null) {
                          //       setState(() {
                          //         _dropdownValues[field.fieldName] =
                          //             value;
                          //         // Store display text in *_text field
                          //         if (field.fieldName
                          //             .toLowerCase()
                          //             .endsWith('_code')) {
                          //           final textFieldName =
                          //               '${field.fieldName}_text';
                          //           _getController(textFieldName);
                          //           final selectedOption =
                          //               options.firstWhere(
                          //             (o) => o.key == value,
                          //             orElse: () =>
                          //                 MapEntry(value, value),
                          //           );
                          //           _dynamicControllers[
                          //                   textFieldName]!
                          //               .text = selectedOption.value;
                          //         }
                          //       });
                          //     }
                          //   },
                          //   validator: (value) =>
                          //       value?.isEmpty ?? true
                          //           ? '${field.fieldName} is required'
                          //           : null,
                          // ),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _getController(field.fieldName),
                            decoration: theme.formDeco.copyWith(
                              labelText: field.fieldName,
                              filled: true,
                              fillColor: Colors.grey.withOpacity(.3),
                            ),
                            validator: (value) => value?.isEmpty ?? true
                                ? '${field.fieldName} is required'
                                : null,
                          ),
                        ],
                      );
                    }
                  }).toList(),
                ],

                // const FormLabel(label: 'Bank Account Type'),
                // DropdownButtonFormField(
                //   decoration: theme.formDeco
                //       .copyWith(hintText: 'Select Bank Account Type'),
                //   value: selectedBankAccountType,
                //   items: accountTypes
                //       .map((e) => DropdownMenuItem(
                //           value: e,
                //           child: Text(e,
                //               style: theme.mediumTxt
                //                   .copyWith(fontSize: 16.sp))))
                //       .toList(),
                //   onChanged: (v) {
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
                //     }

                //     return null;
                //   },
                // ),

                Gap(30.h),

                // ///BTN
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
                        'Proceed',
                        style: theme.semiBoldTxt.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                )
              ],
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
          'relationship_to_sender', 'country',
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

    final SimpleFontelicoProgressDialog pr = showPr(context);

    final bankFields = _collectDynamicFieldValues();

    Map<String, dynamic> req = {
      "bank_id": selectBankField?.id,
    };
    req.addAll(widget.data ?? {});
    req.addAll(bankFields);

    NetworkResult result = await beneficiaryService.addBeneficiary(req);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(
          msg: 'Beneficiary Added', type: ArtSweetAlertType.success);

      Navigator.of(context).pop(true);
      Navigator.of(context).pop(true);
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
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
