import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/auth/login_page.dart';

class ResetPasswordScreen extends StatefulWidget {
  String? email;

  ResetPasswordScreen({super.key, this.email});

  @override
  _ResetPasswordScreenState createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  void _resetPassword() {
    if (_formKey.currentState!.validate()) {
      // Perform password reset logic here
      _changePassword(context, widget.email ?? "");
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reset Password'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Gap(20.h),
              // OTP Field
              TextFormField(
                controller: otpController,
                keyboardType: TextInputType.number,
                style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                decoration: InputDecoration(
                  labelText: 'OTP',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(.3),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter OTP';
                  }
                  if (value.length != 4) {
                    return 'OTP must be 4 digits';
                  }
                  return null;
                },
              ),
              Gap(15.h),
              // New Password Field

              TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(.3),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'Enter at least 6 characters';
                  }
                  return null;
                },
              ),
              Gap(15.h),

              // Confirm Password Field
              TextFormField(
                controller: confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(.3),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() =>
                        _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                validator: (value) {
                  if (value != passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              Gap(20.h),

              // Submit Button

              TextButton(
                onPressed: _resetPassword,
                style: theme.priBtnStyle,
                child: Center(
                    child: Text('Reset Password',
                        style: theme.semiBoldTxt
                            .copyWith(fontSize: 20.sp, color: Colors.white))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _changePassword(BuildContext context, String email) async {
    SimpleFontelicoProgressDialog pr =
        showPr(context, msg: "Processing Please wait...");
    var req = {
      'email': email,
      'otp': otpController.text,
      'password': passwordController.text,
      'password_confirmation': confirmPasswordController.text
    };

    NetworkResult result = await auth.changePassword(req);

    if (result is SuccessState) {
      await userService.initUserDetails();
      pr.hide();

      await showAlert(
          context: context,
          msg: 'Password reset successfully!',
          type: ArtSweetAlertType.success);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } else {
      pr.hide();
      showAlert(context: context, msg: (result as ErrorState).msg);
    }
  }
}
