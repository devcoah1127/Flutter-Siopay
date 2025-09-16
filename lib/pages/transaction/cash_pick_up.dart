import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:dart_countries/dart_countries.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/models/enums/beneficiaries_action.dart';
import 'package:siopay/models/transfer_settings.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/beneficiaries/beneficiaries_page.dart';
import 'package:siopay/res/assets.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';

class CashPickupTab extends StatefulWidget {
  const CashPickupTab({super.key, required this.settings});
  final TransferSettings settings;

  @override
  State<CashPickupTab> createState() => _CashPickupTabState();
}

class _CashPickupTabState extends State<CashPickupTab> {
  late TransferSettings _settings;
  NetworkResult countriesResult = NetworkResult.loading('');

  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  var beneficiaryController = TextEditingController();
  var amountController = TextEditingController();
  var amountNotifier = ValueNotifier<double>(0.00);
  var valueController = TextEditingController();

  var paymentMethod;
  var _methods = [];

  Beneficiary? selectedBeneficiary;
  BankAccount? destination;
  PayoutChannel? pickupChannel;
  String? transferReason;

  Country? _receivingCountry;
  Country? _sendingCountry;

  String? gender;
  String? relationship;

  @override
  void initState() {
    super.initState();

    _settings = widget.settings;

    _receivingCountry = countries.firstWhere(
        (e) => e.isoCode.name == _settings.destinationCountry.isoCode.name);
    _sendingCountry = countries.firstWhere((e) => e.isoCode.name == 'IT');
    _methods = [
      {
        'id': 0,
        'label': 'Debit/Credit Card',
        'suffix': Row(
          children: [
            Image.asset(
              Assets.iconVisa,
              width: 50.h,
              height: 50.h,
              fit: BoxFit.contain,
            ),
            Gap(5.w),
            Image.asset(
              Assets.iconMastercard,
              width: 50.h,
              height: 50.h,
              fit: BoxFit.contain,
            ),
          ],
        )
      },
      if (Platform.isAndroid)
        {
          'id': 1,
          'label': 'Google Pay',
          'suffix': Row(
            children: [
              Image.asset(
                Assets.iconGPay,
                width: 50.h,
                height: 50.h,
                fit: BoxFit.contain,
              ),
            ],
          )
        },
      if (Platform.isIOS)
        {
          'id': 1,
          'label': 'Apple Pay',
          'suffix': Row(
            children: [
              Image.asset(
                Assets.iconApplePay,
                width: 50.h,
                height: 50.h,
                fit: BoxFit.contain,
              ),
            ],
          )
        },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Form(
        key: _formKey,
        autovalidateMode: validationMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(30.h),

            /// BENEFICIARY
            const FormLabel(label: 'Beneficiary'),
            InkWell(
              onTap: () async {
                var res = await pushWait(
                    context,
                    const BeneficiariesPage(
                      action: BeneficiariesAction.pickBank,
                    ));

                if (res is List) {
                  selectedBeneficiary = res[0];
                  destination = res[1];

                  beneficiaryController.text =
                      "${selectedBeneficiary!.firstName} ${selectedBeneficiary!.lastName}";

                  setState(() {});
                }
              },
              child: TextFormField(
                controller: beneficiaryController,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                enableSuggestions: true,
                enabled: false,
                style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                decoration: theme.formDeco.copyWith(
                    hintText: 'Select Receiver/Beneficiary Account',
                    suffixIcon: Icon(
                      selectedBeneficiary == null ? Icons.search : Icons.close,
                      color: Colors.black,
                    )),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Select Receiver';
                  }

                  return null;
                },
              ),
            ),
            if (destination != null)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(.3),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.all(12.r),
                margin: EdgeInsets.only(top: 16.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 100.w,
                                child: Text(
                                  'Account Name: ',
                                  style: theme.regularTxt,
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              Gap(10.w),
                              Expanded(
                                child: AutoSizeText(
                                  destination!.accountHolderName ?? "",
                                  style:
                                      theme.mediumTxt.copyWith(fontSize: 15.sp),
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                          Gap(5.h),
                          Row(
                            children: [
                              SizedBox(
                                width: 100.w,
                                child: Text(
                                  'Bank Name: ',
                                  style: theme.regularTxt,
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              Gap(10.w),
                              Expanded(
                                child: AutoSizeText(destination!.bankName ?? "",
                                    style: theme.mediumTxt
                                        .copyWith(fontSize: 15.sp),
                                    maxLines: 1),
                              ),
                            ],
                          ),
                          Gap(5.h),
                          Row(
                            children: [
                              SizedBox(
                                width: 100.w,
                                child: Text(
                                  'Account No_: ',
                                  style: theme.regularTxt,
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              Gap(10.w),
                              Text(
                                destination!.accountNumber ?? "",
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 15.sp),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            Gap(30.h),

            ///CHANNEL
            const FormLabel(label: 'Pickup Channel'),
            DropdownButtonFormField(
              decoration:
                  theme.formDeco.copyWith(hintText: 'Select Pickup Channel'),
              value: pickupChannel,
              items: _settings.pickupChannels
                  .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(
                          '${e.name} - (${_receivingCountry!.currencyCode} ${Utils.formatCurrency(e.exRate)})',
                          style: theme.mediumTxt.copyWith(fontSize: 16.sp))))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  pickupChannel = v;
                });
              },
              validator: (v) {
                if (v == null) {
                  return 'Select Payment Channel';
                }

                return null;
              },
            ),

            ///AMOUNT & RATES
            if (pickupChannel != null)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(.05),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.all(12.r),
                margin: EdgeInsets.only(top: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        padding: EdgeInsets.all(12.r),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Exchange Rate:',
                              style: theme.regularTxt,
                            ),
                            Gap(5.w),
                            Text(
                              '${_sendingCountry!.currencyCode} 1 = '
                              '${_receivingCountry!.currencyCode} ${pickupChannel!.exRate}',
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                            )
                          ],
                        ),
                      ),
                    ),
                    Gap(25.h),

                    ///AMOUNT
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FormLabel(label: 'Amount'),
                              TextFormField(
                                controller: amountController,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                enableSuggestions: true,
                                style:
                                    theme.mediumTxt.copyWith(fontSize: 16.sp),
                                decoration: theme.formDeco.copyWith(
                                    //fillColor: Colors.grey.shade300,
                                    prefixIcon: IconButton(
                                      onPressed: () {},
                                      icon: Text(
                                        _sendingCountry!.currencyCode,
                                        style: theme.semiBoldTxt,
                                      ),
                                    ),
                                    hintText: 'Enter amount'),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Enter amount';
                                  }

                                  try {
                                    double.parse(val);
                                  } catch (_) {
                                    return 'Invalid amount';
                                  }

                                  return null;
                                },
                                onChanged: (v) {
                                  try {
                                    double d = double.parse(v);

                                    amountNotifier.value = d;
                                  } catch (_) {}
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
                              const FormLabel(label: 'Value'),
                              ValueListenableBuilder(
                                valueListenable: amountNotifier,
                                builder: (_, amt, __) => TextFormField(
                                  controller: TextEditingController(
                                      text: Utils.formatCurrency(
                                          pickupChannel!.exRate * amt)),
                                  keyboardType: TextInputType.name,
                                  textInputAction: TextInputAction.next,
                                  enableSuggestions: true,
                                  enabled: false,
                                  style:
                                      theme.mediumTxt.copyWith(fontSize: 16.sp),
                                  decoration: theme.formDeco.copyWith(
                                      fillColor: Colors.white,
                                      prefixIcon: IconButton(
                                        onPressed: () {},
                                        icon: Text(
                                          _receivingCountry!.currencyCode,
                                          style: theme.semiBoldTxt,
                                        ),
                                      ),
                                      hintText: '0.00'),
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Fee: ${_sendingCountry!.currencyCode} 1',
                          style: theme.boldTxt.copyWith(fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Gap(30.h),

            ///PAYMENT METHOD
            const FormLabel(label: 'Payment Method'),
            DropdownButtonFormField(
              isExpanded: true,
              decoration:
                  theme.formDeco.copyWith(hintText: 'Select Payment Method'),
              //value: paymentMethod,
              items: _methods
                  .map((e) => DropdownMenuItem(
                      value: e['label'],
                      child: Row(
                        children: [
                          Text(e['label'],
                              style: theme.mediumTxt.copyWith(fontSize: 16.sp)),
                          const Spacer(),
                          e['suffix']
                        ],
                      )))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  paymentMethod = _methods.firstWhere((e) => e['label'] == v);
                });
              },
            ),
            Gap(30.h),

            ///REASON
            const FormLabel(label: 'Reason'),
            DropdownButtonFormField(
              decoration: theme.formDeco
                  .copyWith(hintText: 'Enter reason for transfer'),
              value: transferReason,
              items: transferService.transferReasons
                  .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e,
                          style: theme.mediumTxt.copyWith(fontSize: 16.sp))))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  transferReason = v;
                });
              },
            ),
            Gap(30.h),

            ValueListenableBuilder(
              valueListenable: amountNotifier,
              builder: (_, a, __) {
                if (a > 0) {
                  return TextButton(
                    onPressed: () {},
                    style: theme.priBtnStyle,
                    child: SizedBox(
                      width: double.infinity,
                      height: theme.kBtnHeight,
                      child: Center(
                        child: Text(
                          'Pay ${_sendingCountry!.currencyCode} ${double.parse(amountNotifier.value.toString()) + 1}',
                          style: theme.boldTxt.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  );
                }

                return TextButton(
                  onPressed: () {
                    Utils.toast(msg: 'Not yet implemented');
                  },
                  style: theme.priBtnStyle.copyWith(
                      backgroundColor:
                          const WidgetStatePropertyAll(Colors.grey)),
                  child: SizedBox(
                    width: double.infinity,
                    height: theme.kBtnHeight,
                    child: Center(
                      child: Text(
                        'Pay',
                        style: theme.boldTxt.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                );
              },
            ),
            Gap(50.h)
          ],
        ),
      ),
    );
  }
}
