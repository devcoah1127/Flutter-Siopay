import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/kyc/ds_kyc/ds_kyc_page.dart';
import 'package:siopay/pages/kyc/kyc_intro.dart';
import 'package:siopay/pages/kyc/kyc_page.dart';
import 'package:siopay/l10n/app_localizations.dart';

class VerificationStatusNotice extends StatelessWidget {
  const VerificationStatusNotice({Key? key, this.clickable = true})
      : super(key: key);
  final bool clickable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: userService.getKycStatus(),
      builder: (context, snapshot) {
        var result = snapshot.data;

        if (result is SuccessState) {
          KycStatus status = result.value;

          if (status.completed) return Container();

          double progress = 5;

          if (status.info) progress = 25;
          if (status.selfie) progress = 50;
          if (status.identity) progress = 70;
          if (status.address) progress = 99;
          if (status.completed) progress = 100;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Text(
                  l10n.update,
                  style: theme.mediumTxt,
                ),
              ),
              Gap(5.h),
              InkWell(
                onTap: () {
                  if (clickable) {
                    push(
                        context,
                        KycIntroPage(
                          kycStatus: status,
                        ));
                  }
                },
                child: status.rejected
                    ? _rejected(context, status)
                    : Container(
                        decoration: BoxDecoration(
                            color: status.address
                                ? Colors.amber.shade800
                                : Colors.redAccent,
                            borderRadius: BorderRadius.circular(12.r)),
                        padding: EdgeInsets.symmetric(
                            horizontal: 21.w, vertical: 21.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 55.r,
                              height: 55.r,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CircularProgressIndicator(
                                    color: Colors.white,
                                    backgroundColor:
                                        Colors.white.withOpacity(.3),
                                    strokeWidth: 7.0,
                                    value: progress / 100,
                                  ),
                                  Center(
                                      child: Text(
                                    '${progress.toInt()}%',
                                    style: theme.boldTxt.copyWith(
                                        color: Colors.white, fontSize: 16.sp),
                                  ))
                                ],
                              ),
                            ),
                            Gap(18.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AutoSizeText(
                                    status.address
                                        ? l10n.verificationInReview
                                        : l10n.completeVerification,
                                    style: theme.boldTxt.copyWith(
                                        color: Colors.white, fontSize: 16.sp),
                                    maxLines: 1,
                                  ),
                                  Gap(8.h),
                                  SizedBox(
                                    width: double.infinity,
                                    child: AutoSizeText(
                                      status.address
                                          ? l10n.verificationReviewMessage
                                          : l10n.verificationIncompleteMessage,
                                      style: theme.regularTxt
                                          .copyWith(color: Colors.white),
                                      textAlign: TextAlign.start,
                                      maxLines: 2,
                                    ),
                                  )
                                ],
                              ),
                            ),
                            if (clickable)
                              InkWell(
                                onTap: () {},
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                  size: 24.r,
                                ),
                              )
                          ],
                        ),
                      ),
              ),
            ],
          );
        }

        return Container();
      },
    );
  }

  Widget _rejected(BuildContext context, KycStatus status) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
          color: Colors.redAccent, borderRadius: BorderRadius.circular(12.r)),
      padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 21.h),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 55.r,
            height: 55.r,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  color: Colors.white,
                  backgroundColor: Colors.white.withOpacity(.3),
                  strokeWidth: 7.0,
                  value: 1,
                ),
                Center(
                    child: Icon(
                  Icons.warning_amber,
                  color: Colors.white,
                  size: 30.r,
                ))
              ],
            ),
          ),
          Gap(18.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AutoSizeText(
                  l10n.verificationRejected,
                  style: theme.boldTxt
                      .copyWith(color: Colors.white, fontSize: 16.sp),
                  maxLines: 1,
                ),
                Gap(8.h),
                SizedBox(
                  width: double.infinity,
                  child: AutoSizeText(
                    "${l10n.reason}: ${status.reason}",
                    style: theme.regularTxt.copyWith(color: Colors.white),
                    textAlign: TextAlign.start,
                    maxLines: 2,
                  ),
                )
              ],
            ),
          ),
          if (clickable)
            InkWell(
              onTap: () {},
              child: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 24.r,
              ),
            )
        ],
      ),
    );
  }
}
