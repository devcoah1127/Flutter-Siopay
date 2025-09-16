import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/service_product_model.dart';
import 'package:siopay/models/transaction_top_up_model.dart';
import '../../../models/check_phone_response_model.dart';
import '../../../models/service_model.dart';
import '../../../models/single_service_model.dart';
import '../../../network/network_result.dart';
import 'package:siopay/l10n/app_localizations.dart';

class ServiceDetailsPage extends StatefulWidget {
  const ServiceDetailsPage({super.key, this.service});
  final ServiceModel? service;

  @override
  State<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  final phoneController = TextEditingController();
  final amountController = TextEditingController();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode amountFocus = FocusNode();

  ServiceCountryUrl? selectedCountry;
  SingleServiceModel? singleServiceModel;
  bool isLoading = true;
  bool isSubmitting = false;
  bool phoneCheckInProgress = false;
  bool productLoading = false;
  bool amountRateLoading = false;
  String? selectedTypeId;
  CheckPhoneModel? checkPhoneModel;
  double? conversionRate;
  String? currencyCode;
  ProductResponse? productResponse;
  Products? selectedProduct;

  @override
  void initState() {
    super.initState();
    fetchService();
    // phoneController.text = "01812598624";
    // phoneController.text = "34660099515";
    // phoneController.text = "03177504541";

    phoneFocus.addListener(() {
      if (!phoneFocus.hasFocus && phoneController.text.isNotEmpty) {
        if (_isReloadlyCountry) {
          _checkPhone();
        } else if (!_isReloadlyCountry && selectedTypeId != null) {
          _fetchTopUpProducts();
        }
      }
    });

    amountFocus.addListener(() {
      if (!amountFocus.hasFocus &&
          amountController.text.isNotEmpty &&
          _isReloadlyCountry) {
        _checkConversionRate();
      }
    });
  }

  bool get _isReloadlyCountry {
    if (selectedCountry == null) return false;
    return selectedCountry?.serviceCountryUrl.contains("reloadly") ?? false;
  }

  Future<void> fetchService() async {
    isLoading = true;
    checkPhoneModel = null;
    if (mounted) setState(() {});

    final result = await transferService
        .getSingleServiceDetail(widget.service!.id.toString());

    if (result is SuccessState) {
      singleServiceModel = result.value;
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _checkPhone() async {
    if (selectedCountry == null) return;
    try {
      conversionRate = null;
      currencyCode = null;
      amountController.text = "";
      checkPhoneModel = null;
      phoneCheckInProgress = true;
      productResponse = null;
      selectedProduct = null;
      selectedTypeId = null;

      if (mounted) setState(() {});

      final result = await transferService.checkPhoneNumber(
        countryId: selectedCountry!.countryId.toString(),
        mobileNo: phoneController.text.trim(),
      );

      if (result is SuccessState) {
        checkPhoneModel = result.value;
      } else {
        showAlert(context: context, msg: (result as ErrorState).msg);
      }
    } catch (e) {
      if (!mounted) return;
      showAlert(
          context: context,
          msg: AppLocalizations.of(context)!.somethingWentWrong);
    }
    phoneCheckInProgress = false;

    if (mounted) setState(() {});
  }

  Future<void> _checkConversionRate() async {
    if (checkPhoneModel == null) return;

    if (mounted) setState(() => amountRateLoading = true);
    try {
      final result = await transferService.getConversionRate(
        amountUsd: amountController.text.trim(),
        destinationCountryId:
            checkPhoneModel!.destinationCurrencyCode.toString(),
        operatorId: checkPhoneModel!.operatorId.toString(),
      );

      if (result is SuccessState) {
        conversionRate = double.tryParse(result.value['fxRate'].toString());
        currencyCode = result.value['currencyCode'].toString();
      } else {
        showAlert(context: context, msg: (result as ErrorState).msg);
      }
    } catch (e) {
      if (!mounted) return;
      showAlert(
          context: context,
          msg: AppLocalizations.of(context)!.somethingWentWrong);
    }
    if (mounted) setState(() => amountRateLoading = false);
  }

  Future<void> _fetchTopUpProducts() async {
    selectedProduct = null;
    productResponse = null;
    if (mounted) setState(() => productLoading = true);
    try {
      final result = await transferService.getTopUpProducts(
        countryId: selectedCountry!.countryId.toString(),
        type: selectedTypeId!,
        mobileNo: phoneController.text.trim(),
      );

      if (result is SuccessState) {
        productResponse = result.value;
      } else {
        showAlert(context: context, msg: (result as ErrorState).msg);
      }
    } catch (e) {
      if (!mounted) return;
      showAlert(
          context: context,
          msg: AppLocalizations.of(context)!.somethingWentWrong);
    }
    if (mounted) setState(() => productLoading = false);
  }

  bool get isFormValid {
    final isBasicValid =
        selectedCountry != null && phoneController.text.trim().isNotEmpty;

    if (_isReloadlyCountry) {
      return isBasicValid &&
          amountController.text.trim().isNotEmpty &&
          checkPhoneModel != null &&
          conversionRate != null;
    } else {
      return isBasicValid && selectedTypeId != null && selectedProduct != null;
    }
  }

  void _onSubmit() async {
    if (mounted) setState(() => isSubmitting = true);

    SimpleFontelicoProgressDialog pr = showPr(context);

    try {
      final wallet = userService.userDetails.userWallet!.walletServices!.first;

      dynamic result;

      if (_isReloadlyCountry) {
        final usd = amountController.text.trim();
        final localAmount = conversionRate!.toStringAsFixed(5);
        result = await transferService.performTopupTransaction(
          walletId: wallet.walletId.toString(),
          serviceId: widget.service?.id.toString() ?? "",
          destinationCountryId: selectedCountry!.countryId.toString(),
          mobileNo: phoneController.text.trim(),
          countryCode: selectedCountry!.country.iso2.toString(),
          operatorId: checkPhoneModel!.operatorId.toString(),
          amountUsd: usd,
          amountInLocal: localAmount,
          destinationCurrencyCode: selectedCountry!.country.currencySymbol,
        );
      } else {
        result = await transferService.performTopupTransaction(
          walletId: wallet.walletId.toString(),
          serviceId: widget.service?.id.toString() ?? "",
          mobileNo: phoneController.text.trim(),
          type: selectedTypeId,
          destinationCountryId: selectedCountry!.countryId.toString(),
          serviceSubType: singleServiceModel!.type!.toMap()[selectedTypeId!],
          productId: selectedProduct!.id.toString(),
          productRate: selectedProduct!.prices!.retail!.amount.toString(),
          isReloadly: false,
        );
      }

      pr.hide();

      if (result is SuccessState) {
        TransactionModel transaction = result.value;
        userService.userDetails.userWallet = transaction.userWallet;
        if (mounted) {
          showAlert(
              context: context,
              msg: 'Top-up successful!',
              type: ArtSweetAlertType.success);
        }
      } else {
        if (mounted) {
          showAlert(context: context, msg: (result as ErrorState).msg);
        }
      }
    } catch (e) {
      if (!mounted) return;
      pr.hide();
      showAlert(
          context: context,
          msg: AppLocalizations.of(context)!.somethingWentWrong);
    }

    if (mounted) setState(() => isSubmitting = false);
  }

  Future<T?> showSearchableDropdown<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required String Function(T) getLabel,
    String? searchHint,
  }) async {
    String searchQuery = '';

    return showDialog<T>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final filteredItems = items
                .where((item) => getLabel(item)
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()))
                .toList();

            return AlertDialog(
              title: Text(title),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: searchHint ?? 'Search...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() => searchQuery = value);
                      },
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
                            return ListTile(
                              title: Text(getLabel(item)),
                              onTap: () => Navigator.of(context).pop(item),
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
                  child: const Text('Cancel'),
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(widget.service!.name)),
      body: RefreshIndicator(
        onRefresh: fetchService,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: isLoading
              ? const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()))
              : Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16),
                            backgroundColor: Colors.grey[350],
                            alignment: Alignment.centerLeft,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            if (singleServiceModel
                                    ?.service?.serviceCountryUrls ==
                                null) return;

                            final selected =
                                await showSearchableDropdown<ServiceCountryUrl>(
                              context: context,
                              title: l10n.selectCountry,
                              searchHint: l10n.searchCountries,
                              items: singleServiceModel!
                                  .service!.serviceCountryUrls,
                              getLabel: (country) => country.country.name ?? '',
                            );
                            if (selected != null) {
                              setState(() {
                                selectedCountry = selected;
                                checkPhoneModel = null;
                                conversionRate = null;
                                productResponse = null;
                                selectedProduct = null;
                                selectedTypeId = null;
                                amountController.clear();
                                phoneCheckInProgress = false;
                                phoneController.clear();
                                productLoading = false;
                              });
                            }
                          },
                          child: Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  color: Colors.grey[700]),
                              SizedBox(width: 8.w),
                              Text(
                                selectedCountry?.country.name ??
                                    l10n.selectCountry,
                                style: theme.mediumTxt.copyWith(
                                  color: selectedCountry == null
                                      ? Colors.grey[600]
                                      : Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),

                      /// PHONE
                      TextFormField(
                        controller: phoneController,
                        focusNode: phoneFocus,
                        enabled: selectedCountry != null,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.go,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        onTapOutside: (event) =>
                            FocusScope.of(context).unfocus(),
                        style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                        decoration: theme.formDeco.copyWith(
                          labelText: l10n.phoneNumber,
                          filled: true,
                          fillColor: Colors.grey.withOpacity(.3),
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                      ),
                      if (phoneCheckInProgress)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: LinearProgressIndicator(),
                        ),
                      if ((checkPhoneModel != null) && !phoneCheckInProgress)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              ClipOval(
                                child: Container(
                                  width: 50.w,
                                  height: 50.w,
                                  color: Colors.transparent,
                                  child: Image.network(
                                    checkPhoneModel!.logoUrls.first,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                checkPhoneModel!.name,
                                style: theme.mediumTxt
                                    .copyWith(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 16.h),

                      /// AMOUNT FIELD or RELOADLY PRODUCT
                      if (_isReloadlyCountry && checkPhoneModel != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: amountController,
                              focusNode: amountFocus,
                              enabled: checkPhoneModel != null,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.go,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              onTapOutside: (event) =>
                                  FocusScope.of(context).unfocus(),
                              style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                              decoration: theme.formDeco.copyWith(
                                labelText: l10n.amount,
                                filled: true,
                                fillColor: Colors.grey.withOpacity(.3),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 10, right: 10, top: 10),
                                  child: Text(
                                    '€',
                                    textAlign: TextAlign.center,
                                    style: theme.mediumTxt.copyWith(
                                      fontSize: 18.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (amountRateLoading)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: LinearProgressIndicator(),
                              )
                            else
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  if (conversionRate != null &&
                                      _isReloadlyCountry)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Text(
                                        "${conversionRate!.toStringAsFixed(5)} $currencyCode",
                                        style: TextStyle(
                                          color: Colors.green[700],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                  else
                                    const SizedBox(width: 20),
                                  if (checkPhoneModel != null &&
                                      checkPhoneModel!.minAmount != null &&
                                      checkPhoneModel!.maxAmount != null &&
                                      !_isReloadlyCountry)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Text(
                                        "Min:${checkPhoneModel!.minAmount!.toStringAsFixed(2)} - Max:${checkPhoneModel!.maxAmount!.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          color: Colors.green[700],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      if (selectedCountry != null && !_isReloadlyCountry) ...[
                        DropdownButtonFormField<String>(
                          value: selectedTypeId,
                          hint: Text(l10n.selectType),
                          items: singleServiceModel!.type!
                              .toMap()
                              .entries
                              .map((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key, // "11"
                              child: Text(entry.value), // "Airtime"
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (mounted) setState(() => selectedTypeId = value);
                            _fetchTopUpProducts();
                          },
                          decoration: theme.formDeco.copyWith(
                            filled: true,
                            fillColor: Colors.grey.withOpacity(.3),
                            labelText: l10n.type,
                          ),
                        ),
                        if (productLoading)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: LinearProgressIndicator(),
                          )
                      ],

                      SizedBox(height: 16.h),
                      // if (!_isReloadlyCountry &&
                      //     !productLoading &&
                      //     productResponse != null)
                      //   DropdownButtonFormField<Products>(
                      //     value: selectedProduct,
                      //     hint: const Text("Select Product"),
                      //     items: productResponse!.products!.map((prod) {
                      //       return DropdownMenuItem<Products>(
                      //         value: prod,
                      //         child: Text(prod.name!),
                      //       );
                      //     }).toList(),
                      //     onChanged: (value) {
                      //       if (mounted)
                      //         setState(() => selectedProduct = value);
                      //     },
                      //     decoration: theme.formDeco.copyWith(
                      //       filled: true,
                      //       fillColor: Colors.grey.withOpacity(.3),
                      //       labelText: 'Product',
                      //     ),
                      //   ),

                      if (!_isReloadlyCountry &&
                          !productLoading &&
                          productResponse != null &&
                          productResponse?.products != null)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                              backgroundColor: Colors.grey.shade300,
                              alignment: Alignment.centerLeft,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              if (productResponse?.products == null) return;

                              final selected =
                                  await showSearchableDropdown<Products>(
                                context: context,
                                title: l10n.selectProduct,
                                searchHint: l10n.searchProducts,
                                items: productResponse!.products!,
                                getLabel: (product) =>
                                    '${product.name} - ${product.prices?.retail?.amount ?? ''} ${product.prices?.retail?.unit ?? ''}',
                              );
                              if (selected != null) {
                                setState(() {
                                  selectedProduct = selected;
                                });
                              }
                            },
                            child: Row(
                              children: [
                                Icon(Icons.shopping_cart_outlined,
                                    color: Colors.grey[700]),
                                SizedBox(width: 8.w),
                                Text(
                                  selectedProduct != null
                                      ? '${selectedProduct!.name} - ${selectedProduct!.prices?.retail?.amount ?? ''} ${selectedProduct!.prices?.retail?.unit ?? ''}'
                                      : l10n.selectProduct,
                                  style: theme.mediumTxt.copyWith(
                                    color: selectedProduct == null
                                        ? Colors.grey[600]
                                        : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      SizedBox(height: 32.h),

                      /// SUBMIT BUTTON
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              isFormValid && !isSubmitting ? _onSubmit : null,
                          style: theme.priBtnStyle,
                          child: isSubmitting
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.0,
                                  ),
                                )
                              : Text(
                                  _isReloadlyCountry ? l10n.topUp : l10n.submit,
                                  style: theme.semiBoldTxt.copyWith(
                                    fontSize: 18.sp,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
