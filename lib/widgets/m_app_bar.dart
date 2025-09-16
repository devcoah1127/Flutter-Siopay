import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:siopay/common.dart';

class MAppBar extends StatelessWidget {
  const MAppBar({super.key, this.title,this.leading, this.actions, this.bottom});
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {

    Size size = MediaQuery.sizeOf(context);

    return Container(
      width: size.width,
      decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.primaryColor.withOpacity(.5),
              Theme.of(context).scaffoldBackgroundColor.withOpacity(.1),
              //Colors.white.withOpacity(.2),
            ],
          )
      ),
      padding: EdgeInsets.only(left:20.r, top: 40.r, right: 20.r, bottom: 10.r),
      child: Row(
        //crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 1,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: leading??Container()
            ),
          ),
          Expanded(
            flex: 3,
            child: Center(
              child: Text(
                title??'',
                style: theme.semiBoldTxt,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions??[],
            ),
          ),
        ],
      ),
    );

  }
}
