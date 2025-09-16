import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/res/assets.dart';
import 'package:siopay/l10n/app_localizations.dart';

class LoadingError extends StatelessWidget {
  const LoadingError({Key? key, this.width, this.msg, required this.callback})
      : super(key: key);
  final double? width;
  final String? msg;
  final VoidCallback callback;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Size size = MediaQuery.of(context).size;

    double width = this.width == null ? size.width * .5 : this.width!;
    if (width > 400) {
      width = 400;
    }

    return Center(
      child: SizedBox(
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              Assets.imgError,
              fit: BoxFit.cover,
              width: width,
              height: width,
            ),
            Gap(20.h),
            Container(
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(16.r)),
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Text(
                msg ?? '',
                style: theme.mediumTxt,
                softWrap: true,
                textAlign: TextAlign.center,
              ),
            ),
            Gap(20.h),
            TextButton(
                style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all(theme.primaryColor),
                    shape: MaterialStatePropertyAll(RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r)))),
                onPressed: () {
                  callback();
                },
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 4.h),
                  child: Text(
                    l10n.tryAgain,
                    style: theme.regularTxt.copyWith(color: Colors.white),
                  ),
                )),
            Gap(10.h),
          ],
        ),
      ),
    );
  }
}

class LoadingError2 extends StatelessWidget {
  const LoadingError2({Key? key, this.width, this.msg, required this.callback})
      : super(key: key);
  final double? width;
  final String? msg;
  final VoidCallback callback;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Size size = MediaQuery.of(context).size;

    double width = this.width == null ? size.width * .5 : this.width!;
    if (width > 400) {
      width = 400;
    }

    return Center(
      child: SizedBox(
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_rounded,
              color: Colors.red,
              size: 100.r,
            ),
            Gap(10.h),
            Container(
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(16.r)),
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Text(
                msg ?? '',
                style: theme.mediumTxt,
                softWrap: true,
                textAlign: TextAlign.center,
              ),
            ),
            Gap(20.h),
            TextButton(
                style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all(theme.primaryColor),
                    shape: MaterialStatePropertyAll(RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r)))),
                onPressed: () {
                  callback();
                },
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 4.h),
                  child: Text(
                    l10n.tryAgain,
                    style: theme.regularTxt.copyWith(color: Colors.white),
                  ),
                )),
            Gap(10.h),
          ],
        ),
      ),
    );
  }
}
