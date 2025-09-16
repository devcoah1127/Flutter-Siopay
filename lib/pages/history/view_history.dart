import 'dart:io';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:dart_countries/dart_countries.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/enums/transaction_status.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/models/transaction.dart';
import 'package:siopay/models/transfer_response_model.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/res/assets.dart';
import 'package:siopay/support/support_page.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/l10n/app_localizations.dart';

class ViewHistoryPage extends StatefulWidget {
  const ViewHistoryPage({super.key, required this.transaction});
  final TransactionResponse transaction;

  @override
  State<ViewHistoryPage> createState() => _ViewHistoryPageState();
}

class _ViewHistoryPageState extends State<ViewHistoryPage> {
  late TransactionResponse item;

  late Size _size;
  bool about2print = false;
  BankListResponse? bankList;
  NetworkResult countriesResult = NetworkResult.loading('');
  List<c.Countries> fromcountries = [];
  BankData? selectBankField;

  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    item = widget.transaction;
    _getCountries();
    // getRelationAndPurpose();
  }

  Future<void> _getCountries() async {
    // if (!mounted) return;
    // setState(() {
    //   countriesResult = NetworkResult.loading('');
    // });

    try {
      final result = await transferService.getCountries();

      if (!mounted) return;

      if (result is SuccessState) {
        fromcountries = result.value.data.countries;
        setState(() {});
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

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SizedBox.expand(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                color: theme.primaryColor.withOpacity(.5),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 8,
                  ),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
              Screenshot(
                controller: _screenshotController,
                child: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Stack(
                    children: [
                      Container(
                        width: _size.width,
                        height: 400.h,
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            theme.primaryColor.withOpacity(.5),
                            Theme.of(context)
                                .scaffoldBackgroundColor
                                .withOpacity(.1),
                            //Colors.white.withOpacity(.2),
                          ],
                        )),
                      ),
                      Column(
                        children: [
                          ///PRINT BODY
                          Column(
                            children: [
                              Gap(30.h),
                              SizedBox(
                                height: 50.h,
                                width: _size.width,
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Container(
                                        height: 2.h,
                                        width: _size.width,
                                        color: theme.primaryColor,
                                      ),
                                    ),
                                    Center(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: theme.primaryColor,
                                              width: 2),
                                          borderRadius:
                                              BorderRadius.circular(25.h),
                                          color: Theme.of(context)
                                              .scaffoldBackgroundColor,
                                        ),
                                        padding: EdgeInsets.all(4.r),
                                        child: Image.asset(
                                          Assets.imgLogoNoBg,
                                          width: 150.w,
                                          height: 40.h,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  '${_isReceipt() ? l10n.transactionReceipt : l10n.transactionStatus}',
                                  style: theme.semiBoldTxt
                                      .copyWith(fontSize: 16.sp),
                                ),
                              ),
                              Gap(30.h),
                              item.data?.transectionType?.toLowerCase() ==
                                      "withdraw"
                                  ? _moneyTransferItem(context)
                                  : item.type?.toLowerCase() == "wallet_ledger"
                                      ? _walletLedgerItem(context)
                                      : _details(context),
                            ],
                          ),
                          Gap(15.h),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              ///BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Padding(
                  //   padding: EdgeInsets.all(8.r),
                  //   child: InkWell(
                  //     onTap: () {
                  //       Navigator.of(context).pop();
                  //     },
                  //     child: Column(
                  //       children: [
                  //         // Icon(
                  //         //   CupertinoIcons.back,
                  //         //   color: Colors.black,
                  //         //   size: 20.r,
                  //         // ),
                  //         // Gap(5.h),
                  //         Text(
                  //           'Back',
                  //           style: theme.mediumTxt,
                  //         )
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  Padding(
                    padding: EdgeInsets.all(8.r),
                    child: InkWell(
                      onTap: () {
                        _capture(context, 1);
                      },
                      child: Column(
                        children: [
                          Icon(
                            CupertinoIcons.share,
                            color: Colors.black,
                            size: 20.r,
                          ),
                          Gap(5.h),
                          Text(
                            l10n.share,
                            style: theme.mediumTxt,
                          )
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.r),
                    child: InkWell(
                      onTap: () {
                        _showContactUsDialog(context, widget.transaction);
                      },
                      child: Column(
                        children: [
                          Icon(
                            Icons.support_agent,
                            color: Colors.black,
                            size: 20.r,
                          ),
                          Gap(5.h),
                          Text(
                            l10n.contactUs,
                            style: theme.mediumTxt,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  _capture(BuildContext context, int type) async {
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      about2print = true;
    });

    SimpleFontelicoProgressDialog pr = showPr(context);

    _screenshotController.capture().then((image) async {
      Directory? directory = await (type == 0
          ? getApplicationDocumentsDirectory()
          : getTemporaryDirectory());
      if (directory == null) {
        pr.hide();
        await showAlert(msg: l10n.errorProcessingImage);
        setState(() {
          about2print = false;
        });
      }

      String filePath =
          '${directory!.path}/SIOPAY-RECEIPT-${DateTime.now().millisecondsSinceEpoch}.jpg';

      File file = File(filePath);
      await file.writeAsBytes(image!);

      pr.hide();
      if (type == 0) {
        showAlert(type: ArtSweetAlertType.success, msg: l10n.receiptSaved);
        return;
      } else {
        await Share.shareXFiles([XFile(filePath)],
            text: l10n.sharingFileTransactionReceipt);
      }
    }).catchError((onError) async {
      pr.hide();
      await showAlert(msg: l10n.errorProcessingImage);
      setState(() {
        about2print = false;
      });
    });
  }

  Widget _details(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final _dateFormatter = DateFormat('dd-MM-yyyy');
    final formattedDate =
        _dateFormatter.format(item.data?.createdAt ?? DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Text('${l10n.transaction}:', style: _labelStyle),
                Gap(5.w),
                Expanded(
                  child: AutoSizeText(formattedDate,
                      style: _descStyle, maxLines: 1),
                ),
              ],
            )),
        const Divider(),
        // Transaction Id
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Text('${l10n.transactionId}:', style: _labelStyle),
              Gap(5.w),
              Expanded(
                child: AutoSizeText(item.data?.uniqueTransactionId ?? "",
                    style: _descStyle, maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),

        // Type
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.transactionType}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText(
                    item.data?.transectionType?.toTitleCase() ?? "",
                    style: _descStyle,
                    maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),

        // Type
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.operator}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText(
                    item.data?.paymentTransferType?.toTitleCase() ?? "",
                    style: _descStyle,
                    maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.amount}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText(
                  "${item.data?.originCurrencyCode} ${item.data?.amountInUsd} = ${item.data?.destinationCurrencyCode} ${item.data?.amountInLocal}",
                  style: _descStyle,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        // Phone
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.mobileNo}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText("+${item.data?.reason}" ?? "",
                    style: _descStyle, maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),

        // // Product
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        //   child: Row(
        //     children: [
        //       Text('Product:', style: _labelStyle),
        //       Gap(10.w),
        //       Expanded(
        //         child: AutoSizeText(item.serviceSubType ?? "",
        //             style: _descStyle, maxLines: 1),
        //       ),
        //     ],
        //   ),
        // ),
        // const Divider(),

        // Amount (with conversion)

        // Status
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.status}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText(item.status ?? "",
                    style: _descStyle, maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }

  Widget _walletLedgerItem(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final _dateFormatter = DateFormat('dd-MM-yyyy HH:mm');
    final formattedDate =
        _dateFormatter.format(item.data?.createdAt ?? DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Text('${l10n.transaction}:', style: _labelStyle),
                Gap(5.w),
                Expanded(
                  child: AutoSizeText(formattedDate,
                      style: _descStyle, maxLines: 1),
                ),
              ],
            )),
        const Divider(),
        // Transaction Id
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Text('${l10n.transactionId}:', style: _labelStyle),
              Gap(5.w),
              Expanded(
                child: Text(item.data?.uniqueTransactionId.toString() ?? "",
                    style: _descStyle, maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),

        // Type
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        //   child: Row(
        //     children: [
        //       Text('Type:', style: _labelStyle),
        //       Gap(10.w),
        //       Expanded(
        //         child: AutoSizeText(
        //             item.data?.transactionType?.toTitleCase() ?? "",
        //             style: _descStyle,
        //             maxLines: 1),
        //       ),
        //     ],
        //   ),
        // ),
        // const Divider(),

        // Phone
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        //   child: Row(
        //     children: [
        //       Text('Phone:', style: _labelStyle),
        //       Gap(10.w),
        //       Expanded(
        //         child: AutoSizeText(item.data?.reason ?? "",
        //             style: _descStyle, maxLines: 1),
        //       ),
        //     ],
        //   ),
        // ),
        // const Divider(),

        // // Product
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        //   child: Row(
        //     children: [
        //       Text('Product:', style: _labelStyle),
        //       Gap(10.w),
        //       Expanded(
        //         child: AutoSizeText(item.serviceSubType ?? "",
        //             style: _descStyle, maxLines: 1),
        //       ),
        //     ],
        //   ),
        // ),
        // const Divider(),

        // Amount (with conversion)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.amount}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText(
                  "€ ${item.amount}",
                  style: _descStyle,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
        const Divider(),

        // Status
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.status}:', style: _labelStyle),
              Gap(10.w),
              Expanded(
                child: AutoSizeText(
                    item.data?.transactionType?.toTitleCase() ?? "",
                    style: _descStyle,
                    maxLines: 1),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }

  String formatAmount(value) => value == null ? "0" : value.toStringAsFixed(2);

  _moneyTransferItem(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final _dateFormatter = DateFormat('dd-MM-yyyy');
    final formattedDate =
        _dateFormatter.format(item.data?.createdAt ?? DateTime.now());
    final formattedTime =
        item.data?.createdAt?.toLocal().toString().split(' ')[1] ?? "";
    TextStyle labelStyle =
        theme.regularTxt.copyWith(color: Colors.grey.shade700, fontSize: 15.sp);
    TextStyle valueStyle = theme.mediumTxt.copyWith(fontSize: 16.sp);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.remittanceNo}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.data?.randTransactionId ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.transactionId}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.data?.uniqueTransactionId ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.date}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(formattedDate, style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.time}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(formattedTime, style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.status}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.status?.toTitleCase() ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.reason}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.data?.reason ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.accountPayee}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(
                      "${item.data?.beneficiary?.firstName?.toTitleCase()} ${item.data?.beneficiary?.lastName?.toTitleCase()}",
                      style: valueStyle,
                      maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  Text('${l10n.accountNo}: ', style: labelStyle),
                  Gap(10.w),
                  Expanded(
                      child: Text(
                          "${item.data?.beneficiary?.accountNumber ?? item.data?.beneficiary?.phoneNumber}",
                          style: valueStyle,
                          maxLines: 1)),
                ],
              ),
            ),
            const Divider(),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.phone}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.data?.beneficiary?.phone ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.bankName}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.data?.beneficiary?.bankName ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),

        // if (item.azaAccountType?.contains('mobile') ??
        //     false || (item.azaAccountType?.contains('cash') ?? false)) ...[
        //   Text(
        //     'Mobile: ${item.azaMobileProvider ?? item.beneficiary?.bankName}',
        //     style: TextStyle(fontWeight: FontWeight.bold),
        //   ),
        //   SizedBox(height: 4),
        //   Text(
        //     'Country: ${item.beneficiary?.country?.name ?? ''}',
        //     style: TextStyle(fontWeight: FontWeight.bold),
        //   ),
        // ] else ...[
        //   Text(
        //     'Bank: ${item.bankCodeText ?? item.beneficiary?.bankName}',
        //     style: TextStyle(fontWeight: FontWeight.bold),
        //   ),
        //   SizedBox(height: 4),
        //   Text(
        //     'Country: ${item.beneficiary?.country?.name ?? ''}',
        //     style: TextStyle(fontWeight: FontWeight.bold),
        //   ),
        // ],
        Visibility(
            visible: item.data?.beneficiary?.mobileProvider != null,
            child: Column(
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Row(
                    children: [
                      Text('${l10n.mobileOperator}:', style: labelStyle),
                      Gap(10.w),
                      Expanded(
                          child: Text(
                              item.data?.beneficiary?.mobileProvider
                                      ?.toTitleCase() ??
                                  "",
                              style: valueStyle,
                              maxLines: 1)),
                    ],
                  ),
                ),
                const Divider(),
              ],
            )),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.country}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(
                      fromcountries
                              .firstWhere(
                                (c) =>
                                    c.id == item.data?.beneficiary?.countryId,
                                orElse: () => c.Countries(),
                              )
                              ?.name ??
                          '',
                      style: valueStyle,
                      maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.amount}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(
                      '${item.data?.destinationCurrencyCode} ${formatAmount(item.data?.amountInLocal)}',
                      style: valueStyle,
                      maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.exchangeRate}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text('${item.data?.exchangeRate}',
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.amountInEurApprox}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(
                      formatAmount((item.data?.receivedAmount ?? 0) -
                          (item.data?.transactionFee ?? 0)),
                      style: valueStyle,
                      maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.transactionFee}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(formatAmount(item.data?.transactionFee ?? 0),
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.tax}', style: labelStyle),
              Gap(10.w),
              Expanded(child: Text('0.00', style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.otherCharges}', style: labelStyle),
              Gap(10.w),
              Expanded(child: Text('0.00', style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.totalAmount}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(formatAmount(item.data?.receivedAmount ?? 0),
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text('${l10n.payoutReference}:', style: labelStyle),
              Gap(10.w),
              Expanded(
                  child: Text(item.data?.payoutReference ?? "",
                      style: valueStyle, maxLines: 1)),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }

  TextStyle get _labelStyle =>
      theme.regularTxt.copyWith(color: Colors.grey.shade700, fontSize: 15.sp);

  TextStyle get _descStyle => theme.mediumTxt.copyWith(fontSize: 16.sp);

  Widget _transactionStatus() {
    final l10n = AppLocalizations.of(context)!;
    Color color = Colors.red;

    switch (item.status) {
      case TransactionStatus.pending:
        color = Colors.amber.shade200;
        break;
      case TransactionStatus.created:
        color = Colors.amber.shade400;
        break;
      case TransactionStatus.inReview:
        color = Colors.blueAccent;
        break;
      case TransactionStatus.failed:
        color = Colors.red;
        break;
      case TransactionStatus.cancelled:
        color = Colors.red;
        break;
      case TransactionStatus.sent:
        color = Colors.blue.shade800;
        break;
      case TransactionStatus.success:
        color = Colors.green.shade700;
        break;
      case null:
        // TODO: Handle this case.
        throw UnimplementedError();
    }

    double stepWidth = _size.width / 4.5;
    // Widget chain = Row(
    //   crossAxisAlignment: CrossAxisAlignment.start,
    //   children: [
    //     ///CREATED
    //     SizedBox(
    //       width: stepWidth,
    //       child: Stack(
    //         children: [
    //           Positioned(
    //             top: 0,
    //             right: 0,
    //             child: Padding(
    //               padding: EdgeInsets.only(top: 10.r),
    //               child: Container(
    //                 width: stepWidth / 2,
    //                 height: 3.h,
    //                 color: (item.status?.index ?? 0) > 1 ? color : Colors.grey,
    //               ),
    //             ),
    //           ),
    //           Align(
    //             alignment: Alignment.topCenter,
    //             child: Column(
    //               mainAxisAlignment: MainAxisAlignment.start,
    //               children: [
    //                 CircleAvatar(
    //                   radius: 10.r,
    //                   backgroundColor: color,
    //                   child: Icon(
    //                     item.status?.index == 1
    //                         ? Icons.star
    //                         : (item.status?.index ?? 0) > 1
    //                             ? Icons.check
    //                             : Icons.circle,
    //                     color: Colors.white,
    //                     size: 18.r,
    //                   ),
    //                 ),
    //                 Gap(15.h),
    //                 AutoSizeText(
    //                   'Created',
    //                   style: theme.mediumTxt,
    //                   maxLines: 2,
    //                 )
    //               ],
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),

    ///IN REVIEW
    //     SizedBox(
    //       width: stepWidth,
    //       child: Stack(
    //         children: [
    //           Align(
    //             alignment: Alignment.topCenter,
    //             child: Padding(
    //               padding: EdgeInsets.only(top: 10.r),
    //               child: Row(
    //                 children: [
    //                   Container(
    //                     width: stepWidth / 2,
    //                     height: 3.h,
    //                     color: (item.status?.index ?? 0) >= 2
    //                         ? color
    //                         : Colors.grey,
    //                   ),
    //                   Container(
    //                     width: stepWidth / 2,
    //                     height: 3.h,
    //                     color:
    //                         (item.status?.index ?? 0) > 2 ? color : Colors.grey,
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ),
    //           Align(
    //             alignment: Alignment.topCenter,
    //             child: Column(
    //               mainAxisAlignment: MainAxisAlignment.start,
    //               children: [
    //                 CircleAvatar(
    //                   radius: 10.r,
    //                   backgroundColor:
    //                       (item.status?.index ?? 0) >= 2 ? color : Colors.grey,
    //                   child: Icon(
    //                     item.status?.index == 2
    //                         ? Icons.star
    //                         : (item.status?.index ?? 0) > 2
    //                             ? Icons.check
    //                             : Icons.circle,
    //                     color: Colors.white,
    //                     size: 18.r,
    //                   ),
    //                 ),
    //                 Gap(15.h),
    //                 AutoSizeText(
    //                   'In Review',
    //                   style: theme.mediumTxt,
    //                   maxLines: 2,
    //                 )
    //               ],
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),

    //     ///SENT
    //     SizedBox(
    //       width: stepWidth,
    //       child: Stack(
    //         children: [
    //           Align(
    //             alignment: Alignment.topCenter,
    //             child: Padding(
    //               padding: EdgeInsets.only(top: 10.r),
    //               child: Row(
    //                 children: [
    //                   Container(
    //                     width: stepWidth / 2,
    //                     height: 3.h,
    //                     color: (item.status?.index ?? 0) >= 3
    //                         ? color
    //                         : Colors.grey,
    //                   ),
    //                   Container(
    //                     width: stepWidth / 2,
    //                     height: 3.h,
    //                     color:
    //                         (item.status?.index ?? 0) > 3 ? color : Colors.grey,
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ),
    //           Align(
    //             alignment: Alignment.topCenter,
    //             child: Column(
    //               mainAxisAlignment: MainAxisAlignment.start,
    //               children: [
    //                 CircleAvatar(
    //                   radius: 10.r,
    //                   backgroundColor:
    //                       (item.status?.index ?? 0) >= 3 ? color : Colors.grey,
    //                   child: Icon(
    //                     (item.status?.index ?? 0) == 3
    //                         ? Icons.star
    //                         : (item.status?.index ?? 0) > 3
    //                             ? Icons.check
    //                             : Icons.circle,
    //                     color: Colors.white,
    //                     size: 18.r,
    //                   ),
    //                 ),
    //                 Gap(15.h),
    //                 AutoSizeText(
    //                   'Sent',
    //                   style: theme.mediumTxt,
    //                   maxLines: 2,
    //                 )
    //               ],
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),

    //     ///SUCCESSFUL
    //     if (item.status == TransactionStatus.success)
    //       SizedBox(
    //         width: stepWidth,
    //         child: Stack(
    //           children: [
    //             Positioned(
    //               top: 0,
    //               left: 0,
    //               child: Padding(
    //               padding: EdgeInsets.only(top: 10.r),
    //               child: Container(
    //                 width: stepWidth / 2,
    //                 height: 3.h,
    //                 color:
    //                     (item.status?.index ?? 0) == 4 ? color : Colors.grey,
    //               ),
    //             ),
    //             Align(
    //               alignment: Alignment.topCenter,
    //               child: Column(
    //                 mainAxisAlignment: MainAxisAlignment.start,
    //                 children: [
    //                   CircleAvatar(
    //                     radius: 10.r,
    //                     backgroundColor: (item.status?.index ?? 0) == 4
    //                         ? color
    //                         : Colors.grey,
    //                   child: Icon(
    //                     (item.status?.index ?? 0) == 4
    //                         ? Icons.star
    //                         : (item.status?.index ?? 0) > 4
    //                             ? Icons.check
    //                             : Icons.circle,
    //                       color: Colors.white,
    //                       size: 18.r,
    //                     ),
    //                   ),
    //                   Gap(15.h),
    //                   AutoSizeText(
    //                     'Successful',
    //                     style: theme.mediumTxt,
    //                     maxLines: 2,
    //                   )
    //                 ],
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),

    //     ///FAILED
    //     if (item.status == TransactionStatus.failed)
    //       SizedBox(
    //         width: stepWidth,
    //         child: Stack(
    //           children: [
    //             Positioned(
    //               top: 0,
    //               left: 0,
    //               child: Padding(
    //               padding: EdgeInsets.only(top: 10.r),
    //               child: Container(
    //                 width: stepWidth / 2,
    //                 height: 3.h,
    //                 color:
    //                     (item.status?.index ?? 0) == 5 ? color : Colors.grey,
    //               ),
    //             ),
    //             Center(
    //               child: Column(
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   CircleAvatar(
    //                     radius: 10.r,
    //                     backgroundColor: (item.status?.index ?? 0) == 5
    //                         ? color
    //                         : Colors.grey,
    //                   child: Icon(
    //                     Icons.star,
    //                     color: Colors.white,
    //                     size: 18.r,
    //                   ),
    //                 ),
    //                 Gap(15.h),
    //                 AutoSizeText(
    //                   'Failed',
    //                   style: theme.mediumTxt,
    //                   maxLines: 2,
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),

    //     ///CANCELLED
    //     if (item.status == TransactionStatus.cancelled)
    //       SizedBox(
    //         width: stepWidth,
    //         child: Stack(
    //           children: [
    //             Positioned(
    //               top: 0,
    //               left: 0,
    //               child: Padding(
    //               padding: EdgeInsets.only(top: 10.r),
    //               child: Container(
    //                 width: stepWidth / 2,
    //                 height: 3.h,
    //                 color:
    //                     (item.status?.index ?? 0) == 6 ? color : Colors.grey,
    //               ),
    //             ),
    //             Align(
    //               alignment: Alignment.topCenter,
    //               child: Column(
    //                 mainAxisAlignment: MainAxisAlignment.start,
    //                 children: [
    //                   CircleAvatar(
    //                     radius: 10.r,
    //                     backgroundColor: (item.status?.index ?? 0) == 6
    //                         ? color
    //                         : Colors.grey,
    //                   child: Icon(
    //                     Icons.star,
    //                     color: Colors.white,
    //                     size: 18.r,
    //                   ),
    //                 ),
    //                 Gap(15.h),
    //                 AutoSizeText(
    //                   'Cancelled',
    //                   style: theme.mediumTxt,
    //                   maxLines: 2,
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //   ],
    // );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(10.h),
              Row(
                children: [
                  Text(
                    '${l10n.transactionStatus}: ',
                    style: _labelStyle,
                  ),
                  Text(
                    item.status ?? "",
                    style: _descStyle,
                  ),
                ],
              ),
              // Gap(10.h),
              // about2print &&
              //         item.status != TransactionStatus.failed &&
              //         item.status != TransactionStatus.cancelled
              //     ?

              // : Text("data"),
              // if (item.status == TransactionStatus.failed ||
              //     item.status == TransactionStatus.cancelled)
              //   Padding(
              //     padding: EdgeInsets.only(top: 15.h, left: 16.w, right: 16.w),
              //     child: Container(
              //       width: _size.width,
              //       constraints: BoxConstraints(minHeight: 50.h),
              //       decoration: BoxDecoration(
              //           color: Colors.red,
              //           borderRadius: BorderRadius.circular(12.r)),
              //       padding: EdgeInsets.all(8.r),
              //       child: Row(
              //         crossAxisAlignment: CrossAxisAlignment.start,
              //         children: [
              //           Icon(
              //             Icons.error,
              //             color: Colors.white,
              //             size: 30.r,
              //           ),
              //           Gap(10.w),
              //           // Expanded(
              //           //   child: Text(
              //           //     item.cancelReason ?? '---',
              //           //     style: _descStyle.copyWith(color: Colors.white),
              //           //   ),
              //           // )
              //         ],
              //       ),
              //     ),
              //   )
            ],
          ),
        )
      ],
    );
  }

  bool _isReceipt() {
    return [TransactionStatus.failed, TransactionStatus.success]
        .contains(item.status);
  }

  void _showContactUsDialog(
      BuildContext context, TransactionResponse? transaction) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.contactSupport),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.needHelpWithTransaction,
                style: theme.mediumTxt.copyWith(fontSize: 16.sp),
              ),
              Gap(16.h),
              Text(
                '${l10n.transactionId}: ${item.data?.uniqueTransactionId ?? 'N/A'}',
                style: theme.regularTxt.copyWith(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              if (item.data?.transectionType != null) ...[
                Gap(8.h),
                Text(
                  '${l10n.type}: ${item.data?.transectionType}',
                  style: theme.regularTxt.copyWith(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
              Gap(16.h),
              Text(
                l10n.ourSupportTeamWillAssist,
                style: theme.regularTxt.copyWith(
                  fontSize: 14.sp,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToContactUs(transaction);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.contactSupport),
            ),
          ],
        );
      },
    );
  }

  void _navigateToContactUs(TransactionResponse? transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SupportPage(
          transaction: transaction,
        ),
      ),
    );
  }
}
