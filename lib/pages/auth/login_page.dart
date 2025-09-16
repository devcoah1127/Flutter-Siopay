import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:local_auth/local_auth.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/nav.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/auth/forgot_password.dart';
import 'package:siopay/pages/auth/signup_page.dart';
import 'package:siopay/res/hive_keys.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/logo.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class LoginPageStrings {
  static const signIn = 'Sign in';
  static const welcome = 'Welcome, sign in to proceed';
  static const email = 'Email';
  static const enterEmail = 'Enter email';
  static const invalidEmail = 'Invalid email';
  static const password = 'Password';
  static const enterPassword = 'Enter password';
  static const forgotPassword = 'Forgot Password?';
  static const login = 'Login';
  static const iAmNewHere = 'I am new here!';
  static const registerAccount = ' Register Account';
  static const authenticateToLogin = 'Authenticate to login';
  static const signingIn = 'Signing in. Please wait...';
}

/// A login screen that allows users to sign in with email and password, and optionally with biometrics.
///
/// Displays fields for email and password, a login button, a forgot password link, and a registration link.
/// If biometrics are available and enabled, a fingerprint login option is shown.
class LoginPage extends StatefulWidget {
  /// Creates a [LoginPage] widget.
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// State for [LoginPage]. Handles form validation, login logic, and biometric authentication.
class _LoginPageState extends State<LoginPage> {
  late LocalAuthentication localAuthentication;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController userController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  var validationMode = AutovalidateMode.disabled;
  List<c.Countries> fromcountries = [];

  bool obscured = true;

  bool useBiometrics = false;

  @override
  void initState() {
    super.initState();

    localAuthentication = LocalAuthentication();
    // userController.text = 'test@gmail.com';
    // passwordController.text = '123456789';
    _checkBio();
    getAllCountries();
  }

  /// Checks if biometric authentication is available and enabled, and updates the state accordingly.
  _checkBio() async {
    try {
      // Use safe Hive utility function
      final canBioLogin = getHiveValue<bool>(HiveKeys.cache, 'can_bio_login',
              defaultValue: false) ??
          false;
      useBiometrics = canBioLogin && await Utils.canUseBiometrics();

      WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
        setState(() {});

        if (useBiometrics) {
          bool didAuthenticate = await localAuthentication.authenticate(
              localizedReason:
                  AppLocalizations.of(context)?.authenticateToLogin ??
                      LoginPageStrings.authenticateToLogin,
              options: const AuthenticationOptions(biometricOnly: true));

          if (didAuthenticate) {
            _login(context, true);
          }
        }
      });
    } catch (e) {
      // If there's any error accessing Hive, default to no biometrics
      useBiometrics = false;
      setState(() {});
    }
  }

  Future<void> getAllCountries() async {
    // Ensure services are initialized before making API calls
    try {
      // Wait a bit to ensure services are ready
      await Future.delayed(const Duration(milliseconds: 200));

      if (!mounted) return;

      final result = await transferService.getCountries();

      if (!mounted) return;

      if (result is SuccessState) {
        fromcountries = result.value.data.countries;
        setState(() {});
      } else if (result is ErrorState) {}
    } catch (e, stack) {
      if (!mounted) return;
      // Log error but don't crash the app
      print('Error loading countries: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
        value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark),
        child: Scaffold(
          body: Consumer<LocalizationService>(
            builder: (context, localizationService, child) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Gap(82.h),

                      Align(
                          alignment: Alignment.center,
                          child: Logo(
                            width: 250.w,
                            height: 70.h,
                          )),
                      Gap(50.h),
                      Text(
                        AppLocalizations.of(context)?.signIn ??
                            LoginPageStrings.signIn,
                        style: theme.boldTxt.copyWith(
                            fontWeight: FontWeight.w800, fontSize: 32.sp),
                      ),
                      Gap(12.h),
                      Text(
                        AppLocalizations.of(context)?.welcomeSignIn ??
                            LoginPageStrings.welcome,
                        style: theme.boldTxt.copyWith(
                            color: Colors.grey.shade800, fontSize: 16.sp),
                      ),
                      Gap(65.h),

                      ///USER FIELD
                      TextFormField(
                        controller: userController,
                        keyboardType: TextInputType.emailAddress,
                        enableSuggestions: true,
                        textInputAction: TextInputAction.next,
                        style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                        decoration: theme.formDeco.copyWith(
                            labelText: AppLocalizations.of(context)?.email ??
                                LoginPageStrings.email,
                            prefixIcon: const Icon(
                              Icons.person_outline_rounded,
                            ),
                            filled: true,
                            fillColor: Colors.grey.withOpacity(.3)),
                        autovalidateMode: validationMode,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return AppLocalizations.of(context)?.enterEmail ??
                                LoginPageStrings.enterEmail;
                          }

                          if (!Utils.isEmail(val)) {
                            return AppLocalizations.of(context)?.invalidEmail ??
                                LoginPageStrings.invalidEmail;
                          }

                          return null;
                        },
                      ),
                      Gap(20.h),

                      ///PASSWORD FIELD
                      TextFormField(
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.done,
                        style: theme.mediumTxt.copyWith(fontSize: 15.sp),
                        obscureText: obscured,
                        obscuringCharacter: '*',
                        decoration: theme.formDeco.copyWith(
                            labelText: AppLocalizations.of(context)?.password ??
                                LoginPageStrings.password,
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                            ),
                            suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscured = !obscured;
                                  });
                                },
                                icon: Icon(obscured
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined)),
                            filled: true,
                            fillColor: Colors.grey.withOpacity(.3)),
                        autovalidateMode: validationMode,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return AppLocalizations.of(context)
                                    ?.enterPassword ??
                                LoginPageStrings.enterPassword;
                          }

                          return null;
                        },
                        onFieldSubmitted: (v) {
                          _login(context, false);
                        },
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            push(context, ForgotPasswordScreen());
                          },
                          child: Text(
                              AppLocalizations.of(context)?.forgotPassword ??
                                  LoginPageStrings.forgotPassword,
                              style: theme.regularTxt
                                  .copyWith(color: Colors.grey)),
                        ),
                      ),
                      Gap(70.h),

                      ///BTNs
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                _login(context, false);
                              },
                              style: theme.priBtnStyle,
                              child: Center(
                                  child: Text(
                                      AppLocalizations.of(context)?.login ??
                                          LoginPageStrings.login,
                                      style: theme.semiBoldTxt.copyWith(
                                          fontSize: 20.sp,
                                          color: Colors.white))),
                            ),
                          ),
                          if (useBiometrics)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Gap(12.w),
                                Container(
                                  width: 50.w,
                                  height: 63.h,
                                  decoration: BoxDecoration(
                                      color: theme.primaryColor.withOpacity(.3),
                                      borderRadius:
                                          BorderRadius.circular(36.r)),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(36.r),
                                    onTap: () async {
                                      bool didAuthenticate =
                                          await localAuthentication.authenticate(
                                              localizedReason: AppLocalizations
                                                          .of(context)
                                                      ?.authenticateToLogin ??
                                                  LoginPageStrings
                                                      .authenticateToLogin,
                                              options:
                                                  const AuthenticationOptions(
                                                      biometricOnly: true));

                                      if (didAuthenticate) {
                                        _login(context, true);
                                      }
                                    },
                                    child: Center(
                                      child: Icon(
                                        Icons.fingerprint_outlined,
                                        color: theme.primaryColor,
                                        size: 40.r,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                        ],
                      ),
                      Gap(70.h),
                      Align(
                          alignment: Alignment.center,
                          child: InkWell(
                            onTap: () {
                              push(context, const SignupPage());
                            },
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)?.iAmNewHere ??
                                        LoginPageStrings.iAmNewHere,
                                    style: theme.regularTxt.copyWith(
                                        fontSize: 15.sp,
                                        color: Colors.grey.shade600),
                                  ),
                                  Text(
                                    " ${AppLocalizations.of(context)?.registerAccount ?? LoginPageStrings.registerAccount}",
                                    style: theme.mediumTxt.copyWith(
                                        fontSize: 15.sp,
                                        color: theme.primaryColor),
                                  ),
                                ]),
                          )),
                      Gap(20.h)
                    ],
                  ),
                ),
              );
            },
          ),
        ));
  }

  /// Attempts to log in the user with the provided credentials or with biometrics.
  ///
  /// If [bioLogin] is true, skips form validation and logs in with biometrics.
  /// Otherwise, validates the form and logs in with email and password.
  Future<void> _login(BuildContext context, bool bioLogin) async {
    // Unfocus all text fields
    FocusScope.of(context).unfocus();

    if (!bioLogin && !_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    final pr = showPr(context,
        msg: AppLocalizations.of(context)?.signingIn ??
            LoginPageStrings.signingIn);

    try {
      if (bioLogin) {
        await Future.delayed(const Duration(seconds: 2));
        await userService.initUserDetails();
        pr.hide();
        _navigateToHome();
        return;
      }

      final req = {
        'email': userController.text.trim(),
        'password': passwordController.text.trim()
      };

      final result = await auth.signIn(req);

      if (result is SuccessState) {
        await userService.initUserDetails();
        // Get current language code from localization service
        final currentLanguage =
            Provider.of<LocalizationService>(context, listen: false)
                .getCurrentLanguageCode();
        await auth.postLanguage({'language': currentLanguage});
        pr.hide();
        _navigateToHome();
      } else if (result is ErrorState) {
        pr.hide();
        showAlert(context: context, msg: result.msg);
      } else {
        pr.hide();
        showAlert(
            context: context,
            msg: AppLocalizations.of(context)?.somethingWentWrong ??
                "Unknown error occurred. Please try again.");
      }
    } catch (e) {
      pr.hide();
      showAlert(
          context: context,
          msg: AppLocalizations.of(context)?.somethingWentWrong ??
              "An error occurred. Please check your connection and try again.");
    }
  }

  /// Navigates to the main app home after successful login.
  void _navigateToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const Nav()),
      (route) => false,
    );
  }
}
