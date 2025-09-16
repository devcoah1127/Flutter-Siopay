import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:siopay/common.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/res/strings.dart';

typedef FunctionRunner<T> = Future<NetworkResult> Function();

class Utils {
  Utils();

  static String genId(int length) {
    var char = '1234567890';

    Random rand = Random();

    String str = '';

    for (int i = 0; i < length; i++) {
      str += char[rand.nextInt(9)];
    }

    return str;
  }

  static int genIntId(int length) {
    var char = '1234567890';

    Random rand = Random();

    String str = '';

    for (int i = 0; i < length; i++) {
      str += char[rand.nextInt(9)];
    }

    return int.parse(str);
  }

  static String getCurrencySymbol({String? currency}) {
    var format = NumberFormat.simpleCurrency(name: currency ?? 'EUR');
    return format.currencySymbol;
  }

  static String formatCurrency(double number) {
    final numberFormat = NumberFormat("#,##0.00");
    return numberFormat.format(number);
  }

  static String formatCurrencyFull(double number, {String? currency}) {
    final numberFormat = NumberFormat("#,##0.00");
    return getCurrencySymbol(currency: currency) + numberFormat.format(number);
  }

  static String formatCurrencyFullRounded(double number, {String? currency}) {
    final numberFormat = NumberFormat("#,##0");
    return getCurrencySymbol(currency: currency) + numberFormat.format(number);
  }

  static String formatDate(String? str) {
    if (str == null) return '-';
    DateTime time = DateTime.parse(str);

    return DateFormat.yMMMMd().add_jm().format(time);
  }

  static String formatDateDayE(String? str) {
    if (str == null) return '-';
    DateTime time = DateTime.parse(str);

    return DateFormat.EEEE().format(time);
  }

  static String formatDateNoTime(String? str) {
    if (str == null) return '-';
    DateTime time = DateTime.parse(str);

    return DateFormat.yMMMMd().format(time);
  }

  static String formatDateNoTimeDD(String? str, {String format = 'dd MMM y'}) {
    if (str == null) return '-';
    DateTime time = DateTime.parse(str);

    return DateFormat(format).format(time);
  }

  static bool isPhone(String str) {
    Pattern pattern = r'(^(?:[+0]9)?[0-9]{11}$)';
    RegExp regExp = RegExp(pattern.toString());

    return (!regExp.hasMatch(str)) ? false : true;
  }

  static bool isEmail(String str) {
    Pattern pattern =
        r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
    RegExp regExp = RegExp(pattern.toString());
    return (!regExp.hasMatch(str)) ? false : true;
  }

  static String greet() {
    var hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Morning';
    }
    if (hour < 17) {
      return 'Afternoon';
    }
    return 'Evening';
  }

  static Future<NetworkResult> tryNCatch(FunctionRunner function) async {
    try {
      return await function();
    } on FormatException catch (_) {
      return NetworkResult.error(Strings.sw(1003));
    } on Exception catch (_) {
      return NetworkResult<String>.error(Strings.sww);
    }
  }

  static toast(
      {required String msg, BuildContext? context, bool isError = true}) {
    context ??= NavState.baseContext;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: theme.snackBg,
        behavior: SnackBarBehavior.floating,
        padding: const EdgeInsets.all(8),
        duration: const Duration(seconds: 2),
        content: Container(
          padding: const EdgeInsets.all(2.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Visibility(
                visible: isError,
                child: const Icon(Icons.error_outline,
                    size: 25.0, color: Colors.white),
              ),
              const SizedBox(width: 5.0),
              Expanded(
                child: Text(
                  msg,
                  maxLines: 2,
                  style: theme.regularTxt.copyWith(color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        )));
  }

  static Future<dynamic> showBottom(BuildContext context, Widget child,
      {bool dismissible = true, bool showHandler = true}) async {
    return await showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      isDismissible: dismissible,
      showDragHandle: showHandler,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
        topLeft: Radius.circular(16.r),
        topRight: Radius.circular(16.r),
      )),
      builder: (context) => SingleChildScrollView(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: child),
    );
  }

  static Future<bool> canUseBiometrics() async {
    var localAuthentication = LocalAuthentication();

    bool hasBiometrics = await localAuthentication.canCheckBiometrics;

    if (hasBiometrics) {
      List<BiometricType> availableBiometrics =
          await localAuthentication.getAvailableBiometrics();

      return availableBiometrics.contains(BiometricType.strong) ||
          availableBiometrics.contains(BiometricType.face);
    }

    return false;
  }

  static void viewPic(BuildContext context, String? url,
      {bool isFile = false}) {
    Size size = MediaQuery.of(context).size;

    Widget child = Container(
      width: size.width,
      height: size.width,
      color: Colors.black,
      child: url == null
          ? Center(
              child: Icon(
                Icons.person,
                color: Colors.grey,
                size: 50.r,
              ),
            )
          : isFile
              ? Image.file(
                  File(url),
                  fit: BoxFit.contain,
                )
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => FadeShimmer(
                    width: double.infinity,
                    height: double.infinity,
                    baseColor: theme.shimmerBaseColor,
                    highlightColor: theme.shimmerHighlight,
                  ),
                  errorWidget: (_, __, ___) => Center(
                    child: Icon(Icons.error_outline, color: theme.primaryColor),
                  ),
                ),
    );

    backdrop(context, child);
  }

  static Future<dynamic> backdrop(BuildContext context, Widget child,
      {VoidCallback? callback}) async {
    var result = await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
            child: Center(
                child: Material(color: Colors.transparent, child: child)),
          );
        });

    if (callback != null) {
      callback();
    } else {
      return result;
    }
  }

  static Map getCountryByAlpha2(String alpha) {
    return Strings.countries.firstWhere(
        (e) => e['alpha2'].toString().toLowerCase() == alpha.toLowerCase());
  }

  static Map getCountryByAlpha3(String alpha) {
    return Strings.countries.firstWhere(
        (e) => e['alpha3'].toString().toLowerCase() == alpha.toLowerCase());
  }
}

extension StringCasingExtension on String {
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String toTitleCase() => replaceAll(RegExp(' +'), ' ')
      .split(' ')
      .map((str) => str.toCapitalized())
      .join(' ');
}
