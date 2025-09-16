import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/kyc_status.dart';
import 'package:siopay/pages/kyc/ds_kyc/ds_kyc_address_tab.dart';
import 'package:siopay/pages/kyc/ds_kyc/ds_kyc_face_tab.dart';
import 'package:siopay/pages/kyc/ds_kyc/ds_kyc_id_tab.dart';
import 'package:siopay/pages/kyc/ds_kyc/ds_kyc_info_tab.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/verification_status_notice.dart';
import 'package:siopay/l10n/app_localizations.dart';

class DSKycPage extends StatefulWidget {
  const DSKycPage({super.key});

  @override
  State<DSKycPage> createState() => _DSKycPageState();
}

class _DSKycPageState extends State<DSKycPage> {
  late Size _size;
  final ScrollController headerController = ScrollController();
  late PageController pageController = PageController(initialPage: 0);

  late KycStatus _kycStatus;

  int index = 0;

  @override
  void initState() {
    super.initState();

    _kycStatus = kycService.kycStatus;

    pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    headerController.dispose();
    pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: SizedBox(
        width: _size.width,
        height: _size.height,
        child: Column(
          children: [
            Container(
              height: 150.h,
              width: _size.width,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.primaryColor.withOpacity(.3),
                  Colors.white.withOpacity(.2),
                ],
              )),
              padding: EdgeInsets.only(
                  left: 20.r, top: 20.r, right: 20.r, bottom: 10.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Gap(30.h),
                  Row(
                    children: [
                      Text(
                        l10n.accountVerification,
                        style: theme.boldTxt.copyWith(
                            color: theme.primaryColor, fontSize: 26.sp),
                      ),
                      const Spacer(),
                      if (_kycStatus.rejected)
                        IconButton(
                          onPressed: () {
                            Utils.backdrop(
                              context,
                              SizedBox(
                                  height: 150.h,
                                  width: _size.width * .95,
                                  child: const VerificationStatusNotice(
                                    clickable: false,
                                  )),
                            );
                          },
                          icon: Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 30.r,
                          ),
                        )
                    ],
                  ),
                  const Spacer(),
                  SingleChildScrollView(
                    controller: headerController,
                    physics: theme.bouncingPhysics,
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 35.h,
                              width: 150.w,
                              child: Center(
                                child: AutoSizeText(
                                  l10n.personalInformation,
                                  style: theme.semiBoldTxt.copyWith(
                                      fontSize: 15.sp,
                                      color: index == 0
                                          ? Colors.black
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 35.h,
                              width: 100.w,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  l10n.selfie,
                                  style: theme.semiBoldTxt.copyWith(
                                      fontSize: 15.sp,
                                      color: index == 1
                                          ? Colors.black
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 35.h,
                              width: 120.w,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  l10n.idProof,
                                  style: theme.semiBoldTxt.copyWith(
                                      fontSize: 15.sp,
                                      color: index == 2
                                          ? Colors.black
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 35.h,
                              width: 150.w,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  l10n.proofOfAddress,
                                  style: theme.semiBoldTxt.copyWith(
                                      fontSize: 15.sp,
                                      color: index == 3
                                          ? Colors.black
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                            width: 130.w * 4,
                            child: LinearProgressIndicator(
                              color: theme.primaryColor,
                              minHeight: 7.h,
                              borderRadius: BorderRadius.circular(16.r),
                              value: index == 0
                                  ? 0.3
                                  : index == 1
                                      ? 0.5
                                      : index == 2
                                          ? 0.7
                                          : 1,
                              backgroundColor:
                                  theme.primaryColor.withOpacity(.2),
                            ))
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  DSKycInfoTab(
                    callback: _nextTab,
                    back: _prevTab,
                  ),
                  DSKycFaceTab(
                    next: _nextTab,
                    back: _prevTab,
                  ),
                  DSKycIdTab(next: _nextTab, back: _prevTab),
                  DSKycAddressTab(next: _nextTab, back: _prevTab),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  _nextTab({int? idx}) {
    index += 1;
    pageController.jumpToPage(index);
    if (index >= 2) {
      headerController.animateTo(400.w,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
    setState(() {});
  }

  _jumpTo(int idx) {
    index = idx;
    pageController.jumpToPage(index);
    if (index >= 2) {
      headerController.animateTo(400.w,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
    setState(() {});
  }

  _prevTab() {
    index -= 1;
    pageController.jumpToPage(index);
    if (index <= 2) {
      headerController.animateTo(50.w,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
    setState(() {});
  }
}
