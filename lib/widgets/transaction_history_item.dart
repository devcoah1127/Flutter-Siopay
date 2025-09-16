import 'package:auto_size_text/auto_size_text.dart';
import 'package:dart_countries/dart_countries.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/enums/transaction_status.dart';
import 'package:siopay/models/transaction.dart';
import 'package:siopay/pages/history/view_history.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/l10n/app_localizations.dart';

class TransactionHistoryItem extends StatelessWidget {
  TransactionHistoryItem({super.key, required this.item});
  final TransactionResponse item;
  final _dateFormatter = DateFormat('dd MMM yyyy, h:mm a');
  Color color = Colors.red;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
        child: InkWell(
            onTap: () {
              push(context, ViewHistoryPage(transaction: item));
            },
            child: item.type == "wallet_ledger"
                ? _transactionItem(item)
                : _topupItem(item.data!)

            // Row(
            //   children: [
            //     // CircleAvatar(
            //     //   radius: 20.r,
            //     //   backgroundColor: theme.primaryColor.withOpacity(.3),
            //     //   child: Center(
            //     //     child: Flag.fromString(
            //     //       item.receivingCountry ?? "",
            //     //       width: 25.r,
            //     //       height: 25.r,
            //     //     ),
            //     //   ),
            //     // ),
            //     Gap(15.w),
            //     Expanded(
            //       child: Column(
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: [
            //             Text(
            //               item.beneficiaryAccountName ?? " ",
            //               style: theme.semiBoldTxt.copyWith(fontSize: 16.sp),
            //               maxLines: 1,
            //               overflow: TextOverflow.ellipsis,
            //             ),
            //             Gap(5.h),
            //             Container(
            //               decoration: BoxDecoration(
            //                   borderRadius: BorderRadius.circular(6.r),
            //                   border: Border.all(color: color, width: .5)),
            //               padding: EdgeInsets.symmetric(horizontal: 8.w),
            //               child: Text(
            //                 item.status?.toMsg() ?? "",
            //                 style: theme.regularTxt
            //                     .copyWith(color: color, fontSize: 12.sp),
            //               ),
            //             ),
            //             Gap(5.h),
            //             AutoSizeText(
            //               Utils.formatDate(item.createdAt),
            //               style: theme.regularTxt.copyWith(
            //                   color: Colors.grey.shade700, fontSize: 12.sp),
            //               maxLines: 1,
            //             )
            //           ],
            //         ),
            //       ),
            //       Gap(10.w),
            //       Text(
            //         Utils.formatCurrencyFull(
            //             (item.amount ?? 0 - (item.fee ?? 0.0)) / 100,
            //             currency: currency),
            //         style: theme.boldTxt.copyWith(color: theme.primaryColor),
            //       )
            //     ],
            //   ),
            ),
      ),
    );
  }

  Widget _topupItem(TransactionData item) {
    final formattedDate = _dateFormatter.format(item.createdAt!);
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return ListTile(
          leading: item.service?.name == "Money Transfer"
              ? const Icon(Icons.send, color: Colors.teal)
              : const Icon(Icons.account_balance_wallet, color: Colors.blue),
          title: Text(item.service == null
              ? item.transectionType ?? ""
              : item.service?.name?.toTitleCase() ?? ""),
          subtitle: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.status}: ',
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
                  text: '\n${l10n.date}: $formattedDate',
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                ),
              ],
            ),
          ),
          trailing: Text('${item.amountInUsd} ${item.originCurrencyCode}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          isThreeLine: true,
        );
      },
    );
  }

  Widget _transactionItem(TransactionResponse item) {
    final formattedDate = item.createdAt != null
        ? _dateFormatter.format(item.data?.createdAt ?? DateTime.now())
        : '';
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return ListTile(
          leading: const Icon(Icons.receipt_long, color: Colors.orange),
          title: Text(item.data?.service == null
              ? item.data?.transactionType?.toTitleCase() ?? ""
              : item.data?.service?.name?.toTitleCase() ?? ""),
          subtitle: RichText(
              text: TextSpan(children: [
            TextSpan(
              text: '${l10n.status}: ',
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
              text: '\n${l10n.date}: $formattedDate',
              style: TextStyle(color: Colors.black87, fontSize: 14),
            )
          ])),
          trailing: Text('€${item.amount}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          isThreeLine: true,
        );
      },
    );
  }
}

class TransactionHistoryItemLoading extends StatelessWidget {
  const TransactionHistoryItemLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
        child: Row(
          children: [
            FadeShimmer.round(
              size: 40.r,
              baseColor: theme.shimmerBaseColor,
              highlightColor: theme.shimmerHighlight,
            ),
            Gap(23.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeShimmer(
                    width: 180.w,
                    height: 15.h,
                    radius: 5.r,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                  Gap(8.h),
                  FadeShimmer(
                    width: 50.w,
                    height: 10.h,
                    radius: 5.r,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                  Gap(8.h),
                  FadeShimmer(
                    width: 80.w,
                    height: 10.h,
                    radius: 5.r,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                ],
              ),
            ),
            Gap(10.w),
            FadeShimmer.round(
              size: 30.r,
              baseColor: theme.shimmerBaseColor,
              highlightColor: theme.shimmerHighlight,
            ),
          ],
        ),
      ),
    );
  }
}
