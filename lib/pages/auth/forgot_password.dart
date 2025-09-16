import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/auth/change_password_screen.dart';
import 'package:siopay/pages/auth/otp_screen.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;

  void _sendResetLink() {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text;
      // Simulate password reset

      _resetPassword(context, email);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(AppLocalizations.of(context)?.forgotPassword ??
              "Forgot Password")),
      body: Consumer<LocalizationService>(
        builder: (context, localizationService, child) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 30.sp,
                  ),
                  Text(
                    AppLocalizations.of(context)?.enterEmailToReset ??
                        "Enter your email address to reset your password",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 24),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    enableSuggestions: true,
                    textInputAction: TextInputAction.next,
                    style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                    decoration: theme.formDeco.copyWith(
                        labelText:
                            AppLocalizations.of(context)?.email ?? 'Email',
                        prefixIcon: const Icon(
                          Icons.email,
                        ),
                        filled: true,
                        fillColor: Colors.grey.withOpacity(.3)),
                    autovalidateMode: validationMode,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return AppLocalizations.of(context)?.enterEmail ??
                            'Enter email';
                      }

                      if (!Utils.isEmail(val)) {
                        return AppLocalizations.of(context)?.invalidEmail ??
                            'Invalid email';
                      }

                      return null;
                    },
                  ),
                  SizedBox(height: 30),
                  TextButton(
                    onPressed: _sendResetLink,
                    style: theme.priBtnStyle,
                    child: Center(
                        child: Text(
                            AppLocalizations.of(context)?.sendEmail ??
                                'Send Email',
                            style: theme.semiBoldTxt.copyWith(
                                fontSize: 20.sp, color: Colors.white))),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  _resetPassword(BuildContext context, String email) async {
    SimpleFontelicoProgressDialog pr = showPr(context,
        msg: AppLocalizations.of(context)?.processingPleaseWait ??
            "Processing Please wait...");
    var req = {
      'email': _emailController.text.trim(),
    };

    NetworkResult result = await auth.forgetPassword(req);

    if (result is SuccessState) {
      await userService.initUserDetails();
      pr.hide();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)?.otpResetLinkSent(email) ??
                    "Otp reset link sent to $email")),
      );
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
              builder: (_) => ResetPasswordScreen(
                    email: email,
                  )),
          (route) => false);
    } else {
      pr.hide();
      showAlert(context: context, msg: (result as ErrorState).msg);
    }
  }
}
