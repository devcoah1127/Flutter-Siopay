import 'package:countries_world_map/countries_world_map.dart';
import 'package:countries_world_map/data/maps/world_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/auth/already_have.dart';
import 'package:siopay/pages/auth/login_page.dart';

import 'package:siopay/res/assets.dart';
import 'package:siopay/models/country.dart' as c;
import 'package:siopay/services/localization_service.dart';
import 'package:siopay/l10n/app_localizations.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({Key? key}) : super(key: key);

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  bool showedBottom = false;

  late Size _size;

  final Map<String, Color> _countries = {'ng': Colors.green};
  List<c.Countries> fromcountries = [];
  NetworkResult countriesResult = NetworkResult.loading('');

  @override
  void initState() {
    super.initState();

    _getRecCountries();
    _getCountries();
    // _getAllCountries();
  }

  _getCountries() async {
    NetworkResult countriesResult = await transferService.getSendingCountries();

    if (countriesResult is SuccessState) {
      for (var e in countriesResult.value as List<c.Country>) {
        _countries.addAll({e.code.toLowerCase(): Colors.green});
      }
    }
  }

  _getRecCountries() async {
    NetworkResult countriesResult = await transferService.getRecCountries();

    if (countriesResult is SuccessState) {
      for (var e in countriesResult.value as List<c.Country>) {
        _countries.addAll({e.code.toLowerCase(): Colors.green.shade400});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.of(context).size;

    return AnnotatedRegion(
      value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: theme.primaryColor,
        body: SizedBox(
          width: _size.width,
          height: _size.height,
          child: Stack(fit: StackFit.expand, children: [
            Positioned(
              top: _size.height * .15,
              left: 0,
              right: 0,
              child: SizedBox(
                width: _size.width,
                height: _size.width,
                child: Center(
                  child: SimpleMap(
                    instructions: SMapWorld.instructions,
                    defaultColor: Colors.white,
                    colors: _countries,
                  ),
                ),
                // child: Zoom(
                //   key: UniqueKey(),
                //   backgroundColor: theme.primaryColor,
                //   canvasColor: theme.primaryColor,
                //   initTotalZoomOut: true,
                //   child: Center(
                //     child: SimpleMap(
                //       instructions: SMapWorld.instructions,
                //       defaultColor: Colors.white,
                //       colors: _countries,
                //     ),
                //   ),
                // ),
              ),
            ),
            _showBottom(context)
          ]),
        ),
      ),
    );
  }

  Widget _showBottom(BuildContext context) {
    return Positioned(
        bottom: 0,
        right: 0,
        left: 0,
        child: Container(
          width: _size.width,
          constraints: BoxConstraints(
            minHeight: 350.h,
            maxHeight: _size.height * 0.6,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24.r),
                topRight: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.only(left: 16.w, top: 16.h, right: 16.w),
          child: Consumer<LocalizationService>(
            builder: (context, localizationService, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(10.r)),
                  ),
                  Gap(20.h),
                  Text(
                    AppLocalizations.of(context)?.welcomeTo ?? 'Welcome to',
                    style: theme.regularTxt
                        .copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  Gap(16.h),
                  SizedBox(
                      width: _size.width * .8,
                      height: 60.h,
                      child: Image.asset(
                        Assets.imgLogoNoBg,
                        fit: BoxFit.contain,
                      )),
                  Gap(20.h),
                  TextButton(
                    onPressed: () {
                      push(context, const LoginPage());
                    },
                    style: theme.priBtnStyle.copyWith(
                        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r)))),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Gap(10.w),
                        Text(
                          AppLocalizations.of(context)?.getStarted ??
                              "Get Started",
                          style: theme.boldTxt
                              .copyWith(color: Colors.white, fontSize: 20.sp),
                        ),
                        Gap(20.w),
                        Icon(
                          Icons.arrow_forward,
                          size: 24.r,
                          color: Colors.white,
                        ),
                        Gap(10.w)
                      ],
                    ),
                  ),
                  Gap(8.h),
                  AlreadyHaveAccount(),
                  Gap(12.h),
                  // Language Selector
                  GestureDetector(
                      onTap: () {
                        _showLanguagePicker(context, localizationService);
                      },
                      child: Container(
                        width: _size.width * 0.8,
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            // Language Icon
                            Icon(
                              Icons.language,
                              size: 20.r,
                              color: theme.primaryColor,
                            ),
                            Gap(12.w),
                            // Current Language Display
                            Expanded(
                              child: Text(
                                localizationService.getCurrentLanguageName(),
                                style: theme.regularTxt.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ),
                            // Flag Icon (using language code)
                            Container(
                              width: 24.w,
                              height: 16.h,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(2.r),
                              ),
                              child: Center(
                                child: Text(
                                  localizationService
                                      .getCurrentLanguageCode()
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Gap(8.w),
                            // Dropdown Arrow
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 20.r,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                      )),
                  Gap(12.h),
                ],
              );
            },
          ),
        ));
  }

  void _showLanguagePicker(
      BuildContext context, LocalizationService localizationService) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50.w,
                height: 5.h,
                margin: EdgeInsets.only(top: 16.h),
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  AppLocalizations.of(context)?.selectLanguage ??
                      'Select Language',
                  style: theme.regularTxt.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...LocalizationService.supportedLocales.map((locale) {
                final isSelected = locale.languageCode ==
                    localizationService.getCurrentLanguageCode();
                return ListTile(
                  leading: Container(
                    width: 32.w,
                    height: 24.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Center(
                      child: Text(
                        locale.languageCode.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    localizationService.getLanguageName(locale.languageCode),
                    style: theme.regularTxt.copyWith(
                      fontSize: 16.sp,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    localizationService.getLanguageName(locale.languageCode,
                        inEnglish: true),
                    style: theme.regularTxt.copyWith(
                      fontSize: 12.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check_circle,
                          color: theme.primaryColor,
                          size: 24.r,
                        )
                      : null,
                  onTap: () {
                    localizationService.setLanguage(locale.languageCode);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
