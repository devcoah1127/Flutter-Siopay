import 'dart:convert';

import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/models/enums/beneficiaries_action.dart';
import 'package:siopay/models/purpose_relation_model.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/transfer_response_model.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/beneficiaries/add_bank_account.dart';
import 'package:siopay/res/app_theme.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/models/country.dart' as c;
import 'package:siopay/l10n/app_localizations.dart';

class EditBeneficiaryPage extends StatefulWidget {
  const EditBeneficiaryPage(
      {super.key, required this.beneficiary, this.action});
  final Beneficiary beneficiary;
  final BeneficiariesAction? action;

  @override
  State<EditBeneficiaryPage> createState() => _EditBeneficiaryPageState();
}

class _EditBeneficiaryPageState extends State<EditBeneficiaryPage> {
  NetworkResult countriesResult = NetworkResult.loading('');
  late Size _size;
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  var firstnameController = TextEditingController();
  var lastnameController = TextEditingController();
  var phoneController = TextEditingController();
  var countryDialCode = '+39';
  var country = 'IT';
  List<c.Countries> fromcountries = [];
  final emailController = TextEditingController();
  String? gender;
  String? relationship;
  Countries? selectedCountryId;
  final countryController = TextEditingController();
  final currencyController = TextEditingController();

  BankListResponse? bankList;
  BankData? selectBankField;
  final bankPaymentMethodController = TextEditingController();
  PurposeReasonModel? purposeReasonModel;
  String? transactionPurpose;
  FeeDataModel? feeDataModel;
  CurrencyModel? _destinationCurrency;
  List<CurrencyModel> currencies = [];
  // Dynamic field controllers
  final Map<String, TextEditingController> _dynamicControllers = {};
  final Map<String, String> _dropdownValues = {};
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

  int? bankId;
  @override
  void initState() {
    super.initState();

    firstnameController.text = widget.beneficiary.firstName ?? "";
    lastnameController.text = widget.beneficiary.lastName ?? "";
    relationship = widget.beneficiary.relationship;
    gender = widget.beneficiary.gender;
    countryController.text = widget.beneficiary.country?.name ?? "";
    currencyController.text = widget.beneficiary.country?.currencyValue ?? "";
    phoneController.text = widget.beneficiary.phone ?? "";
    selectedCountryId = widget.beneficiary.country;
    emailController.text = widget.beneficiary.beneficiaryEmail ?? "";
    bankId = widget.beneficiary.bankId;
    // transactionPurpose = widget.beneficiary.p
    transactionPurpose = widget.beneficiary.reason;
    fetchTypes();
    getBankType();
    getRelationAndPurpose();
  }

  _parsePhone() async {
    if (widget.beneficiary.country != null) {
      try {
        var co = feeDataModel!.countries.firstWhere(
            (e) => e.phoneCode == widget.beneficiary.country?.phonecode);

        country = co.iso2 ?? "";
        countryDialCode = '+${co.phoneCode}';
      } catch (e) {
        // If no matching country found, use default values
        country = 'IT';
        countryDialCode = '+39';
      }
    }

    phoneController.text =
        widget.beneficiary.phone?.replaceAll(countryDialCode, '') ?? "";

    setState(() {});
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

  Future<void> fetchTypes() async {
    // isLoading = true;
    feeDataModel = null;
    if (mounted) setState(() {});

    final result = await transferService.getFeeTypes();

    if (result is SuccessState) {
      feeDataModel = result.value;
    }

    if (mounted) setState(() {});
  }

  Future<void> _getCountries() async {
    if (!mounted) return;

    try {
      final result = await transferService.getCountries();

      if (!mounted) return;

      if (result is SuccessState) {
        fromcountries = result.value.data.countries;
        _parsePhone();

        setState(() {
          countriesResult = result;
        });
      } else if (result is ErrorState) {
        setState(() {
          countriesResult = result;
        });
        // Optionally show a snackbar or dialog
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text(result.msg)),
        // );
      }
    } catch (e, stack) {
      if (!mounted) return;
      setState(() {
        countriesResult = NetworkResult.error('Failed to load countries');
      });
      // Optionally log the error
      // print('Error fetching countries: $e\n$stack');
    }
  }

  getBankType() async {
    try {
      var result = await transferService.getBankType({
        'destination_country_id': widget.beneficiary.country?.id,
        'destination_currency': ''
      });
      if (result is SuccessState) {
        bankList = result.value;
        try {
          selectBankField =
              bankList?.bankDetail!.firstWhere((test) => test.id == bankId);
        } catch (e) {
          // If no matching bank found, set to null
          selectBankField = null;
        }
        bankPaymentMethodController.text = selectBankField?.type ?? "";
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;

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
          title: widget.action == null
              ? l10n.editBeneficiary
              : l10n.pickBankAccount,
        ),
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // if (countriesResult is LoadingState) {
    //   return const SizedBox.expand(
    //     child: Center(
    //       child: CircularProgressIndicator(),
    //     ),
    //   );
    // }

    if (countriesResult is ErrorState) {
      return SizedBox.expand(
        child: Center(
          child: LoadingError2(
            callback: _getCountries,
            msg: (countriesResult as ErrorState).msg,
          ),
        ),
      );
    }

    List<Country> countriesList = fromcountries.isNotEmpty
        ? fromcountries
            .where((name) => name != null) // Remove nulls
            .map((name) => Country(
                  name: (name.name ?? ""),
                  flag: name.emoji ?? "",
                  code: (name.iso2 ?? "").replaceAll("+", ""),
                  dialCode: (name.phonecode ?? "").replaceAll("+", ""),
                  nameTranslations: {},
                  minLength: 0,
                  maxLength: 12,
                )) // Convert to Country
            .toList()
        : []; // Return empty list if fromcountries is empty

    return SingleChildScrollView(
      padding: theme.screenPadding,
      child: Form(
        key: _formKey,
        autovalidateMode: validationMode,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                      decoration:
                          theme.formDeco.copyWith(hintText: l10n.enterLastName),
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
          countriesList.isNotEmpty
              ? IntlPhoneField(
                  controller: phoneController,
                  textInputAction: TextInputAction.next,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  countries: countriesList,
                  keyboardType: TextInputType.phone,
                  decoration: theme.formDeco.copyWith(
                      hintText: '',
                      suffixIcon: IconButton(
                        onPressed: () async {
                          final FlutterNativeContactPicker contactPicker =
                              FlutterNativeContactPicker();

                          Contact? contact =
                              await contactPicker.selectContact();

                          if (contact != null &&
                              contact.phoneNumbers != null &&
                              contact.phoneNumbers!.isNotEmpty) {
                            phoneController.text = contact.phoneNumbers![0]
                                .replaceAll(countryDialCode, '')
                                .replaceAll(' ', '');
                            setState(() {});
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
                      return l10n.enterPhoneNumberValidation;
                    }

                    return null;
                  },
                  initialCountryCode: country,
                  onChanged: (v) {
                    countryDialCode = '+${v.countryCode}';
                    country = v.countryISOCode;
                  },
                  onCountryChanged: (c) {
                    countryDialCode = '+${c.dialCode}';
                    country = c.code;
                  },
                )
              : TextFormField(
                  controller: phoneController,
                  textInputAction: TextInputAction.next,
                  style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                  keyboardType: TextInputType.phone,
                  decoration: theme.formDeco.copyWith(
                    hintText: l10n.enterPhoneNumberHint,
                    prefixText: countryDialCode,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n.enterPhoneNumberValidation;
                    }
                    return null;
                  },
                ),

          ///RELATIONSHIPS
          FormLabel(label: l10n.relationship),
          DropdownButtonFormField(
            decoration:
                theme.formDeco.copyWith(hintText: l10n.selectRelationshipHint),
            value: relationship,
            items: transferService.relationships
                .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e,
                        style: theme.mediumTxt.copyWith(fontSize: 16.sp))))
                .toList(),
            onChanged: (v) {
              setState(() {
                relationship = v;
              });
            },
            validator: (v) {
              if (v == null) {
                return l10n.selectRelationshipWithBeneficiaryValidation;
              }

              return null;
            },
            isExpanded: true,
            menuMaxHeight: 200.h,
          ),
          Gap(20.h),

          FormLabel(label: l10n.purposeOfTransaction),
          DropdownButtonFormField(
            decoration: theme.formDeco
                .copyWith(hintText: l10n.selectPurposeOfTransactionHint),
            value: transactionPurpose,
            items: (purposeReasonModel?.reasons?.entries ?? [])
                .map((e) => DropdownMenuItem(
                    value: e.value,
                    child: Text(e.value,
                        style: theme.mediumTxt.copyWith(fontSize: 16.sp))))
                .toList(),
            onChanged: (v) {
              setState(() {
                transactionPurpose = v;
              });
            },
            validator: (v) {
              if (v == null) {
                return l10n.selectPurposeOfTransactionValidation;
              }

              return null;
            },
            isExpanded: true,
            menuMaxHeight: 200.h,
          ),
          Gap(20.h),

          ///GENDER
          FormLabel(label: l10n.gender),
          DropdownButtonFormField(
            decoration:
                theme.formDeco.copyWith(hintText: l10n.selectGenderHint),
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
            isExpanded: true,
            menuMaxHeight: 200.h,
          ),

          Gap(20.h),

          FormLabel(label: l10n.country),

          TextFormField(
            controller: countryController,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next, readOnly: true,
            enableSuggestions: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(hintText: l10n.country),
            // autovalidateMode: validationMode,
            // validator: _validateEmail,
          ),

          Gap(20.h),
          FormLabel(label: l10n.currency),

          TextFormField(
            controller: currencyController,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next, readOnly: true,
            enableSuggestions: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(hintText: l10n.currency),
            // autovalidateMode: validationMode,
            // validator: _validateEmail,
          ),

          Gap(20.h),

          FormLabel(label: l10n.beneficiaryEmail),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            readOnly: false,
            enableSuggestions: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration:
                theme.formDeco.copyWith(hintText: l10n.beneficiaryEmail),
            autovalidateMode: validationMode,
            validator: _validateEmail,
          ),
          Gap(20.h),

          ///BANKS
          Text(
            l10n.paymentInformation,
            style: theme.regularTxt
                .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),

          Gap(20.h),
          FormLabel(label: l10n.paymentMethod),
          TextFormField(
            controller: bankPaymentMethodController,
            keyboardType: TextInputType.name,
            readOnly: true,
            textInputAction: TextInputAction.next,
            enableSuggestions: true,
            style: theme.mediumTxt.copyWith(fontSize: 16.sp),
            decoration: theme.formDeco.copyWith(hintText: l10n.paymentMethod),
            // autovalidateMode: validationMode,
            // validator: _validateEmail,
          ),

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
                        'country',
                        'relationship',
                        "date_of_birth",
                        'city',
                        "transfer_reason",
                        'street',
                        "citizenship",
                        'relationship_to_sender',
                        'id'
                      ].contains(field.fieldName.toLowerCase()))
                  .map((field) {
                final isDropdown = field.validations
                    .any((v) => v.inputType.toLowerCase() == 'select');
                Map<String, dynamic> jsonMap = widget.beneficiary.toJson();
                Map<String, dynamic> nonNullMap = jsonMap
                  ..removeWhere((k, v) => v == null);
                List<String> filledKeys = nonNullMap.keys.toList();
                for (var key in filledKeys) {
                  print("$key: ${nonNullMap[key]}");

                  if (key == field.fieldName) {
                    final isDropdown = field.validations
                        .any((v) => v.inputType.toLowerCase() == 'select');
                    List<String> allowedIds = [];
                    Map<String, String> idToDisplay = {};
                    for (var v in field.validations) {
                      if (v.validationValue != null) {
                        try {
                          final Map<String, dynamic> parsedJson =
                              jsonDecode(v.validationValue!);
                          if (parsedJson.containsKey('in')) {
                            if (parsedJson['in'] is List) {
                              allowedIds = (parsedJson['in'] as List)
                                  .map((e) => e.toString())
                                  .toList();
                              for (var id in allowedIds) {
                                idToDisplay[id] =
                                    id; // If only id is present, display is same
                              }
                            } else if (parsedJson['in'] is Map) {
                              final map = parsedJson['in'] as Map;
                              allowedIds =
                                  map.keys.map((e) => e.toString()).toList();
                              idToDisplay = map.map((k, v) =>
                                  MapEntry(k.toString(), v.toString()));
                            }
                          }
                        } catch (_) {
                          if (v.validationValue!.contains(',')) {
                            allowedIds = v.validationValue!
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();
                            for (var id in allowedIds) {
                              idToDisplay[id] = id;
                            }
                          }
                        }
                      }
                    }

                    String? valueToSet = jsonMap[key]?.toString();
                    if (isDropdown && allowedIds.isNotEmpty) {
                      // If beneficiary value is not in allowed ids, use the first allowed id
                      valueToSet = allowedIds.contains(valueToSet)
                          ? valueToSet
                          : allowedIds.isNotEmpty
                              ? allowedIds.first
                              : null;
                    }

                    _dynamicControllers[key] =
                        TextEditingController(text: valueToSet ?? '');

                    // For dropdown fields, you may also want to set _dropdownValues for the UI
                    if (isDropdown) {
                      _dropdownValues[key] = valueToSet ?? '';
                    }

                    return Column(
                      children: [
                        const SizedBox(height: 16),
                        if (isDropdown) ...[
                          DropdownButtonFormField<String>(
                            value: valueToSet,
                            decoration: theme.formDeco.copyWith(
                              labelText: key,
                              filled: true,
                              fillColor: Colors.grey.withOpacity(.3),
                              suffixIcon: Icon(Icons.arrow_drop_down,
                                  color: Colors.grey[600]),
                            ),
                            items: allowedIds.map((id) {
                              return DropdownMenuItem<String>(
                                value: id,
                                child: Text(
                                  idToDisplay[id] ?? id,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }).toList(),
                            isExpanded: true,
                            onChanged: null,
                            menuMaxHeight: 200.h,
                            disabledHint: Row(
                              children: [
                                Text(
                                  idToDisplay[valueToSet] ?? valueToSet ?? '',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.arrow_drop_down,
                                    color: Colors.grey[600]),
                              ],
                            ),
                            validator: (value) => value?.isEmpty ?? true
                                ? '$key is required'
                                : null,
                          ),
                        ] else ...[
                          TextFormField(
                            controller: _dynamicControllers[key],
                            readOnly: true,
                            decoration: theme.formDeco.copyWith(
                              labelText: key,
                              filled: true,
                              fillColor: Colors.grey.withOpacity(.3),
                            ),
                          ),
                        ],
                      ],
                    );
                  }
                }

                return SizedBox();
              })
            ],
            // _bankAccounts(context),

            ///BTN
            Gap(30.h),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      _delete(context);
                    },
                    style: theme.priBtnStyle.copyWith(
                        backgroundColor:
                            const WidgetStatePropertyAll(Colors.red)),
                    child: SizedBox(
                      height: theme.kBtnHeight,
                      child: Center(
                        child: Text(
                          l10n.delete,
                          style:
                              theme.semiBoldTxt.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
                Gap(20.w),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      _submit(context);
                    },
                    style: theme.priBtnStyle,
                    child: SizedBox(
                      height: theme.kBtnHeight,
                      child: Center(
                        child: Text(
                          l10n.save,
                          style:
                              theme.semiBoldTxt.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Gap(30.h),
          ],
        ]),
      ),
    );
  }

  _submit(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    SimpleFontelicoProgressDialog pr =
        showPr(context, msg: l10n.processingPleaseWait);

    widget.beneficiary.firstName = firstnameController.text.trim();
    widget.beneficiary.lastName = lastnameController.text.trim();
    widget.beneficiary.phone =
        countryDialCode + phoneController.text.trim().replaceAll(' ', '');
    widget.beneficiary.relationship = relationship!;
    widget.beneficiary.reason = transactionPurpose;
    widget.beneficiary.gender = gender!;
    // widget.beneficiary.countryId = int.parse(country);

    NetworkResult result =
        await beneficiaryService.updateBeneficiary(widget.beneficiary);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(
          msg: l10n.beneficiaryUpdated, type: ArtSweetAlertType.success);

      if (widget.action != null) return;

      Navigator.of(context).pop(true);
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
  }

  _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    var proceed = await ArtSweetAlert.show(
      context: context,
      artDialogArgs: ArtDialogArgs(
          dialogDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              color: Theme.of(context).scaffoldBackgroundColor),
          type: ArtSweetAlertType.question,
          title: l10n.areYouSureDeleteBeneficiary,
          confirmButtonText: l10n.yes,
          cancelButtonText: l10n.no,
          confirmButtonColor: Colors.green.shade800,
          cancelButtonColor: Colors.red,
          showCancelBtn: true,
          onConfirm: () {
            Navigator.of(context).pop(true);
          }),
    );

    if (proceed != true) return;

    SimpleFontelicoProgressDialog pr = showPr(context);

    NetworkResult result =
        await beneficiaryService.deleteBeneficiary(widget.beneficiary.id ?? 0);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(
          msg: l10n.beneficiaryDeleted, type: ArtSweetAlertType.success);

      Navigator.of(context).pop(true);
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
  }

  _deleteBank(BuildContext context, int bankId) async {
    final l10n = AppLocalizations.of(context)!;

    var proceed = await ArtSweetAlert.show(
      context: context,
      artDialogArgs: ArtDialogArgs(
          dialogDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              color: Theme.of(context).scaffoldBackgroundColor),
          type: ArtSweetAlertType.question,
          title: l10n.areYouSureDeleteBankAccount,
          confirmButtonText: l10n.yes,
          cancelButtonText: l10n.no,
          confirmButtonColor: Colors.green.shade800,
          cancelButtonColor: Colors.red,
          showCancelBtn: true,
          onConfirm: () {
            Navigator.of(context).pop(true);
          }),
    );

    if (proceed != true) return;

    SimpleFontelicoProgressDialog pr = showPr(context);

    NetworkResult result = await beneficiaryService.rmvBeneficiaryBank(
        widget.beneficiary.id ?? 0, bankId);
    pr.hide();

    if (result is SuccessState) {
      await showAlert(
          msg: l10n.accountRemoved, type: ArtSweetAlertType.success);

      widget.beneficiary.bankAccounts?.removeWhere((e) => e.id == bankId);
      setState(() {});
    } else {
      showAlert(msg: (result as ErrorState).msg);
    }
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
    emailController.dispose();
    countryController.dispose();
    currencyController.dispose();
    bankPaymentMethodController.dispose();

    // Dispose all dynamic controllers
    for (var controller in _dynamicControllers.values) {
      controller.dispose();
    }
    _dynamicControllers.clear();

    super.dispose();
  }
}
