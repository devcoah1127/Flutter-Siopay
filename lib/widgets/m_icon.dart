import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MIcon extends StatelessWidget {
  const MIcon({super.key, required this.asset, this.size, this.background, this.color});
  final String asset;
  final double? size;
  final Color? background;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      child: SvgPicture.asset(
        asset,
        height: size??25.r,
        color: color,
      ),
    );
  }

}
