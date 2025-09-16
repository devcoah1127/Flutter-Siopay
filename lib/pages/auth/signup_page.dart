import 'dart:convert';

import 'package:art_sweetalert/art_sweetalert.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:simple_fontellico_progress_dialog/simple_fontico_loading.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/service_model.dart' as c;
import 'package:siopay/network/network_client.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/network/request_type.dart';
import 'package:siopay/pages/auth/login_page.dart';
import 'package:siopay/pages/auth/otp_screen.dart';
import 'package:siopay/pages/home/privacy_policy_page.dart';
import 'package:siopay/res/hive_keys.dart';
import 'package:siopay/res/strings.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/form/form_label.dart';
import 'package:siopay/widgets/loading_error.dart';
import 'package:siopay/widgets/logo.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:siopay/models/country.dart' as c;
import 'package:url_launcher/url_launcher.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  NetworkResult fromCountryResult = NetworkResult.loading('');
  NetworkResult toCountryResult = NetworkResult.loading('');
  FeeDataModel? feeDataModel;

  final _formKey = GlobalKey<FormState>();
  var validationMode = AutovalidateMode.disabled;
  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final passConfirmController = TextEditingController();
  final referralController = TextEditingController();
  var phoneCountry = '+39';
  String sendingCountry = 'IT';

  bool obscure = true, referral = false, agreed = false;

  List<c.Countries> fromCountries = [];

  @override
  void initState() {
    super.initState();

    _getData();
  }

  _getData() async {
    // setState(() {
    //   fromCountryResult = NetworkResult.loading('');
    // });

    fromCountryResult = await transferService.getCountries();

    if (fromCountryResult is SuccessState) {
      fromCountries = (fromCountryResult as SuccessState).value.data.countries;
    }

    if (mounted) {
      setState(() {});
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
            return SizedBox.expand(
              child: _body(context),
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    // if (fromCountryResult is LoadingState) {
    //   return const Center(
    //     child: CircularProgressIndicator(),
    //   );
    // }

    if (fromCountryResult is ErrorState) {
      return LoadingError(
        callback: _getData,
        msg: "Error Encountered While Loading Form",
      );
    }

    List<Country> countries1 = fromCountries
        .where((name) => name != null) // Remove nulls
        .map((name) => Country(
              name: (name.name ?? ""),
              flag: name.emoji ?? "",
              code: (name.iso2 ?? "").replaceAll("+", ""),
              dialCode: (name.phonecode ?? "").replaceAll("+", ""),
              nameTranslations: {},
              minLength: 0,
              maxLength: 10,
            )) // Convert to Country
        .toList();
    return SingleChildScrollView(
      padding: theme.screenPadding,
      physics: theme.bouncingPhysics,
      child: Form(
        key: _formKey,
        autovalidateMode: validationMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(10.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: 30.r,
                ),
              ),
            ),
            Align(
                alignment: Alignment.center,
                child: Logo(
                  width: 200.w,
                  height: 60.h,
                )),
            Gap(10.h),
            Align(
              alignment: Alignment.center,
              child: Text(
                AppLocalizations.of(context)?.register ?? 'Register',
                style: theme.boldTxt.copyWith(fontSize: 30.sp),
              ),
            ),
            Gap(40.h),

            ///NAME FIELD
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FormLabel(
                          label: AppLocalizations.of(context)?.firstName ??
                              'First Name'),
                      TextFormField(
                        controller: firstnameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        enableSuggestions: true,
                        style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                        decoration: theme.formDeco.copyWith(
                            prefixIcon: Icon(
                              Icons.person,
                              color: theme.primaryColor,
                            ),
                            hintText: AppLocalizations.of(context)?.firstName ??
                                'First name'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return AppLocalizations.of(context)?.enterName ??
                                'Enter name';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FormLabel(
                          label: AppLocalizations.of(context)?.lastName ??
                              'Last Name'),
                      TextFormField(
                        controller: lastnameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        enableSuggestions: true,
                        style: theme.mediumTxt.copyWith(fontSize: 16.sp),
                        decoration: theme.formDeco.copyWith(
                            prefixIcon: Icon(
                              Icons.person,
                              color: theme.primaryColor,
                            ),
                            hintText: AppLocalizations.of(context)?.lastName ??
                                'Last name'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return AppLocalizations.of(context)
                                    ?.enterLastName ??
                                'Enter last name';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Gap(20.h),

            ///EMAIL FIELD
            FormLabel(label: AppLocalizations.of(context)?.email ?? 'Email'),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: theme.mediumTxt,
              decoration: theme.formDeco
                  .copyWith(floatingLabelStyle: theme.semiBoldTxt),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter email';
                }

                if (!Utils.isEmail(val)) {
                  return 'Invalid email';
                }

                return null;
              },
            ),
            Gap(20.h),

            ///PHONE FIELD
            FormLabel(
                label: AppLocalizations.of(context)?.phoneNumber ??
                    'Phone Number'),
            IntlPhoneField(
              controller: phoneController,
              textInputAction: TextInputAction.next,
              style: theme.mediumTxt,
              decoration: theme.formDeco.copyWith(
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  floatingLabelStyle:
                      theme.semiBoldTxt.copyWith(color: theme.primaryColor)),
              countries: countries1.isEmpty ? countries : countries1,
              autovalidateMode: validationMode,
              validator: (v) {
                if (v == null || v.number.isEmpty) {
                  return AppLocalizations.of(context)?.enterPhoneNumber ??
                      'Enter Phone number';
                }

                if (!v.isValidNumber()) {
                  return AppLocalizations.of(context)?.invalidPhoneNumber ??
                      'Invalid phone number';
                }

                return null;
              },
              initialCountryCode: 'IT',
              onChanged: (v) {
                phoneCountry = v.countryCode;
              },
              onCountryChanged: (c) {
                phoneCountry = '+${c.dialCode}';
                sendingCountry = c.code;
              },
            ),
            Gap(5.h),

            ///PASSWORD FIELD
            FormLabel(
                label: AppLocalizations.of(context)?.password ?? 'Password'),
            TextFormField(
              controller: passwordController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              style: theme.mediumTxt,
              obscureText: obscure,
              decoration: theme.formDeco.copyWith(
                  floatingLabelStyle:
                      theme.semiBoldTxt.copyWith(color: theme.primaryColor),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscure = !obscure;
                      });
                    },
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.r,
                    ),
                  )),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter password';
                }

                if (val.length < 6) {
                  return AppLocalizations.of(context)?.passwordMinLength ??
                      'Password must be at least 6 characters';
                }

                return null;
              },
            ),
            Gap(20.h),

            ///PASSWORD FIELD
            FormLabel(
                label: AppLocalizations.of(context)?.confirmPassword ??
                    'Confirm Password'),
            TextFormField(
              controller: passConfirmController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              style: theme.mediumTxt,
              obscureText: obscure,
              decoration: theme.formDeco.copyWith(
                  floatingLabelStyle:
                      theme.semiBoldTxt.copyWith(color: theme.primaryColor),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscure = !obscure;
                      });
                    },
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.r,
                    ),
                  )),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return AppLocalizations.of(context)?.confirmPasswordText ??
                      'Confirm password';
                }

                if (val != passwordController.text.trim()) {
                  return AppLocalizations.of(context)?.passwordsDoNotMatch ??
                      'Password do not match';
                }

                return null;
              },
            ),
            Gap(20.h),

            ///REFERRAL
            Row(
              children: [
                Checkbox(
                  value: referral,
                  onChanged: (v) {
                    setState(() {
                      referral = !referral;
                    });
                  },
                ),
                Gap(5.w),
                Expanded(
                    child: referral
                        ? TextFormField(
                            controller: referralController,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            style: theme.mediumTxt,
                            decoration: theme.formDeco.copyWith(
                                labelText: AppLocalizations.of(context)
                                        ?.referralCode ??
                                    'Referral Code',
                                floatingLabelStyle: theme.semiBoldTxt),
                          )
                        : Text(
                            AppLocalizations.of(context)?.haveReferralCode ??
                                'Do you have a referral code?',
                            style: theme.mediumTxt
                                .copyWith(color: Colors.grey.shade700),
                          )),
              ],
            ),
            Gap(20.h),

            ///T&C
            Row(
              children: [
                Checkbox(
                  value: agreed,
                  onChanged: (v) {
                    setState(() {
                      agreed = !agreed;
                    });
                  },
                ),
                Gap(5.w),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                        text: AppLocalizations.of(context)
                                ?.createAccountAgreement ??
                            'By creating account, you have read and agree to our ',
                        style: theme.regularTxt,
                        children: [
                          TextSpan(
                              text: AppLocalizations.of(context)
                                      ?.termsAndConditions ??
                                  'Terms and Conditions',
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  // Your click handler here

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PrivacyPolicyPage(
                                        title: 'Terme and conditions',
                                      ),
                                    ),
                                  );
                                },
                              style: theme.regularTxt.copyWith(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.blue)),
                          TextSpan(
                              text:
                                  ' ${AppLocalizations.of(context)?.and ?? 'and'} ',
                              style: theme.regularTxt),
                          TextSpan(
                              text:
                                  AppLocalizations.of(context)?.privacyPolicy ??
                                      'Privacy Policy',
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  // Your click handler here

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PrivacyPolicyPage(
                                        title: 'policy',
                                      ),
                                    ),
                                  );
                                },
                              style: theme.regularTxt.copyWith(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.blue)),
                          TextSpan(text: '.', style: theme.regularTxt),
                        ]),
                  ),
                ),
              ],
            ),
            Gap(20.h),

            TextButton(
              onPressed: () {
                if (agreed) {
                  _register(context);
                }
              },
              style: theme.priBtnStyle.copyWith(
                  backgroundColor: MaterialStatePropertyAll(
                      agreed ? theme.primaryColor : Colors.grey)),
              child: SizedBox(
                width: double.infinity,
                height: theme.kBtnHeight,
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)?.createAccount ??
                        'Create Account',
                    style: theme.semiBoldTxt.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
            Gap(50.h)
          ],
        ),
      ),
    );
  }

  _register(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        validationMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    SimpleFontelicoProgressDialog pr = showPr(context,
        msg: AppLocalizations.of(context)?.registeringPleaseWait ??
            'Registering. Please wait...');

    var req = {
      "name": "${firstnameController.text.trim()} ",
      "lname": lastnameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": phoneCountry + phoneController.text.trim(),
      "password": passwordController.text.trim(),
      "password_confirmation": passConfirmController.text.trim(),
      'country_code': sendingCountry,
      'referral_code': referral ? referralController.text.trim() : null
    };

    NetworkResult result = await auth.signUp(req);
    pr.hide();

    if (result is SuccessState) {
      await Hive.box(HiveKeys.cache).put('can_bio_login', false);
      // await showAlert(
      //     context: context,
      //     msg: 'Registration Successful',
      //     type: ArtSweetAlertType.success);

      // Navigator.of(context).pushAndRemoveUntil(
      //   MaterialPageRoute(builder: (_) =>  OtpScreen()), (route) => false,
      // );

      _resetPassword(context, emailController.text.trim());
    } else {
      showAlert(context: context, msg: (result as ErrorState).msg);
    }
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
      // Get current language code from localization service
      final currentLanguage =
          Provider.of<LocalizationService>(context, listen: false)
              .getCurrentLanguageCode();
      await auth.postLanguage({'language': currentLanguage});

      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
              builder: (_) => OtpScreen(
                    email: email,
                  )),
          (route) => false);
    } else {
      pr.hide();
      showAlert(context: context, msg: (result as ErrorState).msg);
    }
  }
}
// InkWell(
//                     onTap: () {
//                       // launchUrl(Uri.parse(Strings.privacyUrl));

//                       Navigator.push(
//   context,
//   MaterialPageRoute(
//     builder: (context) => PrivacyPolicyPage(
//       title: ,,
//     ),
//   ),
// );
//                     },
//                     child:
