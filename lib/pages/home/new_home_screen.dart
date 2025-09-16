import 'dart:convert';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/bank_info_detail.dart';
import 'package:siopay/models/enums/transaction_status.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/transaction_hostory_model.dart';
import 'package:siopay/pages/home/cash_in_partner.dart';
import 'package:siopay/pages/home/credit_debit_page.dart';
import 'package:siopay/pages/home/sepa_payment_details.dart';
import 'package:siopay/pages/home/services_views/money_transfer_page.dart';
import 'package:siopay/pages/home/services_views/top_up_page.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/verification_status_notice.dart';

import '../../network/network_result.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../services/localization_service.dart';

class NewHomePages extends StatefulWidget {
  const NewHomePages({super.key});

  @override
  State<NewHomePages> createState() => _NewHomePagesState();
}

class _NewHomePagesState extends State<NewHomePages> {
  late Size _size;
  final _dateFormatter = DateFormat('dd MMM yyyy, h:mm a');
  var walletBalance;

  KycStatus? status;
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: theme.regularTxt.copyWith(color: Colors.grey[700])),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              style: theme.regularTxt.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    walletBalance = userService.userDetails.userWallet?.availableBalance;
    _getData();
    // setState(() {});
  }

  _getData() async {
    var addressResult = await auth.getwalletRequest();

    if (addressResult is SuccessState) {
      walletBalance = addressResult.value["user_wallet"]['avialable_balence'];
      print('Wallet Balance: $walletBalance');
      setState(() {});
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.sizeOf(context);

    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return Scaffold(
          body: SizedBox(
            width: _size.width,
            height: _size.height,
            child: Stack(
              children: [
                _body(context),
                Positioned(
                  top: kToolbarHeight,
                  left: 0,
                  right: 0,
                  child: Container(
                    width: double.infinity,
                    height: 70.h,
                    margin: EdgeInsets.only(
                      left: 16.w,
                      right: 16.w,
                    ),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.grey.shade200),
                    child: Container(
                      width: double.infinity,
                      height: 110.h,
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              theme.primaryColor.withOpacity(.3),
                              theme.primaryColor.withOpacity(.5),
                              Colors.grey.withOpacity(.1)
                            ],
                          )),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)?.walletBalance ??
                                'Wallet Balance',
                            style: theme.regularTxt,
                          ),
                          GestureDetector(
                            onTap: () async {
                              showModalBottomSheet(
                                context: context,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                builder: (context) {
                                  return SafeArea(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 16.0, bottom: 8.0),
                                          child: Center(
                                            child: Text(
                                              AppLocalizations.of(context)
                                                      ?.addFunds ??
                                                  'Add Funds',
                                              style: theme.semiBoldTxt
                                                  .copyWith(fontSize: 18),
                                            ),
                                          ),
                                        ),
                                        Divider(),
                                        ListTile(
                                          leading: Icon(Icons.credit_card,
                                              color: theme.primaryColor),
                                          title: Text(
                                              AppLocalizations.of(context)
                                                      ?.creditDebitCardTopup ??
                                                  'Credit/Debit Card Top-up'),
                                          onTap: () {
                                            Navigator.pop(context);
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    CardTopUpScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                        ListTile(
                                          leading: Icon(Icons.account_balance,
                                              color: theme.primaryColor),
                                          title: Text(
                                              AppLocalizations.of(context)
                                                      ?.bankTransferScreen ??
                                                  'Bank Transfer Screen'),
                                          onTap: () async {
                                            Navigator.pop(context);
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        SepaPaymentDetailsPage(
                                                          balance:
                                                              '$walletBalance',
                                                          accountNo: userService
                                                                  .userDetails
                                                                  .account_number ??
                                                              '',
                                                          kycStatus: status,
                                                        ))).then(
                                                (value) => value == true
                                                    ? setState(() {
                                                        _buildHistorySection();
                                                      })
                                                    : null);
                                          },
                                        ),
                                        ListTile(
                                          leading: Icon(Icons.store,
                                              color: theme.primaryColor),
                                          title: Text(
                                              AppLocalizations.of(context)
                                                      ?.cashInPartner ??
                                                  'Cash-In Partner'),
                                          onTap: () async {
                                            Navigator.pop(context);
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    CashInPartnerScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'EUR $walletBalance',
                                  style: theme.mediumTxt,
                                ),
                                const SizedBox(width: 4),
                                CircleAvatar(
                                  radius: 12.r,
                                  child: Icon(
                                    Icons.add,
                                    color: theme.primaryColor,
                                    size: 20.r,
                                  ),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context) {
    return SizedBox(
      width: _size.width,
      height: _size.height,
      child: Column(
        children: [
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            height: 90.h,
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: theme.bouncingPhysics,
              padding: theme.screenPadding,
              child: Column(
                children: [
                  ///BANK DETAILS
                  Container(
                    padding: EdgeInsets.only(
                        left: 12.w, right: 12.w, bottom: 12.w, top: 35.h),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade300.withOpacity(.8),
                        borderRadius: BorderRadius.circular(12.r)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              AppLocalizations.of(context)?.accountNumber ??
                                  'Account Number',
                              style: theme.regularTxt.copyWith(fontSize: 13.sp),
                            ),
                            const Spacer(),
                            Text(
                              userService.userDetails.account_number ?? '',
                              style: theme.regularTxt.copyWith(fontSize: 15.sp),
                            )
                          ],
                        ),
                        Gap(10.h),
                        Row(
                          children: [
                            Text(
                              AppLocalizations.of(context)?.accountName ??
                                  'Account Name',
                              style: theme.regularTxt.copyWith(fontSize: 13.sp),
                            ),
                            const Spacer(),
                            Text(
                              "${userService.userDetails.firstname ?? ''} ${userService.userDetails.lastname ?? ''}",
                              style: theme.mediumTxt,
                            )
                          ],
                        ),
                        Gap(10.h),
                        Row(
                          children: [
                            Text(
                              AppLocalizations.of(context)?.location ??
                                  'Location',
                              style: theme.regularTxt.copyWith(fontSize: 13.sp),
                            ),
                            const Spacer(),
                            Text(
                              userService.userDetails.location ?? '',
                              style: theme.mediumTxt
                                  .copyWith(color: theme.primaryColor),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  Gap(10.h),

                  const VerificationStatusNotice(),
                  Gap(10.h),

                  ///BILLS
                  // Container(
                  //   width: double.infinity,
                  //   decoration: BoxDecoration(
                  //       color: Colors.grey.shade300.withOpacity(.8),
                  //       borderRadius: BorderRadius.circular(12.r)),
                  //   padding: EdgeInsets.all(12.r),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         'PAY BILLS',
                  //         style: theme.semiBoldTxt.copyWith(fontSize: 16.sp),
                  //       ),
                  //       Gap(5.h),
                  //       Row(
                  //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           ///AIRTIME
                  //           SizedBox(
                  //             width: 60,
                  //             child: Column(
                  //               crossAxisAlignment: CrossAxisAlignment.center,
                  //               children: [
                  //                 CircleAvatar(
                  //                   radius: 18.r,
                  //                   backgroundColor:
                  //                       theme.primaryColor.withOpacity(.5),
                  //                   child: Icon(
                  //                     Icons.call,
                  //                     color: theme.primaryColor,
                  //                     size: 20.r,
                  //                   ),
                  //                 ),
                  //                 Gap(5.h),
                  //                 AutoSizeText(
                  //                   'Buy\nAirtime',
                  //                   style: theme.regularTxt.copyWith(
                  //                       color: theme.primaryColor,
                  //                       height: 1,
                  //                       fontSize: 13.sp),
                  //                   textAlign: TextAlign.center,
                  //                   maxLines: 2,
                  //                 )
                  //               ],
                  //             ),
                  //           ),
                  //           ///DATA
                  //           SizedBox(
                  //             width: 60,
                  //             child: Column(
                  //               crossAxisAlignment: CrossAxisAlignment.center,
                  //               children: [
                  //                 CircleAvatar(
                  //                   radius: 18.r,
                  //                   backgroundColor:
                  //                       theme.primaryColor.withOpacity(.5),
                  //                   child: Icon(
                  //                     Icons.wifi,
                  //                     color: theme.primaryColor,
                  //                     size: 20.r,
                  //                   ),
                  //                 ),
                  //                 Gap(5.h),
                  //                 AutoSizeText(
                  //                   'Buy\nData',
                  //                   style: theme.regularTxt.copyWith(
                  //                       color: theme.primaryColor,
                  //                       height: 1,
                  //                       fontSize: 13.sp),
                  //                   textAlign: TextAlign.center,
                  //                   maxLines: 2,
                  //                 )
                  //               ],
                  //             ),
                  //           ),
                  //           ///TV
                  //           SizedBox(
                  //             width: 60,
                  //             child: Column(
                  //               crossAxisAlignment: CrossAxisAlignment.center,
                  //               children: [
                  //                 CircleAvatar(
                  //                   radius: 18.r,
                  //                   backgroundColor:
                  //                       theme.primaryColor.withOpacity(.5),
                  //                   child: Icon(
                  //                     Icons.tv,
                  //                     color: theme.primaryColor,
                  //                     size: 20.r,
                  //                   ),
                  //                 ),
                  //                 Gap(5.h),
                  //                 AutoSizeText(
                  //                   'Cable\nTV',
                  //                   style: theme.regularTxt.copyWith(
                  //                       color: theme.primaryColor,
                  //                       height: 1,
                  //                       fontSize: 13.sp),
                  //                   textAlign: TextAlign.center,
                  //                   maxLines: 2,
                  //                 )
                  //               ],
                  //             ),
                  //           ),
                  //           ///CARD
                  //           SizedBox(
                  //             width: 60,
                  //             child: Column(
                  //               crossAxisAlignment: CrossAxisAlignment.center,
                  //               children: [
                  //                 CircleAvatar(
                  //                   radius: 18.r,
                  //                   backgroundColor:
                  //                       theme.primaryColor.withOpacity(.5),
                  //                   child: Icon(
                  //                     Icons.credit_card_outlined,
                  //                     color: theme.primaryColor,
                  //                     size: 20.r,
                  //                   ),
                  //                 ),
                  //                 Gap(5.h),
                  //                 AutoSizeText(
                  //                   'Prepaid\nCard',
                  //                   style: theme.regularTxt.copyWith(
                  //                       color: theme.primaryColor,
                  //                       height: 1,
                  //                       fontSize: 13.sp),
                  //                   textAlign: TextAlign.center,
                  //                   maxLines: 2,
                  //                 )
                  //               ],
                  //             ),
                  //           ),
                  //         ],
                  //       )
                  //     ],
                  //   ),
                  // ),
                  // Gap(20.h),

                  ///SERVICES
                  FutureBuilder(
                      future: userService.getKycStatus(),
                      builder: (context, snapshot) {
                        var result = snapshot.data;

                        if (result is SuccessState) {
                          status = result.value;
                          KycStatus status1 = result.value;

                          if (status1.completed) {
                            return _buildServicesSection();
                          }
                        }
                        return Container();
                      }),

                  //  _buildServicesSection(),

                  ///Recent TRANSACTION History

                  _buildHistorySection(), // << Add this line

                  Gap(20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    return FutureBuilder(
      future: transferService.getServices(),
      builder: (context, snapshot) {
        var result = snapshot.data;

        if (result is SuccessState) {
          List<ServiceModel> services = result.value;

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade300.withOpacity(.8),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Text(
                    AppLocalizations.of(context)?.services ?? 'SERVICES',
                    style: theme.semiBoldTxt.copyWith(fontSize: 16.sp),
                  ),
                ),
                Gap(5.h),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(services.length, (index) {
                      return Padding(
                        padding: EdgeInsets.only(
                            right: index == services.length - 1 ? 0 : 12.w),
                        child: GestureDetector(
                            onTap: () async {
                              if (services[index].name == "Money Transfer") {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MoneyTransferForm(
                                      service: services[index],
                                    ),
                                  ),
                                );
                              } else {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ServiceDetailsPage(
                                      service: services[index],
                                    ),
                                  ),
                                );
                              }
                              if (mounted) setState(() {});
                            },
                            child: _buildServiceItem(services[index])),
                      );
                    }),
                  ),
                ),
                Gap(20.h),
              ],
            ),
          );
        } else if (result is ErrorState) {
          return LoadingError(
            msg: result.msg,
            callback: () {
              setState(() {});
            },
          );
        }

        return _buildServicePlaceholder(); // Loading state
      },
    );
  }

  Widget _buildServiceItem(ServiceModel service) {
    const String baseUrl = "https://siopay.eu/public/";
    return SizedBox(
      width: 65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipOval(
            child: Container(
              width: 50.w,
              height: 50.w,
              color: Colors.white,
              child: Image.network(
                baseUrl + service.logo,
                fit: BoxFit.fill,
              ),
            ),
          ),
          Gap(5.h),
          AutoSizeText(
            service.name,
            style: theme.regularTxt.copyWith(
              color: theme.primaryColor,
              height: 1,
              fontSize: 13.sp,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          )
        ],
      ),
    );
  }

  Widget _buildServicePlaceholder() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade300.withOpacity(.8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 20.h,
            width: 100.w,
            color: Colors.grey.shade400,
          ),
          Gap(10.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            alignment: WrapAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              return Column(
                children: [
                  CircleAvatar(
                    radius: 18.r,
                    backgroundColor: Colors.grey.shade400,
                  ),
                  Gap(5.h),
                  Container(
                    height: 12.h,
                    width: 40.w,
                    color: Colors.grey.shade400,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
  ///     History /////////

  Widget _buildHistorySection() {
    return FutureBuilder<NetworkResult>(
      future: transferService.getDashboardHistory(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildHistoryPlaceholder();
        } else if (snapshot.hasError) {
          return Center(
              child: Text(AppLocalizations.of(context)?.failedToLoadHistory ??
                  'Failed to load history'));
        } else if (!snapshot.hasData) {
          return Center(
              child: Text(AppLocalizations.of(context)?.noHistoryData ??
                  'No history data'));
        }

        final result = snapshot.data!;
        if (result is SuccessState) {
          final data = result.value;

          return DefaultTabController(
            length: 3,
            child: Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 20.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade300.withOpacity(.8),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.all(10.w),
                    child: Text(
                      AppLocalizations.of(context)?.recentTransactions ??
                          'Recent Transactions',
                      style: theme.semiBoldTxt.copyWith(fontSize: 16.sp),
                    ),
                  ),
                  TabBar(
                    labelColor: theme.primaryColor,
                    unselectedLabelColor: Colors.black54,
                    tabs: [
                      Tab(
                          text: AppLocalizations.of(context)?.moneyTransfer ??
                              'Money\nTransfer'),
                      Tab(text: AppLocalizations.of(context)?.topup ?? 'Topup'),
                      Tab(
                          text:
                              AppLocalizations.of(context)?.wallet ?? 'Wallet'),
                    ],
                  ),
                  SizedBox(
                    // color: Colors.red,
                    height: 250.h,
                    child: TabBarView(
                      children: [
                        _buildHistoryList<MoneyTransferModel>(
                          list: data.moneyTransfer,
                          itemBuilder: (item) => _moneyTransferItem(item),
                        ),
                        _buildHistoryList<TopupModel>(
                          list: data.topup,
                          itemBuilder: (item) => _topupItem(item),
                        ),
                        _buildHistoryList<WalletLedgerModel>(
                          list: data.walletLedger,
                          itemBuilder: (item) => _walletLedgerItem(item),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (result is ErrorState) {
          return Center(child: Text(result.msg));
        }

        return Center(
            child: Text(AppLocalizations.of(context)?.noHistoryFound ??
                'No history found'));
      },
    );
  }

  Widget _buildHistoryList<T>({
    required List<T> list,
    required Widget Function(T item) itemBuilder,
  }) {
    if (list.isEmpty) {
      return Center(
          child: Text(AppLocalizations.of(context)?.noRecordFound ??
              'No record found'));
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) => itemBuilder(list[index]),
    );
  }

  Widget _buildHistoryPlaceholder() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade300.withOpacity(.8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      margin: EdgeInsets.only(top: 20.h),
      padding: EdgeInsets.all(12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Placeholder for HISTORY title
          Container(
            height: 20.h,
            width: 100.w,
            color: Colors.grey.shade400,
          ),
          Gap(10.h),

          // Placeholder for TabBar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (_) {
              return Container(
                height: 30.h,
                width: 100.w,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              );
            }),
          ),
          Gap(15.h),

          // Placeholder for list items (3 items per tab approx)
          Column(
            children: List.generate(3, (index) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    Gap(12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 14.h,
                            width: 150.w,
                            color: Colors.grey.shade400,
                          ),
                          Gap(6.h),
                          Container(
                            height: 12.h,
                            width: 100.w,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _moneyTransferItem(MoneyTransferModel item) {
    final formattedDate =
        _dateFormatter.format(item.createdAt ?? DateTime.now());

    return ListTile(
      leading: const Icon(Icons.send, color: Colors.teal),
      title: Text(item.service?.name?.toTitleCase() ?? ""),
      subtitle: RichText(
          text: TextSpan(children: [
        TextSpan(
          text: '${AppLocalizations.of(context)?.status ?? 'Status'}: ',
          style: TextStyle(color: Colors.black87, fontSize: 14),
        ),
        TextSpan(
          text: item.status?.toTitleCase() ?? '',
          style: TextStyle(
              color:
                  // Colors.black87,
                  getStatusColor(
                      TransactionStatus.fromString(item.status ?? "")),
              fontSize: 14),
        ),
        TextSpan(
          text:
              '\n${AppLocalizations.of(context)?.date ?? 'Date'}: $formattedDate',
          style: TextStyle(color: Colors.black87, fontSize: 14),
        ),
      ])),

      // Text('Status: ${item.status?.toTitleCase()}\nDate: $formattedDate'),
      trailing: Text('${item.amountInUsd} ${item.originCurrencyCode}',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      // isThreeLine: true,
    );
  }

  Widget _topupItem(TopupModel item) {
    final formattedDate = _dateFormatter.format(item.createdAt);
    return ListTile(
      leading: const Icon(Icons.account_balance_wallet, color: Colors.blue),
      title: Text(item.service?.name?.toTitleCase() ?? ""),
      subtitle: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${AppLocalizations.of(context)?.status ?? 'Status'}: ',
              style: TextStyle(color: Colors.black87, fontSize: 14),
            ),
            TextSpan(
              text: item.status.toTitleCase() ?? '',
              style: TextStyle(
                  color:
                      // Colors.black87,
                      getStatusColor(
                          TransactionStatus.fromString(item.status ?? "")),
                  fontSize: 14),
            ),
            TextSpan(
              text:
                  '\n${AppLocalizations.of(context)?.date ?? 'Date'}: $formattedDate',
              style: TextStyle(color: Colors.black87, fontSize: 14),
            ),
          ],
        ),
      ),
      trailing: Text('${item.amountInUsd} ${item.originCurrencyCode}',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      isThreeLine: true,
    );
  }

  Widget _walletLedgerItem(WalletLedgerModel item) {
    final formattedDate = _dateFormatter.format(item.createdAt);
    return ListTile(
      leading: const Icon(Icons.receipt_long, color: Colors.orange),
      title: Text(item.transactionType?.toTitleCase() ?? ""),
      subtitle: RichText(
          text: TextSpan(children: [
        TextSpan(
          text: '${AppLocalizations.of(context)?.status ?? 'Status'}: ',
          style: TextStyle(color: Colors.black87, fontSize: 14),
        ),
        TextSpan(
          text: item.status ?? '',
          style: TextStyle(
              color:
                  // Colors.black87,
                  getStatusColor(
                      TransactionStatus.fromString(item.status ?? "")),
              fontSize: 14),
        ),
        TextSpan(
          text:
              '\n${AppLocalizations.of(context)?.date ?? 'Date'}: $formattedDate',
          style: TextStyle(color: Colors.black87, fontSize: 14),
        )
      ])),
      trailing: Text('€${item.amount}',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      isThreeLine: true,
    );
  }

  // // Helper to get default TransferSettings for demo
  // Future<TransferSettings> _getDefaultTransferSettings(
  //     BuildContext context) async {
  //   // You may want to replace this with actual logic to get the correct settings
  //   // For now, just fetch with default countries
  //   final result = await transferService.getTransferSettings('IT', 'NG');
  //   if (result is SuccessState) {
  //     return result.value;
  //   } else {
  //     // Fallback dummy settings
  //     return TransferSettings(
  //       destinationCountry: countries.first,
  //       payoutChannels: [],
  //       pickupChannels: [],
  //     );
  //   }
  // }
}
