import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/transaction.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/home/ads_slider.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/no_data.dart';
import 'package:siopay/widgets/profile_pic.dart';
import 'package:siopay/widgets/transaction_history_item.dart';
import 'package:siopay/widgets/verification_status_notice.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Size _size;

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.of(context).size;

    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () => Future.sync(() {
              setState(() {});
            }),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _size.width + .8 + 60.h,
                    child: Stack(
                      children: [
                        Container(
                          width: _size.width,
                          height: 150.h,
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              theme.primaryColor.withOpacity(.3),
                              Colors.white.withOpacity(.2),
                            ],
                          )),
                        ),
                        Positioned(
                          top: 80.h,
                          left: 0,
                          right: 0,
                          child: SizedBox(
                              width: _size.width,
                              height: _size.width,
                              child: const AdsSlider()),
                        ),
                        _appBar(context),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const VerificationStatusNotice(),
                        Gap(20.h),
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: Text(
                            AppLocalizations.of(context)?.recentTransactions ??
                                'Recent Transactions',
                            style: theme.semiBoldTxt,
                          ),
                        ),
                        Gap(5.h),
                        ValueListenableBuilder(
                          valueListenable: transferService.trxNotifier,
                          builder: (_, __, ___) => _recentTransaction(),
                        ),
                      ],
                    ),
                  ),
                  Gap(40.h)
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _appBar(BuildContext context) {
    return Positioned(
      top: 45.h,
      left: 0,
      right: 0,
      child: Row(
        children: [
          Gap(20.w),
          InkWell(
              onTap: () {
                NavState.jumpPage(4);
              },
              child: const ProfilePic()),
          Gap(10.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppLocalizations.of(context)?.hi ?? 'Hi'}, ${userService.userDetails.firstname}',
                style: theme.semiBoldTxt.copyWith(fontSize: 16.sp),
              ),
              Text(
                AppLocalizations.of(context)?.welcome ?? 'Welcome',
                style: theme.regularTxt
                    .copyWith(fontSize: 15.sp, color: Colors.grey.shade700),
              )
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: Badge(
              child: Icon(
                Icons.notifications,
                color: Colors.grey.shade800,
                size: 30.r,
              ),
            ),
          ),
          Gap(20.w)
        ],
      ),
    );
  }

  Widget _recentTransaction() {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 200.h, minWidth: _size.width),
      child: FutureBuilder(
        future: transferService.getTransactionHistory('page=0&limit=3'),
        builder: (context, snapshot) {
          var result = snapshot.data;

          if (result is SuccessState) {
            List<TransactionData> transactions = result.value;

            if (transactions.isEmpty) {
              return Center(
                child: NoData(
                  callback: () {
                    setState(() {});
                  },
                  msg: AppLocalizations.of(context)?.noTransactionsYet ??
                      "You don't have any transactions yet",
                ),
              );
            }

            return Column(
              children: transactions
                  .map((e) => TransactionHistoryItem(
                      item: TransactionResponse(data: e)))
                  .toList(),
            );
          } else if (result is ErrorState) {
            return LoadingError(
              callback: () {
                setState(() {});
              },
              msg: result.msg,
            );
          }

          return const Column(
            children: [
              TransactionHistoryItemLoading(),
              TransactionHistoryItemLoading(),
              TransactionHistoryItemLoading(),
            ],
          );
        },
      ),
    );
  }
}
