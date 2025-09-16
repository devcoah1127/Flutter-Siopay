import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:siopay/nav.dart';
import 'package:siopay/res/app_theme.dart';
import 'package:siopay/res/strings.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:siopay/services/auth_service.dart';
import 'package:siopay/services/beneficiaries_service.dart';
import 'package:siopay/services/transfer_service.dart';
import 'package:siopay/services/user_service.dart';
import 'package:siopay/services/verification_service.dart';

//sugars
AppTheme get theme => GetIt.I<AppTheme>();
AuthService get auth => GetIt.I<AuthService>();
UserService get userService => GetIt.I<UserService>();
DSVerificationService get kycService => GetIt.I<DSVerificationService>();
TransferService get transferService => GetIt.I<TransferService>();
BeneficiariesService get beneficiaryService => GetIt.I<BeneficiariesService>();

push(BuildContext context, Widget widget) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => widget));
}

Future<dynamic> pushWait(BuildContext context, Widget widget) async {
  return await Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => widget));
}

SimpleFontelicoProgressDialog showPr(BuildContext context,
    {bool dismissible = false, String? msg}) {
  final l10n = AppLocalizations.of(context)!;
  SimpleFontelicoProgressDialog dialog = SimpleFontelicoProgressDialog(
      context: context, barrierDimisable: dismissible);

  // Get screen width to prevent overflow
  final screenWidth = MediaQuery.of(context).size.width;
  final maxWidth = (screenWidth * 0.75)
      .clamp(200.0, 300.0); // Reduced width to prevent text overflow

  dialog.show(
    type: SimpleFontelicoProgressDialogType.hurricane,
    radius: 16.r,
    width: maxWidth,
    textAlign: TextAlign.center,
    textStyle: theme.mediumTxt
        .copyWith(fontSize: 12.sp, overflow: TextOverflow.ellipsis),
    horizontal: true,
    indicatorColor: theme.primaryColor,
    message: msg ?? l10n.processing,
  );

  return dialog;
}

/// Utility function to safely access Hive boxes
/// Returns the box if it's open, otherwise returns null
Box? getHiveBox(String boxName) {
  try {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box(boxName);
    }
    return null;
  } catch (e) {
    return null;
  }
}

/// Utility function to safely get value from Hive box
/// Returns the value if box is open, otherwise returns defaultValue
T? getHiveValue<T>(String boxName, String key, {T? defaultValue}) {
  try {
    final box = getHiveBox(boxName);
    if (box != null) {
      return box.get(key, defaultValue: defaultValue);
    }
    return defaultValue;
  } catch (e) {
    return defaultValue;
  }
}

/// Utility function to safely put value in Hive box
/// Returns true if successful, false otherwise
Future<bool> putHiveValue(String boxName, String key, dynamic value) async {
  try {
    final box = getHiveBox(boxName);
    if (box != null) {
      await box.put(key, value);
      return true;
    }
    return false;
  } catch (e) {
    return false;
  }
}

Future<dynamic> showAlert(
    {BuildContext? context,
    ArtSweetAlertType? type = ArtSweetAlertType.danger,
    String? msg,
    String? txt}) async {
  await ArtSweetAlert.show(
    context: context ?? NavState.baseContext,
    artDialogArgs: ArtDialogArgs(
        title: msg ?? Strings.sww,
        text: txt,
        type: type,
        confirmButtonColor: theme.primaryColor,
        sizeErrorIcon: 70.r,
        sizeSuccessIcon: 70.r,
        dialogDecoration: BoxDecoration(
          color:
              Theme.of(context ?? NavState.baseContext).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16.r),
        )),
  );
}
