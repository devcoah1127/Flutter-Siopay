import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/res/assets.dart';

class NoData extends StatelessWidget {
  const NoData({Key? key, this.width, this.msg, required this.callback}) : super(key: key);
  final double? width;
  final String? msg;
  final VoidCallback callback;


  @override
  Widget build(BuildContext context) {

    Size size = MediaQuery.of(context).size;

    return Center(
      child: SizedBox(
        width: width??size.width*.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              Assets.imgNoData,
              fit: BoxFit.contain,
              width: width??size.width*.8,
              height: width??size.width*.8,
            ),
            Gap(20.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16.r)
              ),
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Text(
                msg??'No Results',
                style: theme.mediumTxt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}