import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:dart_countries/dart_countries.dart';
import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/transaction/bank_transfer_page.dart';
import 'package:siopay/pages/transaction/cash_pick_up.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/models/country.dart' as c;
import 'package:siopay/l10n/app_localizations.dart';

class SendPage extends StatefulWidget {
  const SendPage({super.key});

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  late Size _size;
  NetworkResult countriesResult = NetworkResult.loading('');
  NetworkResult settingsResult = NetworkResult.loading('');

  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  final countryController = TextEditingController();

  List<c.Country> _countries = [];
  c.Country? receivingCountry;

  int transferType = 0;

  @override
  void initState() {
    super.initState();

    _getCountries();
  }

  _getCountries() async {
    setState(() {
      countriesResult = NetworkResult.loading('');
    });

    countriesResult = await transferService.getRecCountries();

    if (countriesResult is SuccessState) {
      _countries = (countriesResult as SuccessState).value;
    }

    setState(() {});
  }

  _getTransferSettings() async {
    setState(() {
      settingsResult = NetworkResult.loading('');
    });

    NetworkResult result = await transferService.getTransferSettings(
      countries
          .firstWhere((e) => e.isoCode.name == userService.userDetails.country)
          .name,
      countries
          .firstWhere((e) => e.isoCode.name == receivingCountry!.code)
          .name,
    );

    setState(() {
      settingsResult = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(_size.width, 65.h),
        child: MAppBar(
          title: l10n.transferMoney,
          leading: InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Icon(
              Icons.arrow_back,
              color: Colors.black,
              size: 25.r,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                _clear();
              },
              icon: Icon(
                Icons.clear_all_rounded,
                color: Colors.black,
                size: 25.r,
              ),
            )
          ],
        ),
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (countriesResult is LoadingState) {
      return SizedBox(
        width: _size.width,
        height: _size.height,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (countriesResult is ErrorState) {
      return SizedBox(
        width: _size.width,
        height: _size.height,
        child: Center(
          child: LoadingError2(
            callback: _getCountries,
            msg: (countriesResult as ErrorState).msg,
          ),
        ),
      );
    }

    return SizedBox(
      width: _size.width,
      height: _size.height,
      child: SingleChildScrollView(
        padding: theme.screenPadding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ///RECEIVING COUNTRY
              FormLabel(label: l10n.transferTo),
              Container(
                decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(.3),
                    borderRadius: BorderRadius.circular(16.r)),
                child: Row(
                  children: [
                    if (receivingCountry != null)
                      Padding(
                        padding: EdgeInsets.only(left: 15.w),
                        child: Flag.fromString(
                          receivingCountry!.code,
                          width: 25.r,
                          height: 25.r,
                        ),
                      ),
                    if (receivingCountry != null) Gap(10.w),
                    Expanded(
                      child: CustomDropdown.search(
                        hintText: l10n.receivingCountry,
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
                        controller: countryController,
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                        errorBorderSide: const BorderSide(color: Colors.red),
                        fillColor: receivingCountry == null
                            ? Colors.grey.withOpacity(.3)
                            : Colors.transparent,
                        onChanged: (val) {
                          setState(() {
                            receivingCountry =
                                _countries.firstWhere((e) => val == e.name);
                          });
                          _getTransferSettings();
                        },
                        selectedStyle: theme.mediumTxt,
                      ),
                    ),
                  ],
                ),
              ),
              Gap(30.w),

              FormLabel(label: l10n.transferType),
              Container(
                width: double.infinity,
                height: 50.h,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    color: Colors.grey.withOpacity(.3)),
                padding: EdgeInsets.all(8.r),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          if (receivingCountry == null) {
                            Utils.toast(msg: l10n.selectReceivingCountryFirst);
                            return;
                          }
                          setState(() {
                            transferType = 0;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              color: transferType == 0
                                  ? theme.primaryColor
                                  : Colors.transparent),
                          child: Center(
                            child: AutoSizeText(
                              l10n.bankTransfer,
                              style: theme.mediumTxt.copyWith(
                                  color: transferType == 0
                                      ? Colors.white
                                      : Colors.black),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          if (receivingCountry == null) {
                            Utils.toast(msg: l10n.selectReceivingCountryFirst);
                            return;
                          }
                          setState(() {
                            transferType = 1;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              color: transferType == 1
                                  ? theme.primaryColor
                                  : Colors.transparent),
                          child: Center(
                            child: AutoSizeText(
                              l10n.cashPickup,
                              style: theme.mediumTxt.copyWith(
                                  color: transferType == 1
                                      ? Colors.white
                                      : Colors.black),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            transferType = 2;
                          });
                          Utils.toast(msg: l10n.notYetImplemented);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              color: transferType == 2
                                  ? theme.primaryColor
                                  : Colors.transparent),
                          child: Center(
                            child: AutoSizeText(
                              l10n.airtimeTopup,
                              style: theme.mediumTxt.copyWith(
                                  color: transferType == 2
                                      ? Colors.white
                                      : Colors.black),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _form(context)
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    if (receivingCountry == null) {
      return Container();
    }

    if (settingsResult is LoadingState) {
      return SizedBox(
        width: _size.width,
        height: 200.h,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (settingsResult is ErrorState) {
      return SizedBox.expand(
        child: Center(
          child: LoadingError2(
            callback: _getCountries,
            msg: (countriesResult as ErrorState).msg,
          ),
        ),
      );
    }

    if (transferType == 0) {
      return BankTransferForm(settings: (settingsResult as SuccessState).value);
    } else if (transferType == 1) {
      return CashPickupTab(settings: (settingsResult as SuccessState).value);
    }

    return Container();
  }

  _clear() {
    _formKey.currentState!.reset();
    settingsResult = NetworkResult.loading('');

    setState(() {});
  }
}
