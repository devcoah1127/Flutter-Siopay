import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/kyc/ds_kyc/ds_kyc_page.dart';
import 'package:siopay/pages/kyc/kyc_page.dart';
import 'package:siopay/res/assets.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/l10n/app_localizations.dart';

class DSKycIntroTab extends StatefulWidget {
  const DSKycIntroTab({super.key, this.kycStatus});
  final KycStatus? kycStatus;

  @override
  State<DSKycIntroTab> createState() => _DSKycIntroTabState();
}

class _DSKycIntroTabState extends State<DSKycIntroTab> {
  late Size _size;
  late KycStatus _kycStatus;
  NetworkResult result = NetworkResult.loading('');

  @override
  void initState() {
    super.initState();

    if (widget.kycStatus != null) {
      _kycStatus = widget.kycStatus!;
      result = NetworkResult.success('');
    } else {
      _getData();
    }
  }

  _getData() async {
    setState(() {
      result = NetworkResult.loading('');
    });

    result = await userService.getKycStatus();

    if (result is SuccessState) {
      _kycStatus = (result as SuccessState).value;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.sizeOf(context);

    return Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.kyc,
            style: theme.boldTxt,
          ),
          centerTitle: true,
        ),
        body: _body(context));
  }

  Widget _body(BuildContext context) {
    if (result is LoadingState) {
      return const SizedBox.expand(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (result is ErrorState) {
      return LoadingError(
        callback: _getData,
        msg: (result as ErrorState).msg,
      );
    }

    if (!_kycStatus.info) {
      return _noVerification(context);
    }

    return _statusView(context);
  }

  Widget _statusView(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: theme.screenPadding,
      child: InkWell(
        onTap: () async {
          if (_kycStatus.rejected || !kycService.kycStatus.address) {
            await kycService.getKycStatus();
            push(context, const DSKycPage());
          }
        },
        child: Column(
          children: [
            Gap(_size.height * .1),
            SizedBox(
              child: Image.asset(
                Assets.imgKyc,
                fit: BoxFit.contain,
              ),
            ),
            Gap(20.h),
            Container(
              decoration: BoxDecoration(
                  color: _kycStatus.rejected
                      ? Colors.red
                      : _kycStatus.completed
                          ? Colors.green
                          : Colors.amber.shade800,
                  borderRadius: BorderRadius.circular(12.r)),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.w),
              child: Row(
                children: [
                  Icon(
                    _kycStatus.rejected
                        ? Icons.warning_amber
                        : _kycStatus.completed
                            ? Icons.verified_user
                            : Icons.timelapse,
                    color: Colors.white,
                    size: 30.r,
                  ),
                  Gap(15.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _kycStatus.completed
                            ? Text(l10n.verificationSuccessful,
                                style:
                                    theme.boldTxt.copyWith(color: Colors.white))
                            : _kycStatus.rejected
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.verificationRejected,
                                          style: theme.boldTxt
                                              .copyWith(color: Colors.white)),
                                      Gap(10.h),
                                      Text(
                                          "${l10n.reason}: \n${_kycStatus.reason ?? '--'}",
                                          style: theme.mediumTxt
                                              .copyWith(color: Colors.white)),
                                      Gap(10.h),
                                      Text(
                                        l10n.clickToTryAgain,
                                        style: theme.regularTxt.copyWith(
                                            color: Colors.white,
                                            fontSize: 13.sp),
                                      )
                                    ],
                                  )
                                : !kycService.kycStatus.address
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(l10n.incompleteInfo,
                                              style: theme.boldTxt.copyWith(
                                                  color: Colors.white)),
                                          Gap(10.h),
                                          Text(l10n.incompleteInfoMessage,
                                              style: theme.mediumTxt.copyWith(
                                                  color: Colors.white)),
                                          Gap(10.h),
                                          Text(
                                            l10n.clickToContinue,
                                            style: theme.regularTxt.copyWith(
                                                color: Colors.white,
                                                fontSize: 13.sp),
                                          )
                                        ],
                                      )
                                    : kycService.kycStatus.address
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(l10n.verificationInProgress,
                                                  style: theme.boldTxt.copyWith(
                                                      color: Colors.white)),
                                              Gap(10.h),
                                              Text(
                                                  l10n
                                                      .verificationInProgressMessage,
                                                  style: theme.mediumTxt
                                                      .copyWith(
                                                          color: Colors.white)),
                                            ],
                                          )
                                        : Container(),
                      ],
                    ),
                  ),
                  if (_kycStatus.rejected || !kycService.kycStatus.address)
                    Gap(15.w),
                  if (_kycStatus.rejected || !kycService.kycStatus.address)
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 25.r,
                    ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _noVerification(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: _size.width,
      height: _size.height,
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              child: Image.asset(
                Assets.imgKyc,
                fit: BoxFit.contain,
              ),
            ),
            Gap(20.h),
            Text(
              l10n.accountVerification,
              style: theme.boldTxt
                  .copyWith(color: theme.primaryColor, fontSize: 33.sp),
            ),
            Gap(30.h),
            Text(
              l10n.verificationDescription,
              style: theme.semiBoldTxt.copyWith(fontSize: 15.sp),
              textAlign: TextAlign.center,
            ),
            Gap(10.h),
            Text(
              l10n.verificationAccuracyNote,
              style: theme.regularTxt.copyWith(fontSize: 14.sp),
              textAlign: TextAlign.center,
            ),
            Gap(50.h),
            TextButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const KycPage()));
              },
              style: theme.priBtnStyle,
              child: SizedBox(
                height: theme.kBtnHeight,
                width: _size.width * .8,
                child: Center(
                  child: Text(
                    l10n.proceed,
                    style: theme.semiBoldTxt.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
            Gap(10.h),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                l10n.skipForLater,
                style: theme.mediumTxt
                    .copyWith(decoration: TextDecoration.underline),
              ),
            )
          ],
        ),
      ),
    );
  }
}
