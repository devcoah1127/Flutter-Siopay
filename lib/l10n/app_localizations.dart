import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Siopay'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error. Check your network connection.'**
  String get networkError;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @receiveMoney.
  ///
  /// In en, this message translates to:
  /// **'Receive Money'**
  String get receiveMoney;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @recipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get recipient;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @scanQR.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQR;

  /// No description provided for @generateQR.
  ///
  /// In en, this message translates to:
  /// **'Generate QR Code'**
  String get generateQR;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequired;

  /// No description provided for @cameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to scan QR codes'**
  String get cameraPermission;

  /// No description provided for @storagePermission.
  ///
  /// In en, this message translates to:
  /// **'Storage permission is required to access photos'**
  String get storagePermission;

  /// No description provided for @contactPermission.
  ///
  /// In en, this message translates to:
  /// **'Contact permission is required to access contacts'**
  String get contactPermission;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid Email'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get invalidPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Password do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get invalidAmount;

  /// No description provided for @insufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get insufficientBalance;

  /// No description provided for @transactionSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Transaction completed successfully'**
  String get transactionSuccessful;

  /// No description provided for @transactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Transaction failed'**
  String get transactionFailed;

  /// No description provided for @confirmTransaction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Transaction'**
  String get confirmTransaction;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get transactionDetails;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @beneficiaries.
  ///
  /// In en, this message translates to:
  /// **'Beneficiaries'**
  String get beneficiaries;

  /// No description provided for @addBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Add Beneficiary'**
  String get addBeneficiary;

  /// No description provided for @editBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Edit Beneficiary'**
  String get editBeneficiary;

  /// No description provided for @deleteBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Delete Beneficiary'**
  String get deleteBeneficiary;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @emailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get emailNotifications;

  /// No description provided for @smsNotifications.
  ///
  /// In en, this message translates to:
  /// **'SMS Notifications'**
  String get smsNotifications;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @twoFactorAuth.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication'**
  String get twoFactorAuth;

  /// No description provided for @biometricAuth.
  ///
  /// In en, this message translates to:
  /// **'Biometric Authentication'**
  String get biometricAuth;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN Code'**
  String get pinCode;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChanged;

  /// No description provided for @invalidCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get invalidCurrentPassword;

  /// No description provided for @verification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get verification;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent'**
  String get codeSent;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid verification code'**
  String get invalidCode;

  /// No description provided for @expiredCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code expired'**
  String get expiredCode;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @routingNumber.
  ///
  /// In en, this message translates to:
  /// **'Routing Number'**
  String get routingNumber;

  /// No description provided for @swiftCode.
  ///
  /// In en, this message translates to:
  /// **'SWIFT Code'**
  String get swiftCode;

  /// No description provided for @iban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get iban;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormat;

  /// No description provided for @timeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time Format'**
  String get timeFormat;

  /// No description provided for @decimalSeparator.
  ///
  /// In en, this message translates to:
  /// **'Decimal Separator'**
  String get decimalSeparator;

  /// No description provided for @thousandsSeparator.
  ///
  /// In en, this message translates to:
  /// **'Thousands Separator'**
  String get thousandsSeparator;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @bengali.
  ///
  /// In en, this message translates to:
  /// **'বাংলা (Bengali)'**
  String get bengali;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Español (Spanish)'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français (French)'**
  String get french;

  /// No description provided for @portuguese.
  ///
  /// In en, this message translates to:
  /// **'Português (Portuguese)'**
  String get portuguese;

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italiano (Italian)'**
  String get italian;

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTo;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Welcome, sign in to proceed'**
  String get welcomeSignIn;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get enterEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @iAmNewHere.
  ///
  /// In en, this message translates to:
  /// **'I am new here!'**
  String get iAmNewHere;

  /// No description provided for @registerAccount.
  ///
  /// In en, this message translates to:
  /// **'Register Account'**
  String get registerAccount;

  /// No description provided for @authenticateToLogin.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to login'**
  String get authenticateToLogin;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in. Please wait...'**
  String get signingIn;

  /// No description provided for @enterEmailToReset.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to reset your password'**
  String get enterEmailToReset;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @processingPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Processing. Please wait...'**
  String get processingPleaseWait;

  /// Message shown when OTP reset link is sent
  ///
  /// In en, this message translates to:
  /// **'Otp reset link sent to {email}'**
  String otpResetLinkSent(String email);

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterName;

  /// No description provided for @enterLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter last name'**
  String get enterLastName;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Phone number'**
  String get enterPhoneNumber;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhoneNumber;

  /// No description provided for @confirmPasswordText.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordText;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @referralCode.
  ///
  /// In en, this message translates to:
  /// **'Referral Code'**
  String get referralCode;

  /// No description provided for @haveReferralCode.
  ///
  /// In en, this message translates to:
  /// **'Do you have a referral code?'**
  String get haveReferralCode;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// No description provided for @createAccountAgreement.
  ///
  /// In en, this message translates to:
  /// **'By creating account, you have read and agree to our'**
  String get createAccountAgreement;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @registeringPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Registering. Please wait...'**
  String get registeringPleaseWait;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Registration Successful'**
  String get registrationSuccessful;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @hi.
  ///
  /// In en, this message translates to:
  /// **'Hi'**
  String get hi;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet Balance'**
  String get walletBalance;

  /// No description provided for @addFunds.
  ///
  /// In en, this message translates to:
  /// **'Add Funds'**
  String get addFunds;

  /// No description provided for @creditDebitCardTopup.
  ///
  /// In en, this message translates to:
  /// **'Credit/Debit Card Top-up'**
  String get creditDebitCardTopup;

  /// No description provided for @bankTransferScreen.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer Screen'**
  String get bankTransferScreen;

  /// No description provided for @cashInPartner.
  ///
  /// In en, this message translates to:
  /// **'Cash-In Partner'**
  String get cashInPartner;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountName;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'SERVICES'**
  String get services;

  /// No description provided for @moneyTransfer.
  ///
  /// In en, this message translates to:
  /// **'Money\nTransfer'**
  String get moneyTransfer;

  /// No description provided for @topup.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get topup;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @noRecordFound.
  ///
  /// In en, this message translates to:
  /// **'No record found'**
  String get noRecordFound;

  /// No description provided for @noHistoryFound.
  ///
  /// In en, this message translates to:
  /// **'No history found'**
  String get noHistoryFound;

  /// No description provided for @failedToLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Failed to load history'**
  String get failedToLoadHistory;

  /// No description provided for @noHistoryData.
  ///
  /// In en, this message translates to:
  /// **'No history data'**
  String get noHistoryData;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @sendMoney.
  ///
  /// In en, this message translates to:
  /// **'Send Money'**
  String get sendMoney;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get transactionHistory;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get filterByStatus;

  /// No description provided for @sortByStatus.
  ///
  /// In en, this message translates to:
  /// **'Sort by Status'**
  String get sortByStatus;

  /// No description provided for @sortByDate.
  ///
  /// In en, this message translates to:
  /// **'Sort by Date'**
  String get sortByDate;

  /// No description provided for @sortByType.
  ///
  /// In en, this message translates to:
  /// **'Sort by type'**
  String get sortByType;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get selectType;

  /// No description provided for @noTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'You do not have any transaction history'**
  String get noTransactionHistory;

  /// No description provided for @userAgreement.
  ///
  /// In en, this message translates to:
  /// **'User Agreement'**
  String get userAgreement;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get terms;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqs;

  /// No description provided for @thirdPartyNotices.
  ///
  /// In en, this message translates to:
  /// **'Third Party Notices'**
  String get thirdPartyNotices;

  /// No description provided for @companyRegistration.
  ///
  /// In en, this message translates to:
  /// **'Company Registration'**
  String get companyRegistration;

  /// No description provided for @regulatoryInformation.
  ///
  /// In en, this message translates to:
  /// **'Regulatory Information'**
  String get regulatoryInformation;

  /// No description provided for @referralProgram.
  ///
  /// In en, this message translates to:
  /// **'Referral Program'**
  String get referralProgram;

  /// No description provided for @fraudAwareness.
  ///
  /// In en, this message translates to:
  /// **'Fraud Awareness'**
  String get fraudAwareness;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get paymentDetails;

  /// No description provided for @receiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiver;

  /// No description provided for @bankAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Bank account number (IBAN)'**
  String get bankAccountNumber;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get bankName;

  /// No description provided for @bankIdentificationCode.
  ///
  /// In en, this message translates to:
  /// **'Bank identification code (BIC/SWIFT)'**
  String get bankIdentificationCode;

  /// No description provided for @attachPaymentProof.
  ///
  /// In en, this message translates to:
  /// **'Attach Payment Proof'**
  String get attachPaymentProof;

  /// No description provided for @copyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get copyAll;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @allDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'All details copied'**
  String get allDetailsCopied;

  /// No description provided for @pleaseEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get pleaseEnterAmount;

  /// No description provided for @pleaseAttachPaymentProof.
  ///
  /// In en, this message translates to:
  /// **'Please attach payment proof'**
  String get pleaseAttachPaymentProof;

  /// No description provided for @couldNotReadFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file'**
  String get couldNotReadFile;

  /// No description provided for @moneyRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Money request submitted successfully'**
  String get moneyRequestSubmitted;

  /// No description provided for @failedToSubmitRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit request'**
  String get failedToSubmitRequest;

  /// No description provided for @pleaseCompleteKYC.
  ///
  /// In en, this message translates to:
  /// **'Please complete your KYC to proceed with payments.'**
  String get pleaseCompleteKYC;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @accountVerification.
  ///
  /// In en, this message translates to:
  /// **'Account Verification'**
  String get accountVerification;

  /// No description provided for @myCards.
  ///
  /// In en, this message translates to:
  /// **'My Cards'**
  String get myCards;

  /// No description provided for @inviteFriend.
  ///
  /// In en, this message translates to:
  /// **'Invite a Friend'**
  String get inviteFriend;

  /// No description provided for @feedbackReview.
  ///
  /// In en, this message translates to:
  /// **'Feedback / Review'**
  String get feedbackReview;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @shareReferralCode.
  ///
  /// In en, this message translates to:
  /// **'Share your referral code'**
  String get shareReferralCode;

  /// No description provided for @shareCode.
  ///
  /// In en, this message translates to:
  /// **'Share Code'**
  String get shareCode;

  /// No description provided for @referralCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Referral code copied!'**
  String get referralCodeCopied;

  /// No description provided for @noReferralCodeAvailable.
  ///
  /// In en, this message translates to:
  /// **'No referral code available'**
  String get noReferralCodeAvailable;

  /// No description provided for @inviteFriendMessage.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends to join SioPay and earn rewards when they sign up using your referral code!'**
  String get inviteFriendMessage;

  /// No description provided for @joinMeOnSiopay.
  ///
  /// In en, this message translates to:
  /// **'Join me on SioPay! Use my referral code: '**
  String get joinMeOnSiopay;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// No description provided for @pleaseEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterYourName;

  /// No description provided for @enterYourEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get enterYourEmailAddress;

  /// No description provided for @pleaseEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterYourEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get pleaseEnterValidEmail;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @enterSubjectOfYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Enter subject of your feedback'**
  String get enterSubjectOfYourFeedback;

  /// No description provided for @pleaseEnterSubject.
  ///
  /// In en, this message translates to:
  /// **'Please enter a subject'**
  String get pleaseEnterSubject;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments *'**
  String get comments;

  /// No description provided for @writeYourFeedbackHere.
  ///
  /// In en, this message translates to:
  /// **'Write your feedback here...'**
  String get writeYourFeedbackHere;

  /// No description provided for @pleaseEnterYourComments.
  ///
  /// In en, this message translates to:
  /// **'Please enter your comments'**
  String get pleaseEnterYourComments;

  /// No description provided for @howWouldYouRateYourExperience.
  ///
  /// In en, this message translates to:
  /// **'How would you rate your experience? *'**
  String get howWouldYouRateYourExperience;

  /// No description provided for @screenshotOptional.
  ///
  /// In en, this message translates to:
  /// **'Screenshot (optional)'**
  String get screenshotOptional;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get submitFeedback;

  /// No description provided for @pleaseProvideRating.
  ///
  /// In en, this message translates to:
  /// **'Please provide a rating.'**
  String get pleaseProvideRating;

  /// No description provided for @thankYouForYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get thankYouForYourFeedback;

  /// No description provided for @anErrorOccurredPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get anErrorOccurredPleaseTryAgain;

  /// No description provided for @chooseYourPreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for the app'**
  String get chooseYourPreferredLanguage;

  /// No description provided for @currentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Current Language'**
  String get currentLanguage;

  /// No description provided for @languageInformation.
  ///
  /// In en, this message translates to:
  /// **'Language Information'**
  String get languageInformation;

  /// No description provided for @defaultLanguageOfTheApp.
  ///
  /// In en, this message translates to:
  /// **'Default language of the app'**
  String get defaultLanguageOfTheApp;

  /// No description provided for @officialLanguageOfBangladeshAndWestBengal.
  ///
  /// In en, this message translates to:
  /// **'Official language of Bangladesh and West Bengal'**
  String get officialLanguageOfBangladeshAndWestBengal;

  /// No description provided for @spokenInSpainAndMostOfLatinAmerica.
  ///
  /// In en, this message translates to:
  /// **'Spoken in Spain and most of Latin America'**
  String get spokenInSpainAndMostOfLatinAmerica;

  /// No description provided for @officialLanguageOfFranceAndManyCountries.
  ///
  /// In en, this message translates to:
  /// **'Official language of France and many countries'**
  String get officialLanguageOfFranceAndManyCountries;

  /// No description provided for @spokenInPortugalBrazilAndOtherCountries.
  ///
  /// In en, this message translates to:
  /// **'Spoken in Portugal, Brazil, and other countries'**
  String get spokenInPortugalBrazilAndOtherCountries;

  /// No description provided for @officialLanguageOfItalyAndSwitzerland.
  ///
  /// In en, this message translates to:
  /// **'Official language of Italy and Switzerland'**
  String get officialLanguageOfItalyAndSwitzerland;

  /// No description provided for @addNewBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Add New Beneficiary'**
  String get addNewBeneficiary;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter first name'**
  String get enterFirstName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  /// No description provided for @selectRelationshipWithBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Select Relationship with beneficiary'**
  String get selectRelationshipWithBeneficiary;

  /// No description provided for @selectRelationship.
  ///
  /// In en, this message translates to:
  /// **'Select relationship'**
  String get selectRelationship;

  /// No description provided for @purposeOfTransaction.
  ///
  /// In en, this message translates to:
  /// **'Purpose of Transaction'**
  String get purposeOfTransaction;

  /// No description provided for @selectPurposeOfTransaction.
  ///
  /// In en, this message translates to:
  /// **'Select Purpose of Transaction'**
  String get selectPurposeOfTransaction;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get selectGender;

  /// No description provided for @selectGenderValidation.
  ///
  /// In en, this message translates to:
  /// **'Select gender'**
  String get selectGenderValidation;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search Country'**
  String get searchCountry;

  /// No description provided for @loadingCountries.
  ///
  /// In en, this message translates to:
  /// **'Loading countries...'**
  String get loadingCountries;

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get selectCurrency;

  /// No description provided for @searchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Search Currency'**
  String get searchCurrency;

  /// No description provided for @beneficiaryEmail.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Email'**
  String get beneficiaryEmail;

  /// No description provided for @selectReceiver.
  ///
  /// In en, this message translates to:
  /// **'Select Receiver'**
  String get selectReceiver;

  /// No description provided for @searchBeneficiaries.
  ///
  /// In en, this message translates to:
  /// **'Search Beneficiaries...'**
  String get searchBeneficiaries;

  /// No description provided for @noBeneficiaries.
  ///
  /// In en, this message translates to:
  /// **'No Beneficiaries'**
  String get noBeneficiaries;

  /// No description provided for @noBeneficiariesFoundFromSelectedCountry.
  ///
  /// In en, this message translates to:
  /// **'No Beneficiaries found from the selected country'**
  String get noBeneficiariesFoundFromSelectedCountry;

  /// No description provided for @pickDestinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Pick Destination Account'**
  String get pickDestinationAccount;

  /// No description provided for @pickBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Pick Bank Account'**
  String get pickBankAccount;

  /// No description provided for @enterPhoneNumberValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter Phone number'**
  String get enterPhoneNumberValidation;

  /// No description provided for @enterPhoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumberHint;

  /// No description provided for @selectRelationshipWithBeneficiaryValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Relationship with beneficiary'**
  String get selectRelationshipWithBeneficiaryValidation;

  /// No description provided for @selectRelationshipHint.
  ///
  /// In en, this message translates to:
  /// **'Select relationship'**
  String get selectRelationshipHint;

  /// No description provided for @selectPurposeOfTransactionValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Purpose of Transaction '**
  String get selectPurposeOfTransactionValidation;

  /// No description provided for @selectPurposeOfTransactionHint.
  ///
  /// In en, this message translates to:
  /// **'Select Purpose of Transaction'**
  String get selectPurposeOfTransactionHint;

  /// No description provided for @selectGenderHint.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get selectGenderHint;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get invalidEmailFormat;

  /// No description provided for @paymentInformation.
  ///
  /// In en, this message translates to:
  /// **'Payment Information'**
  String get paymentInformation;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @areYouSureDeleteBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this beneficiary?'**
  String get areYouSureDeleteBeneficiary;

  /// No description provided for @beneficiaryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Updated'**
  String get beneficiaryUpdated;

  /// No description provided for @beneficiaryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Deleted'**
  String get beneficiaryDeleted;

  /// No description provided for @areYouSureDeleteBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this bank account?'**
  String get areYouSureDeleteBankAccount;

  /// No description provided for @accountRemoved.
  ///
  /// In en, this message translates to:
  /// **'Account Removed'**
  String get accountRemoved;

  /// No description provided for @transactionReceipt.
  ///
  /// In en, this message translates to:
  /// **'Transaction Receipt'**
  String get transactionReceipt;

  /// No description provided for @transactionStatus.
  ///
  /// In en, this message translates to:
  /// **'Transaction Status'**
  String get transactionStatus;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @transaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transaction;

  /// No description provided for @transactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionId;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get transactionType;

  /// No description provided for @operator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get operator;

  /// No description provided for @mobileNo.
  ///
  /// In en, this message translates to:
  /// **'Mobile No'**
  String get mobileNo;

  /// No description provided for @remittanceNo.
  ///
  /// In en, this message translates to:
  /// **'Remittance No'**
  String get remittanceNo;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @accountPayee.
  ///
  /// In en, this message translates to:
  /// **'Account Payee'**
  String get accountPayee;

  /// No description provided for @accountNo.
  ///
  /// In en, this message translates to:
  /// **'Account No'**
  String get accountNo;

  /// No description provided for @mobileOperator.
  ///
  /// In en, this message translates to:
  /// **'Mobile Operator'**
  String get mobileOperator;

  /// No description provided for @exchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate'**
  String get exchangeRate;

  /// No description provided for @amountInEurApprox.
  ///
  /// In en, this message translates to:
  /// **'Amount in EUR (approx.)'**
  String get amountInEurApprox;

  /// No description provided for @transactionFee.
  ///
  /// In en, this message translates to:
  /// **'Transaction Fee'**
  String get transactionFee;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @otherCharges.
  ///
  /// In en, this message translates to:
  /// **'Other Charges'**
  String get otherCharges;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @payoutReference.
  ///
  /// In en, this message translates to:
  /// **'Payout Reference'**
  String get payoutReference;

  /// No description provided for @receiptSaved.
  ///
  /// In en, this message translates to:
  /// **'Receipt Saved'**
  String get receiptSaved;

  /// No description provided for @errorProcessingImage.
  ///
  /// In en, this message translates to:
  /// **'Error Processing Image'**
  String get errorProcessingImage;

  /// No description provided for @sharingFileTransactionReceipt.
  ///
  /// In en, this message translates to:
  /// **'Sharing file: Transaction Receipt'**
  String get sharingFileTransactionReceipt;

  /// No description provided for @searchCountries.
  ///
  /// In en, this message translates to:
  /// **'Search countries...'**
  String get searchCountries;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get selectProduct;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get topUp;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @selectFeeType.
  ///
  /// In en, this message translates to:
  /// **'Select Fee Type'**
  String get selectFeeType;

  /// No description provided for @searchFeeType.
  ///
  /// In en, this message translates to:
  /// **'Search fee types...'**
  String get searchFeeType;

  /// No description provided for @selectDestinationCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Destination Country'**
  String get selectDestinationCountry;

  /// No description provided for @selectDestinationCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Destination Currency'**
  String get selectDestinationCurrency;

  /// No description provided for @selectServiceOption.
  ///
  /// In en, this message translates to:
  /// **'Select Service Option'**
  String get selectServiceOption;

  /// No description provided for @searchServiceOptions.
  ///
  /// In en, this message translates to:
  /// **'Search service options...'**
  String get searchServiceOptions;

  /// No description provided for @estimateFee.
  ///
  /// In en, this message translates to:
  /// **'Estimate Fee'**
  String get estimateFee;

  /// No description provided for @feeEstimationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Fee estimation successful!'**
  String get feeEstimationSuccessful;

  /// No description provided for @selectABeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Select a Beneficiary'**
  String get selectABeneficiary;

  /// No description provided for @addBeneficiaries.
  ///
  /// In en, this message translates to:
  /// **'Add Beneficiaries'**
  String get addBeneficiaries;

  /// No description provided for @noBeneficiariesFound.
  ///
  /// In en, this message translates to:
  /// **'No beneficiaries found'**
  String get noBeneficiariesFound;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @reviewTransaction.
  ///
  /// In en, this message translates to:
  /// **'Review Transaction'**
  String get reviewTransaction;

  /// No description provided for @fee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// No description provided for @receiptAmount.
  ///
  /// In en, this message translates to:
  /// **'Receipt Amount'**
  String get receiptAmount;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @beneficiaryName.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary Name'**
  String get beneficiaryName;

  /// No description provided for @submitTransfer.
  ///
  /// In en, this message translates to:
  /// **'Submit Transfer'**
  String get submitTransfer;

  /// No description provided for @sendAmount.
  ///
  /// In en, this message translates to:
  /// **'Send Amount'**
  String get sendAmount;

  /// No description provided for @destinationCountry.
  ///
  /// In en, this message translates to:
  /// **'Destination Country'**
  String get destinationCountry;

  /// No description provided for @destinationCurrency.
  ///
  /// In en, this message translates to:
  /// **'Destination Currency'**
  String get destinationCurrency;

  /// No description provided for @serviceOptions.
  ///
  /// In en, this message translates to:
  /// **'Service Options'**
  String get serviceOptions;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @topUpSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Top-up successful!'**
  String get topUpSuccessful;

  /// No description provided for @transferValidationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Transfer validation successful!'**
  String get transferValidationSuccessful;

  /// No description provided for @anErrorOccurredWhileSubmittingTheForm.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while submitting the form.'**
  String get anErrorOccurredWhileSubmittingTheForm;

  /// No description provided for @failedToFetchServiceOptions.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch service options'**
  String get failedToFetchServiceOptions;

  /// No description provided for @documentType.
  ///
  /// In en, this message translates to:
  /// **'Document Type'**
  String get documentType;

  /// No description provided for @selectDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Select Document type'**
  String get selectDocumentType;

  /// No description provided for @selectDocumentTypeValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Document type'**
  String get selectDocumentTypeValidation;

  /// No description provided for @identityNo.
  ///
  /// In en, this message translates to:
  /// **'Identity No'**
  String get identityNo;

  /// No description provided for @enterIdentityNo.
  ///
  /// In en, this message translates to:
  /// **'Enter Identity No'**
  String get enterIdentityNo;

  /// No description provided for @issueCountry.
  ///
  /// In en, this message translates to:
  /// **'Issue Country'**
  String get issueCountry;

  /// No description provided for @selectIssueCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Issue Country'**
  String get selectIssueCountry;

  /// No description provided for @searchIssueCountry.
  ///
  /// In en, this message translates to:
  /// **'Search Issue Country'**
  String get searchIssueCountry;

  /// No description provided for @issueState.
  ///
  /// In en, this message translates to:
  /// **'Issue State'**
  String get issueState;

  /// No description provided for @selectIssueCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select Issue Country first'**
  String get selectIssueCountryFirst;

  /// No description provided for @selectIssueState.
  ///
  /// In en, this message translates to:
  /// **'Select Issue State'**
  String get selectIssueState;

  /// No description provided for @searchIssueState.
  ///
  /// In en, this message translates to:
  /// **'Search Issue State'**
  String get searchIssueState;

  /// No description provided for @issueCity.
  ///
  /// In en, this message translates to:
  /// **'Issue City'**
  String get issueCity;

  /// No description provided for @selectIssueStateFirst.
  ///
  /// In en, this message translates to:
  /// **'Select Issue State first'**
  String get selectIssueStateFirst;

  /// No description provided for @selectIssueCity.
  ///
  /// In en, this message translates to:
  /// **'Select Issue City'**
  String get selectIssueCity;

  /// No description provided for @searchIssueCity.
  ///
  /// In en, this message translates to:
  /// **'Search Issue City'**
  String get searchIssueCity;

  /// No description provided for @issueAuthority.
  ///
  /// In en, this message translates to:
  /// **'Issue Authority'**
  String get issueAuthority;

  /// No description provided for @enterIssueAuthority.
  ///
  /// In en, this message translates to:
  /// **'Enter Issue Authority'**
  String get enterIssueAuthority;

  /// No description provided for @enterIssueAuthorityValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter Issue Authority'**
  String get enterIssueAuthorityValidation;

  /// No description provided for @issueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue Date'**
  String get issueDate;

  /// No description provided for @selectIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Select Issue Date'**
  String get selectIssueDate;

  /// No description provided for @selectIssueDateValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Issue Date'**
  String get selectIssueDateValidation;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @selectExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Select Expiry Date'**
  String get selectExpiryDate;

  /// No description provided for @selectExpiryDateValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Expiry Date'**
  String get selectExpiryDateValidation;

  /// No description provided for @frontSide.
  ///
  /// In en, this message translates to:
  /// **'Front Side'**
  String get frontSide;

  /// No description provided for @tapToScanFrontSide.
  ///
  /// In en, this message translates to:
  /// **'Tap to scan the front side of the ID'**
  String get tapToScanFrontSide;

  /// No description provided for @backSide.
  ///
  /// In en, this message translates to:
  /// **'Back Side'**
  String get backSide;

  /// No description provided for @tapToScanBackSide.
  ///
  /// In en, this message translates to:
  /// **'Tap to scan the back side of the ID'**
  String get tapToScanBackSide;

  /// No description provided for @scanFrontSideOfDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan front side of document'**
  String get scanFrontSideOfDocument;

  /// No description provided for @scanBackSideOfDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan back side of document'**
  String get scanBackSideOfDocument;

  /// No description provided for @submittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Submitted Successfully'**
  String get submittedSuccessfully;

  /// No description provided for @continueToNextStep.
  ///
  /// In en, this message translates to:
  /// **'Continue to the next step'**
  String get continueToNextStep;

  /// No description provided for @scanFrontOfCard.
  ///
  /// In en, this message translates to:
  /// **'Scan Front of Card'**
  String get scanFrontOfCard;

  /// No description provided for @scanBackOfCard.
  ///
  /// In en, this message translates to:
  /// **'Scan Back of Card'**
  String get scanBackOfCard;

  /// No description provided for @noCameraFound.
  ///
  /// In en, this message translates to:
  /// **'No camera found'**
  String get noCameraFound;

  /// No description provided for @positionIdCardWithinRectangle.
  ///
  /// In en, this message translates to:
  /// **'Position your ID card within the rectangle and ensure the image is clear and readable.'**
  String get positionIdCardWithinRectangle;

  /// No description provided for @scanningIdCard.
  ///
  /// In en, this message translates to:
  /// **'Scanning ID Card'**
  String get scanningIdCard;

  /// No description provided for @verificationInReview.
  ///
  /// In en, this message translates to:
  /// **'Verification in Review'**
  String get verificationInReview;

  /// No description provided for @completeVerification.
  ///
  /// In en, this message translates to:
  /// **'Complete Verification'**
  String get completeVerification;

  /// No description provided for @verificationReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'It may take 2-3 days to verify the details you submitted'**
  String get verificationReviewMessage;

  /// No description provided for @verificationIncompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'We need some information to complete account verification.'**
  String get verificationIncompleteMessage;

  /// No description provided for @verificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Verification Rejected'**
  String get verificationRejected;

  /// No description provided for @kyc.
  ///
  /// In en, this message translates to:
  /// **'KYC'**
  String get kyc;

  /// No description provided for @verificationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Verification Successful'**
  String get verificationSuccessful;

  /// No description provided for @incompleteInfo.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Info'**
  String get incompleteInfo;

  /// No description provided for @verificationInProgress.
  ///
  /// In en, this message translates to:
  /// **'Verification In Progress'**
  String get verificationInProgress;

  /// No description provided for @clickToTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Click to Try Again'**
  String get clickToTryAgain;

  /// No description provided for @clickToContinue.
  ///
  /// In en, this message translates to:
  /// **'Click to Continue'**
  String get clickToContinue;

  /// No description provided for @verificationDescription.
  ///
  /// In en, this message translates to:
  /// **'To ensure security of your account and compliance to regulatory requirements, we need to verify your identity. You will be done in 5 minutes.'**
  String get verificationDescription;

  /// No description provided for @verificationAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'Ensure the details you provide are reliable and accurate'**
  String get verificationAccuracyNote;

  /// No description provided for @proceed.
  ///
  /// In en, this message translates to:
  /// **'Proceed'**
  String get proceed;

  /// No description provided for @skipForLater.
  ///
  /// In en, this message translates to:
  /// **'Skip for Later'**
  String get skipForLater;

  /// No description provided for @incompleteInfoMessage.
  ///
  /// In en, this message translates to:
  /// **'You have not submitted all the required information.'**
  String get incompleteInfoMessage;

  /// No description provided for @verificationInProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'We are verifying the submitted information. Give us some time'**
  String get verificationInProgressMessage;

  /// No description provided for @selfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie'**
  String get selfie;

  /// No description provided for @idProof.
  ///
  /// In en, this message translates to:
  /// **'ID Proof'**
  String get idProof;

  /// No description provided for @proofOfAddress.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address'**
  String get proofOfAddress;

  /// No description provided for @namesAsOnIdDocument.
  ///
  /// In en, this message translates to:
  /// **'*Please enter names as it appears on given ID document'**
  String get namesAsOnIdDocument;

  /// No description provided for @phoneNo.
  ///
  /// In en, this message translates to:
  /// **'Phone No.'**
  String get phoneNo;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter phone'**
  String get enterPhone;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @enterDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Enter Date of Birth'**
  String get enterDateOfBirth;

  /// No description provided for @birthCountry.
  ///
  /// In en, this message translates to:
  /// **'Birth Country'**
  String get birthCountry;

  /// No description provided for @selectBirthCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Birth Country'**
  String get selectBirthCountry;

  /// No description provided for @searchBirthCountry.
  ///
  /// In en, this message translates to:
  /// **'Search Birth Country'**
  String get searchBirthCountry;

  /// No description provided for @birthState.
  ///
  /// In en, this message translates to:
  /// **'Birth State'**
  String get birthState;

  /// No description provided for @selectBirthCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select birth country first'**
  String get selectBirthCountryFirst;

  /// No description provided for @selectBirthState.
  ///
  /// In en, this message translates to:
  /// **'Select Birth State'**
  String get selectBirthState;

  /// No description provided for @searchBirthState.
  ///
  /// In en, this message translates to:
  /// **'Search Birth State'**
  String get searchBirthState;

  /// No description provided for @noStatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No states available for this country'**
  String get noStatesAvailable;

  /// No description provided for @birthCity.
  ///
  /// In en, this message translates to:
  /// **'Birth City'**
  String get birthCity;

  /// No description provided for @selectBirthCity.
  ///
  /// In en, this message translates to:
  /// **'Select Birth City'**
  String get selectBirthCity;

  /// No description provided for @searchBirthCity.
  ///
  /// In en, this message translates to:
  /// **'Search Birth City'**
  String get searchBirthCity;

  /// No description provided for @noCitiesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No cities available for this state'**
  String get noCitiesAvailable;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get enterAddress;

  /// No description provided for @residenceCountry.
  ///
  /// In en, this message translates to:
  /// **'Residence Country'**
  String get residenceCountry;

  /// No description provided for @selectResidenceCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Residence Country'**
  String get selectResidenceCountry;

  /// No description provided for @searchResidenceCountry.
  ///
  /// In en, this message translates to:
  /// **'Search Residence Country'**
  String get searchResidenceCountry;

  /// No description provided for @residenceState.
  ///
  /// In en, this message translates to:
  /// **'Residence State'**
  String get residenceState;

  /// No description provided for @selectResidenceCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select residence country first'**
  String get selectResidenceCountryFirst;

  /// No description provided for @selectResidenceState.
  ///
  /// In en, this message translates to:
  /// **'Select Residence State'**
  String get selectResidenceState;

  /// No description provided for @searchResidenceState.
  ///
  /// In en, this message translates to:
  /// **'Search Residence State'**
  String get searchResidenceState;

  /// No description provided for @residenceCity.
  ///
  /// In en, this message translates to:
  /// **'Residence City'**
  String get residenceCity;

  /// No description provided for @selectResidenceCity.
  ///
  /// In en, this message translates to:
  /// **'Select Residence City'**
  String get selectResidenceCity;

  /// No description provided for @searchResidenceCity.
  ///
  /// In en, this message translates to:
  /// **'Search Residence City'**
  String get searchResidenceCity;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @enterPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Enter postal code'**
  String get enterPostalCode;

  /// No description provided for @streetNo.
  ///
  /// In en, this message translates to:
  /// **'Street No'**
  String get streetNo;

  /// No description provided for @enterStreetNo.
  ///
  /// In en, this message translates to:
  /// **'Enter street no'**
  String get enterStreetNo;

  /// No description provided for @nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationality;

  /// No description provided for @selectNationality.
  ///
  /// In en, this message translates to:
  /// **'Select Nationality'**
  String get selectNationality;

  /// No description provided for @searchNationality.
  ///
  /// In en, this message translates to:
  /// **'Search Nationality'**
  String get searchNationality;

  /// No description provided for @placeOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Place of Birth'**
  String get placeOfBirth;

  /// No description provided for @enterPlaceOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Enter place of birth'**
  String get enterPlaceOfBirth;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @selectOccupation.
  ///
  /// In en, this message translates to:
  /// **'Select Occupation'**
  String get selectOccupation;

  /// No description provided for @selectOccupationValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Occupation'**
  String get selectOccupationValidation;

  /// No description provided for @sourceOfFund.
  ///
  /// In en, this message translates to:
  /// **'Source of Fund'**
  String get sourceOfFund;

  /// No description provided for @selectSourceOfFund.
  ///
  /// In en, this message translates to:
  /// **'Select Source of Fund'**
  String get selectSourceOfFund;

  /// No description provided for @selectSourceOfFundValidation.
  ///
  /// In en, this message translates to:
  /// **'Select Source of Fund'**
  String get selectSourceOfFundValidation;

  /// No description provided for @pleaseSelectBirthCountry.
  ///
  /// In en, this message translates to:
  /// **'Please select birth country'**
  String get pleaseSelectBirthCountry;

  /// No description provided for @pleaseSelectBirthState.
  ///
  /// In en, this message translates to:
  /// **'Please select birth state'**
  String get pleaseSelectBirthState;

  /// No description provided for @pleaseSelectBirthCity.
  ///
  /// In en, this message translates to:
  /// **'Please select birth city'**
  String get pleaseSelectBirthCity;

  /// No description provided for @infoSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Info submitted'**
  String get infoSubmitted;

  /// No description provided for @takeSelfie.
  ///
  /// In en, this message translates to:
  /// **'Take a Selfie'**
  String get takeSelfie;

  /// No description provided for @selfieInstructions.
  ///
  /// In en, this message translates to:
  /// **'Ensure you take the picture in a well lit environment,\n with your face showing clearly,\n with a plane background'**
  String get selfieInstructions;

  /// No description provided for @faceVerification.
  ///
  /// In en, this message translates to:
  /// **'Face Verification'**
  String get faceVerification;

  /// No description provided for @takePicture.
  ///
  /// In en, this message translates to:
  /// **'Take Picture'**
  String get takePicture;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'This permission is required to continue'**
  String get cameraPermissionRequired;

  /// No description provided for @frontCameraRequired.
  ///
  /// In en, this message translates to:
  /// **'Only a front camera can be used for this step'**
  String get frontCameraRequired;

  /// No description provided for @passport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passport;

  /// No description provided for @idCard.
  ///
  /// In en, this message translates to:
  /// **'ID Card'**
  String get idCard;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @nationalCard.
  ///
  /// In en, this message translates to:
  /// **'National Card'**
  String get nationalCard;

  /// No description provided for @euResidentCard.
  ///
  /// In en, this message translates to:
  /// **'EU Resident Card'**
  String get euResidentCard;

  /// No description provided for @residencePermit.
  ///
  /// In en, this message translates to:
  /// **'Residence Permit'**
  String get residencePermit;

  /// No description provided for @tapToScanDocument.
  ///
  /// In en, this message translates to:
  /// **'Tap to scan the document'**
  String get tapToScanDocument;

  /// No description provided for @scanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan document'**
  String get scanDocument;

  /// No description provided for @verificationDetailsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your verification details have been submitted and it is now in review'**
  String get verificationDetailsSubmitted;

  /// No description provided for @verificationMayTakeDays.
  ///
  /// In en, this message translates to:
  /// **'It may take 2-3 days to verify.'**
  String get verificationMayTakeDays;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @createTicket.
  ///
  /// In en, this message translates to:
  /// **'Create Ticket'**
  String get createTicket;

  /// No description provided for @ticketDetails.
  ///
  /// In en, this message translates to:
  /// **'Ticket Details'**
  String get ticketDetails;

  /// No description provided for @ticketNumber.
  ///
  /// In en, this message translates to:
  /// **'Ticket #'**
  String get ticketNumber;

  /// No description provided for @ticketType.
  ///
  /// In en, this message translates to:
  /// **'Ticket Type'**
  String get ticketType;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignedTo;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get createdAt;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get updatedAt;

  /// No description provided for @resolvedAt.
  ///
  /// In en, this message translates to:
  /// **'Resolved At'**
  String get resolvedAt;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @originalMessage.
  ///
  /// In en, this message translates to:
  /// **'Original Message'**
  String get originalMessage;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @sendResponse.
  ///
  /// In en, this message translates to:
  /// **'Send Response'**
  String get sendResponse;

  /// No description provided for @responseSent.
  ///
  /// In en, this message translates to:
  /// **'Response sent successfully!'**
  String get responseSent;

  /// No description provided for @failedToSendResponse.
  ///
  /// In en, this message translates to:
  /// **'Failed to send response:'**
  String get failedToSendResponse;

  /// No description provided for @failedToLoadTicket.
  ///
  /// In en, this message translates to:
  /// **'Failed to load ticket details'**
  String get failedToLoadTicket;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description provided'**
  String get noDescription;

  /// No description provided for @noSubject.
  ///
  /// In en, this message translates to:
  /// **'No Subject'**
  String get noSubject;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @supportAgent.
  ///
  /// In en, this message translates to:
  /// **'Support Agent'**
  String get supportAgent;

  /// No description provided for @mobileUser.
  ///
  /// In en, this message translates to:
  /// **'Mobile User'**
  String get mobileUser;

  /// No description provided for @accountManager.
  ///
  /// In en, this message translates to:
  /// **'Account Manager'**
  String get accountManager;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @resolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get resolved;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @issueWithTransaction.
  ///
  /// In en, this message translates to:
  /// **'Issue with Transaction'**
  String get issueWithTransaction;

  /// No description provided for @enterSubject.
  ///
  /// In en, this message translates to:
  /// **'Enter subject'**
  String get enterSubject;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get enterDescription;

  /// No description provided for @selectTicketType.
  ///
  /// In en, this message translates to:
  /// **'Select ticket type'**
  String get selectTicketType;

  /// No description provided for @selectPriority.
  ///
  /// In en, this message translates to:
  /// **'Select priority'**
  String get selectPriority;

  /// No description provided for @submitTicket.
  ///
  /// In en, this message translates to:
  /// **'Submit Ticket'**
  String get submitTicket;

  /// No description provided for @ticketSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Ticket submitted successfully!'**
  String get ticketSubmitted;

  /// No description provided for @failedToSubmitTicket.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit ticket'**
  String get failedToSubmitTicket;

  /// No description provided for @ticketHistory.
  ///
  /// In en, this message translates to:
  /// **'Ticket History'**
  String get ticketHistory;

  /// No description provided for @noTickets.
  ///
  /// In en, this message translates to:
  /// **'No tickets found'**
  String get noTickets;

  /// No description provided for @refreshTickets.
  ///
  /// In en, this message translates to:
  /// **'Refresh tickets'**
  String get refreshTickets;

  /// No description provided for @supportTickets.
  ///
  /// In en, this message translates to:
  /// **'Support Tickets'**
  String get supportTickets;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @needHelpWithTransaction.
  ///
  /// In en, this message translates to:
  /// **'Need help with this transaction?'**
  String get needHelpWithTransaction;

  /// No description provided for @ourSupportTeamWillAssist.
  ///
  /// In en, this message translates to:
  /// **'Our support team will assist you with any questions or issues related to this transaction.'**
  String get ourSupportTeamWillAssist;

  /// No description provided for @service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @pleaseSelectTicketType.
  ///
  /// In en, this message translates to:
  /// **'Please select a ticket type'**
  String get pleaseSelectTicketType;

  /// No description provided for @pleaseSelectPriority.
  ///
  /// In en, this message translates to:
  /// **'Please select a priority'**
  String get pleaseSelectPriority;

  /// No description provided for @pleaseEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description'**
  String get pleaseEnterDescription;

  /// No description provided for @pleaseDescribeIssueDetail.
  ///
  /// In en, this message translates to:
  /// **'Please describe your issue in detail...'**
  String get pleaseDescribeIssueDetail;

  /// No description provided for @supportTicketSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Support ticket submitted successfully!'**
  String get supportTicketSubmittedSuccessfully;

  /// No description provided for @unknownService.
  ///
  /// In en, this message translates to:
  /// **'Unknown Service'**
  String get unknownService;

  /// No description provided for @failedToLoadTickets.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tickets'**
  String get failedToLoadTickets;

  /// No description provided for @noSupportTicketsFound.
  ///
  /// In en, this message translates to:
  /// **'No support tickets found'**
  String get noSupportTicketsFound;

  /// No description provided for @yourSupportTicketsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your support tickets will appear here'**
  String get yourSupportTicketsWillAppearHere;

  /// No description provided for @ticket.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ticket;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountType;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided'**
  String get noDescriptionProvided;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown User'**
  String get unknownUser;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @failedToLoadTicketDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load ticket details:'**
  String get failedToLoadTicketDetails;

  /// No description provided for @responseSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Response sent successfully!'**
  String get responseSentSuccessfully;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter Amount'**
  String get enterAmount;

  /// No description provided for @generateQRCode.
  ///
  /// In en, this message translates to:
  /// **'Generate QR Code'**
  String get generateQRCode;

  /// No description provided for @yourQRCode.
  ///
  /// In en, this message translates to:
  /// **'Your QR Code'**
  String get yourQRCode;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store Name'**
  String get storeName;

  /// No description provided for @maxDeposit.
  ///
  /// In en, this message translates to:
  /// **'Max Deposit'**
  String get maxDeposit;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @qrCodeGenerated.
  ///
  /// In en, this message translates to:
  /// **'QR Code generated successfully!'**
  String get qrCodeGenerated;

  /// No description provided for @failedToGenerateQR.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate QR code'**
  String get failedToGenerateQR;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expires;

  /// No description provided for @notApplicable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notApplicable;

  /// No description provided for @testUser.
  ///
  /// In en, this message translates to:
  /// **'Test User'**
  String get testUser;

  /// No description provided for @testEmail.
  ///
  /// In en, this message translates to:
  /// **'test@gmail.com'**
  String get testEmail;

  /// No description provided for @failedToSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get failedToSendMessage;

  /// No description provided for @transferMoney.
  ///
  /// In en, this message translates to:
  /// **'Transfer Money'**
  String get transferMoney;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer To'**
  String get transferTo;

  /// No description provided for @receivingCountry.
  ///
  /// In en, this message translates to:
  /// **'Receiving Country'**
  String get receivingCountry;

  /// No description provided for @transferType.
  ///
  /// In en, this message translates to:
  /// **'Transfer Type'**
  String get transferType;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get bankTransfer;

  /// No description provided for @cashPickup.
  ///
  /// In en, this message translates to:
  /// **'Cash Pickup'**
  String get cashPickup;

  /// No description provided for @airtimeTopup.
  ///
  /// In en, this message translates to:
  /// **'Airtime Top up'**
  String get airtimeTopup;

  /// No description provided for @selectReceivingCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select receiving country first'**
  String get selectReceivingCountryFirst;

  /// No description provided for @notYetImplemented.
  ///
  /// In en, this message translates to:
  /// **'Not yet implemented'**
  String get notYetImplemented;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['bn', 'en', 'es', 'fr', 'it', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn': return AppLocalizationsBn();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'it': return AppLocalizationsIt();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
