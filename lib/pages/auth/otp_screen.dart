import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/auth/login_page.dart';

class OtpScreen extends StatefulWidget {
  String? email;

  OtpScreen({super.key, this.email});
  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpControllers = List.generate(4, (index) => TextEditingController());
  late FocusNode _focusNode;
  int _secondsRemaining = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsRemaining = 30;
    _canResend = false;
    Future.doWhile(() async {
      if (_secondsRemaining > 0) {
        await Future.delayed(Duration(seconds: 1));
        setState(() => _secondsRemaining--);
        return true;
      } else {
        setState(() => _canResend = true);
        return false;
      }
    });
  }

  void _resendOtp() {
    if (_canResend) {
      // Simulate OTP resend logic
      _resetPassword(context, widget.email ?? "");
      _startTimer();
    }
  }

  void _submitOtp() {
    final otp = _otpControllers.map((e) => e.text).join();
    if (otp.length == 4) {
      // Handle OTP submission
      _otpVerify(context, widget.email ?? "", otp);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter complete OTP')),
      );
    }
  }

  Widget _buildOtpField(int index) {
    return Container(
      width: 50,
      height: 50,
      child: TextField(
        controller: _otpControllers[index],
        keyboardType: TextInputType.numberWithOptions(signed: true),
        textAlign: TextAlign.center,
        maxLength: 1,
        style: TextStyle(fontSize: 24),
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
          contentPadding:
              const EdgeInsets.only(left: 15, right: 10, top: 8, bottom: 8),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _otpControllers.forEach((c) => c.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("OTP Verification")),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Enter the 4-digit OTP sent to your phone"),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, _buildOtpField),
            ),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _canResend
                      ? "Didn't get the code?"
                      : "Resend code in $_secondsRemaining sec",
                  style: TextStyle(color: Colors.grey),
                ),
                _canResend
                    ? TextButton(
                        onPressed: _canResend ? _resendOtp : null,
                        child: Text("Resend OTP"),
                      )
                    : SizedBox()
              ],
            ),
            SizedBox(height: 24),
            TextButton(
              onPressed: _submitOtp,
              style: theme.priBtnStyle,
              child: Center(
                  child: Text('Submit',
                      style: theme.semiBoldTxt
                          .copyWith(fontSize: 20.sp, color: Colors.white))),
            ),
          ],
        ),
      ),
    );
  }

  _resetPassword(BuildContext context, String email) async {
    SimpleFontelicoProgressDialog pr =
        showPr(context, msg: "Processing Please wait...");
    var req = {
      'email': email,
    };

    NetworkResult result = await auth.forgetPassword(req);

    if (result is SuccessState) {
      await userService.initUserDetails();
      pr.hide();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Otp reset link sent to $email")),
      );
    } else {
      pr.hide();
      showAlert(context: context, msg: (result as ErrorState).msg);
    }
  }

  _otpVerify(BuildContext context, String email, String otp) async {
    SimpleFontelicoProgressDialog pr =
        showPr(context, msg: "Processing Please wait...");
    var req = {
      'email': email,
      'otp': otp,
    };

    NetworkResult result = await auth.verifyOtp(req);

    if (result is SuccessState) {
      await userService.initUserDetails();
      pr.hide();

      await showAlert(
          context: context,
          msg: 'Registration Successful',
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
