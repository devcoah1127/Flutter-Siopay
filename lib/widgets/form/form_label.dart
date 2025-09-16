import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:siopay/common.dart';

class FormLabel extends StatelessWidget {
  const FormLabel({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        label,
        style: theme.regularTxt.copyWith(
          fontSize: 14.sp
        ),
      )
    );

  }
}
