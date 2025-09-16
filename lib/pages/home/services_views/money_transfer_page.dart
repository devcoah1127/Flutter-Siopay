import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/exchange_rate_response.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/models/transfer_response_model.dart';
import 'package:siopay/network/network_result.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/pages/beneficiaries/add_beneficiary.dart';
import 'dart:convert';

import '../../../models/purpose_relation_model.dart';
import 'package:siopay/l10n/app_localizations.dart';

class MoneyTransferForm extends StatefulWidget {
  final ServiceModel? service;
  const MoneyTransferForm({super.key, this.service});

  @override
  _MoneyTransferFormState createState() => _MoneyTransferFormState();
}

class _MoneyTransferFormState extends State<MoneyTransferForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  List<c.Countries> fromCountries = [];

  // Dynamic field controllers
  final Map<String, TextEditingController> _dynamicControllers = {};
  final Map<String, String> _dropdownValues = {};
  NetworkResult fromCountryResult = NetworkResult.loading('');
  NetworkResult toCountryResult = NetworkResult.loading('');
  // Form state variables
  bool isLoading = true;
  bool serviceOptionsLoading = false;
  bool isSubmitting = false;
  String? selectedBeneficiaryId;
  String? selectedPaymentType;
  String? relationship;
  String? transactionPurpose;
  String? selectExchangeRow = "";
  // Service-related state
  FeeDataModel? feeDataModel;
  String? _feeType;
  CountryServiceModel? _destinationCountry;
  CurrencyModel? _destinationCurrency;
  List<CurrencyModel> currencies = [];
  String? _serviceOption;
  List<String> serviceOptions = [];
  Map<String, int> networkIds = {};
  ExchangeRateResponse? exchangeRateResponse;
  TransferMoneyResponse? transferMoneyResponse;
  PurposeReasonModel? purposeReasonModel;
  List<Beneficiary> beneficiaries = [];
  Beneficiary? selectedbeneficiary;
  String? displayValue;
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

  // Removed unused validation methods

  @override
  void initState() {
    super.initState();
    resetValues();
  }

  _getData() async {
    setState(() {
      fromCountryResult = NetworkResult.loading('');
    });

    fromCountryResult = await transferService.getCountriesWithAuth();

    if (fromCountryResult is SuccessState) {
      fromCountries = (fromCountryResult as SuccessState).value.data.countries;
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> resetValues() async {
    _destinationCurrency = null;
    _destinationCountry = null;
    _serviceOption = null;
    _feeType = null;
    _amountController.clear();
    selectedBeneficiaryId = null;
    isLoading = true;
    relationship = null;
    transactionPurpose = null;
    _firstNameController.clear();
    _lastNameController.clear();
    _emailController.clear();
    _phoneController.clear();
    feeDataModel = null;
    exchangeRateResponse = null;
    transferMoneyResponse = null;
    beneficiaries = [];
    networkIds.clear();
    serviceOptions.clear();
    purposeReasonModel = null;
    _getData();

    getBeneficiaries();
    getRelationAndPurpose();
    await fetchTypes();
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

  getBeneficiaries() async {
    try {
      var result =
          await beneficiaryService.getBeneficiaries('?page=0&limit=20');
      if (result is SuccessState) {
        beneficiaries = result.value;
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {}
  }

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

  Future<void> _fetchServiceOptions() async {
    if (_destinationCountry == null || _destinationCurrency == null) return;

    try {
      serviceOptionsLoading = true;
      _serviceOption = null;
      serviceOptions = [];
      if (mounted) setState(() {});

      final result = await transferService.getExchangeCalculate(
        countryId: _destinationCountry!.id.toString(),
        currencyId: _destinationCurrency!.id.toString(),
        amount: _amountController.text.trim(),
      );

      if (result is SuccessState) {
        exchangeRateResponse = result.value;
        final networks = exchangeRateResponse!.networks
            .where((network) => network.status == 1)
            .toList();

        networkIds.clear();
        serviceOptions = networks.map((network) {
          final bankName = network.bankName?.type ?? network.name;
          final minAmt = network.minAmt.toString();
          final maxAmt = network.maxAmt.toString();
          final commission = network.commission.toString();
          final serviceOption = '$bankName ($minAmt-$maxAmt) $commission%';

          networkIds[serviceOption] = network.id;

          return serviceOption;
        }).toList();

        if (serviceOptions.isNotEmpty) {
          _serviceOption = serviceOptions.first;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.failedToFetchServiceOptions)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.failedToFetchServiceOptions)),
      );
    } finally {
      serviceOptionsLoading = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _estimateFee() async {
    if (mounted) setState(() => isSubmitting = true);

    SimpleFontelicoProgressDialog pr = showPr(context);

    try {
      // Get network ID from stored mapping
      final networkId = networkIds[_serviceOption!];
      if (networkId == null) {
        throw Exception('Network ID not found for selected service option');
      }
      final bankName = _serviceOption!.split(' ').first;

      final response = await transferService.getNetworkRates(
        countryId: _destinationCountry!.id!,
        amount: double.parse(_amountController.text.trim()),
        networkId: networkId,
        feeType: _feeType ?? "including_fee",
        destinationAmount: exchangeRateResponse!.data,
        exchangeRate: exchangeRateResponse!.data1,
        bank: bankName,
      );

      pr.hide();

      if (response is SuccessState) {
        transferMoneyResponse = response.value;
        if (mounted) {
          setState(() {}); // Trigger rebuild to show beneficiary list
          showAlert(
            context: context,
            msg: AppLocalizations.of(context)!.feeEstimationSuccessful,
            type: ArtSweetAlertType.success,
          );
        }
      } else {
        if (mounted) {
          showAlert(
            context: context,
            msg: (response as ErrorState).msg,
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      pr.hide();
      showAlert(
        context: context,
        msg: AppLocalizations.of(context)!.somethingWentWrong,
      );
    }

    if (mounted) setState(() => isSubmitting = false);
  }

  Map<String, dynamic> _collectDynamicFieldValues() {
    final Map<String, dynamic> values = {};

    if (transferMoneyResponse != null) {
      for (var field in transferMoneyResponse!.bankData.fields) {
        final fieldName = field.fieldName.toLowerCase();
        if (![
          'amount',
          'firstname',
          'first_name',
          'lastname',
          'last_name',
          'email',
          'phone',
          'relationship',
          'purpose',
          'payment_type',
          'phone_number',
          'country',
          'transfer_reason'
        ].contains(fieldName)) {
          final isDropdown = field.validations
              .any((v) => v.inputType.toLowerCase() == 'select');

          if (isDropdown) {
            // For dropdown fields, use the selected value (which should be the ID/key)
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
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final SimpleFontelicoProgressDialog pr = showPr(context);
    try {
      // Get network ID from stored mapping
      final networkId = networkIds[_serviceOption!];
      if (networkId == null) {
        throw Exception('Network ID not found for selected service option');
      }

      // final bankFields = _collectDynamicFieldValues();
      final bankName = _dropdownValues['bank_name'] ?? '';
      final bankNameText = _dynamicControllers['bank_name_text']?.text;
      final bankCode = _dropdownValues['bank_code'] ??
          ''; // Using selected key for bank_code
      // final bankCodeText = _dynamicControllers['bank_code_text']?.text ??
      ''; // Using display text for bank_code_text
      final bankAccount = _dropdownValues['bank_account'] ?? '';
      final bankBranchText = _dynamicControllers['bank_branch_text']?.text;
      final bankCountryText = _dynamicControllers['bank_country_text']?.text;
      final wallet = userService.userDetails.userWallet!.walletServices!.first;

      var selectedBeneficiary = transferMoneyResponse?.beneficiary
          ?.firstWhere((b) => b.id.toString() == selectedBeneficiaryId);

      String onlyDigits =
          exchangeRateResponse?.data.replaceAll(RegExp(r'[^\d]'), '') ?? '0';
      final validateResult = await transferService.validateTransfer(
        walletId: wallet.walletId.toString(),
        serviceId: widget.service?.id.toString() ?? '',
        destinationPhoneCode: selectedBeneficiary?.country?.phonecode ?? '',
        feeType: _feeType ?? 'including_fee',
        amountUsd: _amountController.text,
        destinationCountryId: _destinationCountry?.id.toString() ?? '',
        destinationCurrency: _destinationCurrency?.id.toString() ?? '',
        exchangeRateVal: "${exchangeRateResponse?.data1}",
        networkId: networkId.toString(),
        multipleRateId: _destinationCurrency?.id.toString() ?? '',
        serviceRandCode: widget.service?.randCode ?? '',
        network: networkId.toString(),
        channel: networkId.toString(),
        amountInLocal: int.parse(onlyDigits).toString(),
        originCurrencyCode: 'EUR',
        destinationCurrencyCode:
            _destinationCurrency?.destinationCurrency ?? '',
        transactionFee: (transferMoneyResponse!.fee).replaceAll("EUR", ""),
        receivedAmount: _amountController.text,
        selectedNetworkName: transferMoneyResponse!.networkName,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        receiptPhone: _phoneController.text,
        relationship: relationship ?? '',
        transactionReason: transactionPurpose ?? '',
        accountType: selectedBeneficiary?.azaBank?.type ?? '',
        bankName: bankName,
        bankCode: bankCode,
        bankAccount: bankAccount,
        bankNameText: bankNameText,
        // bankCodeText: bankCodeText,
        bankBranchText: bankBranchText,
        bankCountryText: bankCountryText,
        paymentType: selectedPaymentType ?? '',
        beneficiaryId: selectedBeneficiary?.id.toString(),
        beneficiaryEmail:
            _emailController.text.isNotEmpty ? _emailController.text : null,
      );
      pr.hide();

      if (validateResult is SuccessState) {
        if (mounted) {
          setState(() {
            Navigator.pop(context, true);
          }); // Update UI if needed
          showAlert(
            context: context,
            msg: AppLocalizations.of(context)!.transferValidationSuccessful,
            type: ArtSweetAlertType.success,
          );
        }
      } else {
        if (mounted) {
          showAlert(
            context: context,
            msg: (validateResult as ErrorState).msg,
          );
        }
      }
    } catch (e) {
      pr.hide();
      if (mounted) {
        showAlert(
          context: context,
          msg: AppLocalizations.of(context)!
              .anErrorOccurredWhileSubmittingTheForm,
        );
      }
    }
  }

  Future<T?> _showSearchableDialog<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required Widget Function(T) itemBuilder,
    required bool Function(T, String) filterFn,
    String? searchHint,
  }) async {
    String searchQuery = '';
    final l10n = AppLocalizations.of(context)!;
    final hintText = searchHint ?? l10n.search;

    return showDialog<T>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final filteredItems =
                items.where((item) => filterFn(item, searchQuery)).toList();

            return AlertDialog(
              title: Text(title),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: hintText,
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) => setState(() => searchQuery = value),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return InkWell(
                              onTap: () => Navigator.of(context).pop(item),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 16.0,
                                ),
                                child: itemBuilder(item),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: Text(l10n.cancel),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    for (var controller in _dynamicControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _getDisplayValueForField(String fieldName, String? value) {
    if (value == null || value.isEmpty) return '';

    // Find the field in transferMoneyResponse
    if (transferMoneyResponse != null) {
      final field = transferMoneyResponse!.bankData.fields.firstWhere(
          (f) => f.fieldName == fieldName,
          orElse: () => BankField(
              id: 0,
              bankId: 0,
              fieldName: '',
              createdAt: '',
              updatedAt: '',
              validations: []));

      if (field.fieldName.isNotEmpty) {
        final isDropdown =
            field.validations.any((v) => v.inputType.toLowerCase() == 'select');

        if (isDropdown) {
          // Parse validation values to get the display mapping
          for (var validation in field.validations) {
            if (validation.validationValue != null) {
              try {
                final Map<String, dynamic> parsedJson =
                    jsonDecode(validation.validationValue!);
                if (parsedJson.containsKey('in')) {
                  if (parsedJson['in'] is Map) {
                    final map = parsedJson['in'] as Map;
                    // Return the display value for the given value
                    return map[value]?.toString() ?? value;
                  } else if (parsedJson['in'] is List) {
                    // If it's a list, the value is the same as display
                    return value;
                  }
                }
              } catch (_) {
                // Handle comma-separated values
                if (validation.validationValue!.contains(',')) {
                  final allowedIds = validation.validationValue!
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
                  if (allowedIds.contains(value)) {
                    return value;
                  }
                }
              }
            }
          }
        }
      }
    }

    // Fallback to the original value
    return value;
  }

  Map<String, String> _getValidationOptionsForField(String fieldName) {
    final Map<String, String> options = {};

    if (transferMoneyResponse != null) {
      final field = transferMoneyResponse!.bankData.fields.firstWhere(
          (f) => f.fieldName == fieldName,
          orElse: () => BankField(
              id: 0,
              bankId: 0,
              fieldName: '',
              createdAt: '',
              updatedAt: '',
              validations: []));

      if (field.fieldName.isNotEmpty) {
        final isDropdown =
            field.validations.any((v) => v.inputType.toLowerCase() == 'select');

        if (isDropdown) {
          for (var validation in field.validations) {
            if (validation.validationValue != null) {
              try {
                final Map<String, dynamic> parsedJson =
                    jsonDecode(validation.validationValue!);
                if (parsedJson.containsKey('in')) {
                  if (parsedJson['in'] is Map) {
                    final map = parsedJson['in'] as Map;
                    options.addAll(map
                        .map((k, v) => MapEntry(k.toString(), v.toString())));
                  } else if (parsedJson['in'] is List) {
                    final list = parsedJson['in'] as List;
                    for (var item in list) {
                      options[item.toString()] = item.toString();
                    }
                  }
                }
              } catch (_) {
                // Handle comma-separated values
                if (validation.validationValue!.contains(',')) {
                  final allowedIds = validation.validationValue!
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
                  for (var id in allowedIds) {
                    options[id] = id;
                  }
                }
              }
            }
          }
        }
      }
    }

    return options;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(widget.service!.name)),
      body: RefreshIndicator(
        onRefresh: resetValues,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: isLoading
              ? const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        FormField<String>(
                          validator: (value) =>
                              _feeType == null ? l10n.required : null,
                          builder: (state) {
                            return InkWell(
                              onTap: () async {
                                final result = await _showSearchableDialog<
                                    MapEntry<String, String>>(
                                  context: context,
                                  title: l10n.selectFeeType,
                                  items: feeDataModel != null
                                      ? feeDataModel!.feeType.entries.toList()
                                      : [],
                                  itemBuilder: (entry) => Text(entry.value),
                                  filterFn: (entry, query) => entry.value
                                      .toLowerCase()
                                      .contains(query.toLowerCase()),
                                  searchHint: l10n.searchFeeType,
                                );
                                if (result != null) {
                                  setState(() => _feeType = result.key);
                                  state.didChange(result.key);
                                }
                              },
                              child: InputDecorator(
                                decoration: theme.formDeco.copyWith(
                                  labelText: l10n.selectFeeType,
                                  filled: true,
                                  fillColor: Colors.grey.withOpacity(.3),
                                  errorText: state.errorText,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _feeType != null
                                          ? feeDataModel!.feeType[_feeType]!
                                          : l10n.selectFeeType,
                                      style: TextStyle(
                                        color: _feeType == null
                                            ? Colors.grey[600]
                                            : Colors.black,
                                      ),
                                    ),
                                    Icon(Icons.arrow_drop_down,
                                        color: Colors.grey[600]),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _amountController,
                                decoration: theme.formDeco.copyWith(
                                    labelText: '${l10n.sendAmount} *',
                                    filled: true,
                                    prefixIcon: const Icon(Icons.money)),
                                keyboardType: TextInputType.text,
                                onChanged: (value) {
                                  if (value.isNotEmpty &&
                                      _destinationCountry != null &&
                                      _destinationCurrency != null) {
                                    _fetchServiceOptions();
                                  } else {}
                                },
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? l10n.required
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                initialValue: 'EUR',
                                decoration: theme.formDeco.copyWith(
                                    labelText: l10n.currency,
                                    filled: true,
                                    enabled: false),
                                readOnly: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FormField<CountryServiceModel>(
                          validator: (value) => _destinationCountry == null
                              ? l10n.required
                              : null,
                          builder: (state) {
                            return InkWell(
                              onTap: () async {
                                final result = await _showSearchableDialog<
                                    CountryServiceModel>(
                                  context: context,
                                  title: l10n.selectDestinationCountry,
                                  items: feeDataModel!.countries,
                                  itemBuilder: (country) =>
                                      Text(country.name ?? ''),
                                  filterFn: (country, query) =>
                                      country.name
                                          ?.toLowerCase()
                                          .contains(query.toLowerCase()) ??
                                      false,
                                  searchHint: l10n.searchCountries,
                                );
                                if (result != null) {
                                  setState(() {
                                    _destinationCountry = result;
                                    _destinationCurrency = null;
                                    currencies = [];
                                    if (result.currencyList != null &&
                                        result.currencyList!.isNotEmpty) {
                                      currencies = result.currencyList!;
                                    }
                                  });
                                  state.didChange(result);
                                }
                              },
                              child: InputDecorator(
                                decoration: theme.formDeco.copyWith(
                                  labelText: '${l10n.destinationCountry} *',
                                  filled: true,
                                  fillColor: Colors.grey.withOpacity(.3),
                                  errorText: state.errorText,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _destinationCountry?.name ??
                                          l10n.selectCountry,
                                      style: TextStyle(
                                        color: _destinationCountry == null
                                            ? Colors.grey[600]
                                            : Colors.black,
                                      ),
                                    ),
                                    Icon(Icons.arrow_drop_down,
                                        color: Colors.grey[600]),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        FormField<CurrencyModel>(
                          validator: (value) => _destinationCurrency == null
                              ? l10n.required
                              : null,
                          builder: (state) {
                            return InkWell(
                              onTap: () async {
                                if (currencies.isEmpty) return;

                                final result =
                                    await _showSearchableDialog<CurrencyModel>(
                                  context: context,
                                  title: l10n.selectDestinationCurrency,
                                  items: currencies,
                                  itemBuilder: (cur) => Text(
                                      "${cur.destinationCurrency}-${cur.destinationAmount}"),
                                  filterFn: (cur, query) =>
                                      "${cur.destinationCurrency}-${cur.destinationAmount}"
                                          .toLowerCase()
                                          .contains(query.toLowerCase()),
                                  searchHint: l10n.searchCurrency,
                                );
                                if (result != null) {
                                  setState(() {
                                    _destinationCurrency = result;
                                    _serviceOption = null;
                                    serviceOptions = [];
                                  });
                                  state.didChange(result);
                                  if (_amountController.text.isNotEmpty) {
                                    _fetchServiceOptions();
                                  }
                                }
                              },
                              child: InputDecorator(
                                decoration: theme.formDeco.copyWith(
                                  labelText: '${l10n.destinationCurrency} *',
                                  filled: true,
                                  fillColor: Colors.grey.withOpacity(.3),
                                  errorText: state.errorText,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _destinationCurrency != null
                                          ? "${_destinationCurrency!.destinationCurrency}-${_destinationCurrency!.destinationAmount}"
                                          : l10n.selectCurrency,
                                      style: TextStyle(
                                        color: _destinationCurrency == null
                                            ? Colors.grey[600]
                                            : Colors.black,
                                      ),
                                    ),
                                    Icon(Icons.arrow_drop_down,
                                        color: Colors.grey[600]),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Stack(
                          children: [
                            FormField<String>(
                              validator: (value) =>
                                  _serviceOption == null ? l10n.required : null,
                              builder: (state) {
                                return InkWell(
                                  onTap: serviceOptionsLoading
                                      ? null
                                      : () async {
                                          final result =
                                              await _showSearchableDialog<
                                                  String>(
                                            context: context,
                                            title: l10n.selectServiceOption,
                                            items: serviceOptions,
                                            itemBuilder: (service) =>
                                                Text(service),
                                            filterFn: (service, query) =>
                                                service.toLowerCase().contains(
                                                    query.toLowerCase()),
                                            searchHint:
                                                l10n.searchServiceOptions,
                                          );
                                          if (result != null) {
                                            setState(
                                                () => _serviceOption = result);
                                            state.didChange(result);
                                          }
                                        },
                                  child: InputDecorator(
                                    decoration: theme.formDeco.copyWith(
                                      labelText: '${l10n.serviceOptions} *',
                                      filled: true,
                                      fillColor: Colors.grey.withOpacity(.3),
                                      errorText: state.errorText,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _serviceOption ??
                                              l10n.selectServiceOption,
                                          style: TextStyle(
                                            color: _serviceOption == null
                                                ? Colors.grey[600]
                                                : Colors.black,
                                          ),
                                        ),
                                        Icon(Icons.arrow_drop_down,
                                            color: Colors.grey[600]),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            if (serviceOptionsLoading)
                              const Positioned.fill(
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2.0),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              FocusManager.instance.primaryFocus?.unfocus();

                              if (_formKey.currentState!.validate()) {
                                _estimateFee();
                              }
                            },
                            child: Text(l10n.estimateFee),
                          ),
                        ),
                        transferMoneyResponse != null
                            ? Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    _buildCountrySelector(context, (value) {
                                      if (value != null) {
                                        selectedCountry = value;
                                        setState(() {});
                                        // setState required if StatefulWidget
                                      }
                                    }),
                                    const SizedBox(height: 32),
                                    _buildExchangeRow(),
                                    SizedBox(height: 32),
                                    selectExchangeRow == ""
                                        ? _buildNextButton()
                                        : SizedBox(),
                                  ],
                                ),
                              )

                            // Column(
                            //     crossAxisAlignment: CrossAxisAlignment.start,
                            //     children: [
                            //       const SizedBox(height: 16),
                            //       Text(
                            //         'Select Service option',
                            //         style:
                            //             Theme.of(context).textTheme.titleLarge,
                            //       ),
                            //       const SizedBox(height: 8),
                            //       Card(
                            //         child: Container(
                            //           child: Column(
                            //             children: [
                            //               Row(
                            //                 children: [
                            //                   Padding(
                            //                     padding:
                            //                         const EdgeInsets.all(8.0),
                            //                     child: Container(
                            //                       width: 20,
                            //                       height: 20,
                            //                       decoration: BoxDecoration(
                            //                           border: Border.all(
                            //                               color:
                            //                                   Colors.blueAccent,
                            //                               width: 2),
                            //                           borderRadius:
                            //                               BorderRadius.circular(
                            //                                   60)),
                            //                       child: Padding(
                            //                         padding:
                            //                             const EdgeInsets.all(
                            //                                 2.0),
                            //                         child: Container(
                            //                           width: 20,
                            //                           height: 20,
                            //                           decoration: BoxDecoration(
                            //                               color:
                            //                                   Colors.blueAccent,
                            //                               borderRadius:
                            //                                   BorderRadius
                            //                                       .circular(
                            //                                           60)),
                            //                         ),
                            //                       ),
                            //                     ),
                            //                   ),
                            //                   Text(
                            //                     transferMoneyResponse
                            //                             ?.networkName ??
                            //                         "",
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleMedium,
                            //                   ),
                            //                 ],
                            //               ),
                            //               Row(
                            //                 children: [
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     'Send Amount: ',
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleMedium,
                            //                   ),
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     transferMoneyResponse?.htmlData
                            //                             ?.sendAmount ??
                            //                         "",
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleSmall,
                            //                   ),
                            //                 ],
                            //               ),
                            //               Row(
                            //                 children: [
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     'FX Rate: ',
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleMedium,
                            //                   ),
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     transferMoneyResponse
                            //                             ?.htmlData?.fXRate ??
                            //                         "",
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleSmall,
                            //                   ),
                            //                 ],
                            //               ),
                            //               Row(
                            //                 children: [
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     'Receipt Amount: ',
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleMedium,
                            //                   ),
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     transferMoneyResponse?.htmlData
                            //                             ?.recieptAmount ??
                            //                         "",
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleSmall,
                            //                   ),
                            //                 ],
                            //               ),
                            //               Row(
                            //                 children: [
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     'Fees: ',
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleMedium,
                            //                   ),
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     transferMoneyResponse
                            //                             ?.htmlData?.fees ??
                            //                         "",
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleSmall,
                            //                   ),
                            //                 ],
                            //               ),
                            //               Row(
                            //                 children: [
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     'Total collect: ',
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleMedium,
                            //                   ),
                            //                   const SizedBox(width: 8),
                            //                   Text(
                            //                     transferMoneyResponse?.htmlData
                            //                             ?.totalCollect ??
                            //                         "",
                            //                     style: Theme.of(context)
                            //                         .textTheme
                            //                         .titleSmall,
                            //                   ),
                            //                 ],
                            //               ),
                            //               const SizedBox(height: 10),
                            //             ],
                            //           ),
                            //         ),
                            //       )
                            : SizedBox(),
                        if (transferMoneyResponse != null &&
                            selectExchangeRow != "") ...[
                          const SizedBox(height: 16),
                          if (!(transferMoneyResponse!.beneficiary?.length ==
                              0))
                            Text(
                              l10n.selectABeneficiary,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          const SizedBox(height: 8),
                          if ((transferMoneyResponse!.beneficiary?.length == 0))
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                onPressed: () async {
                                  Navigator.of(context)
                                      .push(MaterialPageRoute(
                                          builder: (_) => AddBeneficiaryPage(
                                                screen: "money tranfer",
                                              )))
                                      .then((value) {
                                    _estimateFee();
                                  });
                                  // push(
                                  //     context,
                                  //     AddBeneficiaryPage(
                                  //       screen: "money tranfer",
                                  //     ));
                                },
                                style: theme.priBtnStyle.copyWith(
                                    backgroundColor: WidgetStatePropertyAll(
                                        Colors.grey.shade400)),
                                child: Text(
                                  l10n.addBeneficiaries,
                                  style: theme.mediumTxt
                                      .copyWith(color: Colors.black),
                                ),
                              ),
                            )
                          // Center(
                          //   child: Column(
                          //     children: [
                          //       Image.asset(
                          //         'assets/images/no_data.png',
                          //         height: 120,
                          //       ),
                          //       const SizedBox(height: 8),
                          //       const Text('No beneficiaries found'),
                          //     ],
                          //   ),
                          // )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  transferMoneyResponse?.beneficiary?.length,
                              itemBuilder: (context, index) {
                                final beneficiary =
                                    transferMoneyResponse?.beneficiary?[index];
                                return Card(
                                  child: ListTile(
                                    title: Text(
                                        '${beneficiary?.firstName} ${beneficiary?.lastName}'),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            '${l10n.phone}: ${beneficiary?.phone}'),
                                      ],
                                    ),
                                    trailing: Radio<String>(
                                      value: beneficiary?.id.toString() ?? "",
                                      groupValue: selectedBeneficiaryId,
                                      onChanged: (String? value) {
                                        setState(() {
                                          selectedBeneficiaryId = value;
                                          selectedbeneficiary =
                                              transferMoneyResponse?.beneficiary
                                                  ?.firstWhere((c) => (c.id ==
                                                      int.parse(
                                                          selectedBeneficiaryId ??
                                                              "")));
                                          if (value != null) {
                                            // Auto-fill form fields
                                            _firstNameController.text =
                                                beneficiary?.firstName ?? "";
                                            _lastNameController.text =
                                                beneficiary?.lastName ?? "";
                                            _phoneController.text =
                                                beneficiary?.phone ?? "";
                                            _emailController.text =
                                                beneficiary?.beneficiaryEmail ??
                                                    "";
                                            relationship =
                                                beneficiary?.relationship;
                                            transactionPurpose =
                                                beneficiary?.reason;
                                            // Set dynamic controllers from selectedbeneficiary
                                            final jsonMap =
                                                selectedbeneficiary?.toJson() ??
                                                    {};
                                            jsonMap.forEach((key, value) {
                                              if (_dynamicControllers
                                                      .containsKey(key) &&
                                                  value != null) {
                                                _dynamicControllers[key]!.text =
                                                    value.toString();
                                              }
                                              // Set dropdown values if key matches a dropdown field
                                              if (transferMoneyResponse !=
                                                  null) {
                                                final isDropdownField =
                                                    transferMoneyResponse!
                                                        .bankData.fields
                                                        .any((f) =>
                                                            f.fieldName ==
                                                                key &&
                                                            f.validations.any((v) =>
                                                                v.inputType
                                                                    .toLowerCase() ==
                                                                'select'));
                                                if (isDropdownField &&
                                                    value != null) {
                                                  _dropdownValues[key] =
                                                      value.toString();
                                                }
                                              }
                                            });
                                          }
                                        });
                                      },
                                    ),
                                    onTap: () {
                                      setState(() {
                                        selectedBeneficiaryId =
                                            beneficiary?.id.toString();

                                        selectedbeneficiary =
                                            transferMoneyResponse?.beneficiary
                                                ?.firstWhere((c) => (c.id ==
                                                    int.parse(
                                                        selectedBeneficiaryId ??
                                                            "")));

                                        // Auto-fill form fields
                                        _firstNameController.text =
                                            beneficiary?.firstName ?? "";
                                        _lastNameController.text =
                                            beneficiary?.lastName ?? "";
                                        _phoneController.text =
                                            beneficiary?.phone ?? "";
                                        _emailController.text =
                                            beneficiary?.beneficiaryEmail ?? "";
                                        relationship =
                                            beneficiary?.relationship;
                                        transactionPurpose =
                                            beneficiary?.reason;
                                        // Set dynamic controllers from selectedbeneficiary
                                        final jsonMap =
                                            selectedbeneficiary?.toJson() ?? {};
                                        jsonMap.forEach((key, value) {
                                          if (_dynamicControllers
                                                  .containsKey(key) &&
                                              value != null) {
                                            _dynamicControllers[key]!.text =
                                                value.toString();
                                          }
                                          // Set dropdown values if key matches a dropdown field
                                          if (transferMoneyResponse != null) {
                                            final isDropdownField =
                                                transferMoneyResponse!
                                                    .bankData.fields
                                                    .any((f) =>
                                                        f.fieldName == key &&
                                                        f.validations.any((v) =>
                                                            v.inputType
                                                                .toLowerCase() ==
                                                            'select'));
                                            if (isDropdownField &&
                                                value != null) {
                                              _dropdownValues[key] =
                                                  value.toString();
                                            }
                                          }
                                        });
                                      });
                                    },
                                  ),
                                );
                              },
                            ),
                          // const SizedBox(height: 16),
                          if (!(transferMoneyResponse!.beneficiary?.length ==
                                  0) &&
                              selectedbeneficiary != null)
                            Column(
                              children: [
                                // const Divider(),
                                // Text(
                                //   'Beneficiary Details',
                                //   style: Theme.of(context).textTheme.titleLarge,
                                // ),
                                // const SizedBox(height: 16),
                                // TextFormField(
                                //   controller: _firstNameController,
                                //   decoration: theme.formDeco.copyWith(
                                //     labelText: 'First Name *',
                                //     filled: true,
                                //     fillColor: Colors.grey.withOpacity(.3),
                                //     prefixIcon: const Icon(Icons.person),
                                //   ),
                                //   readOnly: true,
                                //   validator: (value) => value?.isEmpty ?? true
                                //       ? 'Required'
                                //       : null,
                                //   onChanged: (value) => setState(() {}),
                                // ),
                                // const SizedBox(height: 16),
                                // TextFormField(
                                //   controller: _lastNameController,
                                //   readOnly: true,
                                //   decoration: theme.formDeco.copyWith(
                                //     labelText: 'Last Name *',
                                //     filled: true,
                                //     fillColor: Colors.grey.withOpacity(.3),
                                //     prefixIcon: const Icon(Icons.person),
                                //   ),
                                //   validator: (value) => value?.isEmpty ?? true
                                //       ? 'Required'
                                //       : null,
                                //   onChanged: (value) => setState(() {}),
                                // ),
                                // const SizedBox(height: 16),
                                // TextFormField(
                                //   controller: _emailController,
                                //   readOnly: true,
                                //   decoration: theme.formDeco.copyWith(
                                //     labelText: 'Email',
                                //     filled: true,
                                //     fillColor: Colors.grey.withOpacity(.3),
                                //     prefixIcon: const Icon(Icons.email),
                                //   ),
                                //   keyboardType: TextInputType.emailAddress,
                                // ),
                                // const SizedBox(height: 16),
                                // TextFormField(
                                //   controller: _phoneController,
                                //   readOnly: true,
                                //   decoration: theme.formDeco.copyWith(
                                //     labelText: 'Phone *',
                                //     filled: true,
                                //     fillColor: Colors.grey.withOpacity(.3),
                                //     prefixIcon: const Icon(Icons.phone),
                                //   ),
                                //   keyboardType: TextInputType.phone,
                                //   validator: (value) => value?.isEmpty ?? true
                                //       ? 'Required'
                                //       : null,
                                // ),
                                // const SizedBox(height: 16),
                                // DropdownButtonFormField<String>(
                                //   decoration: theme.formDeco.copyWith(
                                //     labelText: 'Relationship *',
                                //     filled: true,
                                //     fillColor: Colors.grey.withOpacity(.3),
                                //   ),
                                //   items: purposeReasonModel!.relation.entries
                                //       .map((relation) =>
                                //           DropdownMenuItem<String>(
                                //             value: relation.key,
                                //             child: Text(relation.value),
                                //           ))
                                //       .toList(),
                                //   validator: (value) =>
                                //       value == null ? 'Required' : null,
                                //   onChanged: (value) => setState(() {
                                //     relationship = value;
                                //   }),
                                // ),
                                // const SizedBox(height: 16),
                                // SizedBox(
                                //   width: MediaQuery.of(context).size.width,
                                //   child: DropdownButtonFormField<String>(
                                //     decoration: theme.formDeco.copyWith(
                                //       labelText: 'Purpose of Transaction *',
                                //       filled: true,
                                //       fillColor: Colors.grey.withOpacity(.3),
                                //     ),
                                //     isExpanded: true,
                                //     items: purposeReasonModel!.reasons.entries
                                //         .map((reason) =>
                                //             DropdownMenuItem<String>(
                                //               value: reason.key,
                                //               child: Text(
                                //                 reason.value,
                                //                 overflow: TextOverflow.ellipsis,
                                //                 maxLines: 1,
                                //               ),
                                //             ))
                                //         .toList(),
                                //     validator: (value) =>
                                //         value == null ? 'Required' : null,
                                //     onChanged: (value) => setState(() {
                                //       transactionPurpose = value;
                                //     }),
                                //   ),
                                // ),
                                // const SizedBox(height: 16),
                                // DropdownButtonFormField<String>(
                                //   decoration: theme.formDeco.copyWith(
                                //     labelText: 'Payment Type *',
                                //     filled: true,
                                //     fillColor: Colors.grey.withOpacity(.3),
                                //   ),
                                //   items: transferMoneyResponse!
                                //       .paymentType.entries
                                //       .map((relation) =>
                                //           DropdownMenuItem<String>(
                                //             value: relation.key,
                                //             child: Text(relation.value),
                                //           ))
                                //       .toList(),
                                //   validator: (value) =>
                                //       value == null ? 'Required' : null,
                                //   onChanged: (value) => setState(() {
                                //     selectedPaymentType = value;
                                //   }),
                                // ),
                                // const SizedBox(height: 24),
                                // REVIEW CARD
                                Card(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(l10n.reviewTransaction,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge),
                                        const SizedBox(height: 8),
                                        _reviewRow(l10n.amount,
                                            _amountController.text),
                                        _reviewRow(l10n.fee,
                                            transferMoneyResponse?.fee ?? ''),
                                        _reviewRow(
                                            l10n.receiptAmount,
                                            transferMoneyResponse
                                                    ?.htmlData?.recieptAmount ??
                                                ''),
                                        _reviewRow(
                                            l10n.total,
                                            transferMoneyResponse
                                                    ?.htmlData?.totalCollect ??
                                                ''),
                                        _reviewRow(l10n.beneficiaryName,
                                            '${_firstNameController.text} ${_lastNameController.text}'),
                                        _reviewRow(
                                            l10n.phone, _phoneController.text),
                                        _reviewRow(
                                            l10n.email, _emailController.text),
                                        _reviewRow(l10n.relationship,
                                            relationship ?? ''),
                                        // Add dynamic beneficiary fields
                                        if (transferMoneyResponse != null &&
                                            selectedbeneficiary != null) ...[
                                          ...transferMoneyResponse!
                                              .bankData.fields
                                              .where((field) => ![
                                                    'amount',
                                                    'firstname',
                                                    'first_name',
                                                    'lastname',
                                                    'last_name',
                                                    'email',
                                                    'phone',
                                                    'relationship',
                                                    'purpose',
                                                    'payment_type',
                                                    'name',
                                                    'country',
                                                    'transfer_reason'
                                                  ].contains(field.fieldName
                                                      .toLowerCase()))
                                              .map((field) {
                                            final rawValue =
                                                selectedbeneficiary!.toJson()[
                                                        field.fieldName] ??
                                                    '';
                                            displayValue =
                                                _getDisplayValueForField(
                                                    field.fieldName,
                                                    rawValue.toString());

                                            _dropdownValues[field.fieldName] =
                                                displayValue ?? "";
                                            return _reviewRow(field.fieldName,
                                                displayValue ?? "");
                                          }).toList(),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 24),
                          if (!(transferMoneyResponse!.beneficiary?.length ==
                                  0) &&
                              selectedbeneficiary != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton(
                                  onPressed:
                                      isSubmitting ? null : _validateAndSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                  child: Text(
                                    isSubmitting
                                        ? l10n.processing
                                        : l10n.submitTransfer,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 15),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  String selectedCountry = "";
  Countries? entry;
  Widget _buildCountrySelector(
      BuildContext context, void Function(String?) onChanged) {
    selectedCountry = _destinationCountry?.name ?? "";
    var country = fromCountries.firstWhere((c) => c.name == selectedCountry);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCountry,
          isExpanded: true,
          icon: const Icon(
            Icons.arrow_drop_down,
          ),
          onChanged: null,
          hint: Row(
            children: [
              Text(country.emoji ?? "",
                  style: const TextStyle(fontSize: 24, color: Colors.black)),
              const SizedBox(width: 5),
              Expanded(
                  child: Text(country.name ?? "",
                      maxLines: 2,
                      style: const TextStyle(
                          fontSize: 14,
                          overflow: TextOverflow.clip,
                          color: Colors.black))),
              const SizedBox(width: 5),
              Text(
                  "€1.00 = ${country.iso3} ${country.currency?.length == 0 ? "" : country.currency?.first.destinationAmount}",
                  style: const TextStyle(fontSize: 14, color: Colors.black)),
            ],
          ),
          items: [],

          // items: fromCountries.map((entry) {
          //   return DropdownMenuItem(
          //     value: entry.name,
          //     child: Row(
          //       children: [
          //         Text(entry.emoji ?? "", style: const TextStyle(fontSize: 24)),
          //         const SizedBox(width: 5),
          //         Text(entry.name ?? "",
          //             maxLines: 2,
          //             style: const TextStyle(
          //                 fontSize: 14,
          //                 overflow: TextOverflow.clip,
          //                 color: Colors.black)),
          //         const SizedBox(width: 5),
          //         Text(
          //             "€1.00 = ${entry.iso3} ${entry.currency?.length == 0 ? "" : entry.currency?.first.destinationAmount}",
          //             style: const TextStyle(fontSize: 14, color: Colors.grey)),
          //       ],
          //     ),
          //   );
          // }).toList(),
          // onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildExchangeRow() {
    var selectedCountry1 =
        fromCountries.firstWhere((c) => c.name == selectedCountry);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildCurrencyBox("🇪🇺", "EUR", _amountController.text),
        const Icon(Icons.compare_arrows, size: 28),
        _buildCurrencyBox(
            selectedCountry1.emoji ?? "",
            selectedCountry1.iso3 ?? "",
            _amountController.text == ""
                ? ""
                : (int.parse(_amountController.text) *
                        selectedCountry1.currency?.first.destinationAmount)
                    .toString()),
      ],
    );
  }

  Widget _buildCurrencyBox(String flag, String code, String amount) {
    return Column(
      children: [
        Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(code,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          amount,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        onPressed: () {
          selectExchangeRow = "select";
          setState(() {});
        },
        child: Text(l10n.next, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}

Widget _reviewRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label + ':', style: const TextStyle(fontWeight: FontWeight.w500)),
        Flexible(child: Text(value, textAlign: TextAlign.right)),
      ],
    ),
  );
}
