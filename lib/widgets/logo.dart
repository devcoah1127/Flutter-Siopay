import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:siopay/res/assets.dart';

class Logo extends StatelessWidget {
  const Logo({Key? key, this.width, this.height, this.color}) : super(key: key);
  final double? width;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) {

    return Image.asset(
      Assets.imgLogoNoBg,
      width: width??129.w,
      height: height??38.33.h,
      color: color,
    );

  }
}
