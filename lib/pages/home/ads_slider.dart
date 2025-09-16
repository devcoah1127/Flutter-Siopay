import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:carousel_slider/carousel_controller.dart' as control;

import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/ad.dart';
import 'package:siopay/network/network_result.dart';

class AdsSlider extends StatefulWidget {
  const AdsSlider({Key? key}) : super(key: key);

  @override
  State<AdsSlider> createState() => _AdsSliderState();
}

class _AdsSliderState extends State<AdsSlider> {
  final control.CarouselController _controller = control.CarouselController();
  final selected = ValueNotifier<int>(0);

  late Size _size;

  NetworkResult result = NetworkResult.loading('');

  Color indicatorColor = const Color(0xFF2D4D69);
  @override
  void initState() {
    super.initState();

    _getData();
  }

  _getData() async {
    setState(() {
      result = NetworkResult.loading('');
    });

    result = await transferService.getAds();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.of(context).size;

    if (result is SuccessState) {
      return ads(context, (result as SuccessState).value);
    }

    return Container();
  }

  Widget ads(BuildContext context, List<Ad> ads) {
    if (ads.isEmpty) return Container();

    return Align(
      alignment: Alignment.center,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Stack(
          children: [
            CarouselSlider.builder(
              itemCount: ads.length,
              carouselController: _controller,
              itemBuilder: (context, index, _) {
                return carouselItem(context, ads[index]);
              },
              options: CarouselOptions(
                height: _size.width * .8,
                disableCenter: true,
                enlargeCenterPage: false,
                viewportFraction: 1,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 10),
                onPageChanged: (index, reason) {
                  selected.value = index;
                },
              ),
            ),
            Positioned(
                bottom: 5.h,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<int>(
                  valueListenable: selected,
                  builder: (_, index, __) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: ads.asMap().entries.map((entry) {
                        return GestureDetector(
                          onTap: () => _controller.animateToPage(entry.key),
                          child: Container(
                            width: 7.r,
                            height: 7.r,
                            margin: const EdgeInsets.symmetric(
                                horizontal: 4.0, vertical: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == entry.key
                                  ? indicatorColor
                                  : Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ))
          ],
        ),
      ),
    );
  }

  Widget carouselItem(BuildContext context, Ad ad) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        color: Colors.grey.shade300,
        child: InkWell(
          onTap: () {},
          child: Stack(
            children: [
              Container(
                color: theme.primaryColor.withOpacity(.1),
                child: CachedNetworkImage(
                  imageUrl: ad.image,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => FadeShimmer(
                    width: double.infinity,
                    height: double.infinity,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                  errorWidget: (_, __, ___) {
                    return InkWell(
                      onTap: () {
                        setState(() {});
                      },
                      child: Center(
                        child: Icon(Icons.refresh, color: theme.primaryColor),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
