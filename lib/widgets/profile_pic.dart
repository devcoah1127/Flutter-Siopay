import 'package:cached_network_image/cached_network_image.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:siopay/common.dart';
import 'package:siopay/utils/utils.dart';

class ProfilePic extends StatelessWidget {
  const ProfilePic({super.key, this.size});
  final double? size;

  @override
  Widget build(BuildContext context) {

    return Container(
      width: size??50.r,
      height: size??50.r,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular((size??50.r)/2),
        border: Border.all(
          color: theme.primaryColor,
          width: 2
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 4.r,
              spreadRadius: 4.r
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular((size??50.r)/2),
        child: CachedNetworkImage(
          imageUrl: 'https://img.freepik.com/free-psd/3d-illustration-human-avatar-profile_23-2150671142.jpg?size=626&ext=jpg&ga=GA1.1.796947773.1701064161&semt=sph',
          fit: BoxFit.cover,
          width: size??50.r,
          height: size??50.r,
          placeholder: (_,__) => FadeShimmer.round(
            size: size??50.r,
            baseColor: theme.shimmerBaseColor,
            highlightColor: theme.shimmerHighlight,
          ),
          errorWidget: (_,__,___) => Container(color: Colors.grey),
        ),
      ),
    );

  }

  /*
  ,
   */

}
