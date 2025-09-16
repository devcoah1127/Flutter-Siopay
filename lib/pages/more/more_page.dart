import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/pages/auth/login_page.dart';
import 'package:siopay/pages/home/feedback_page.dart';
import 'package:siopay/pages/home/invite_friend_page.dart';
import 'package:siopay/pages/home/privacy_policy_page.dart';
import 'package:siopay/pages/home/settings_page.dart';
import 'package:siopay/pages/kyc/kyc_intro.dart';
import 'package:siopay/pages/contact/ticket_history_page.dart';
import 'package:siopay/support/support_page.dart';
import 'package:siopay/pages/settings/language_settings_page.dart';
import 'package:siopay/res/strings.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/profile_pic.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class MorePage extends StatefulWidget {
  const MorePage({super.key});

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  //late UserDetails user;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return Scaffold(
          body: SizedBox.expand(
            child: SingleChildScrollView(
              physics: theme.bouncingPhysics,
              child: Column(
                children: [
                  Gap(50.h),
                  Padding(
                    padding: theme.screenPadding,
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            Utils.viewPic(context,
                                'https://img.freepik.com/free-psd/3d-illustration-human-avatar-profile_23-2150671142.jpg?size=626&ext=jpg&ga=GA1.1.796947773.1701064161&semt=sph');
                          },
                          borderRadius: BorderRadius.circular(140.r),
                          child: ProfilePic(
                            size: 140.r,
                          ),
                        ),
                        Gap(20.h),
                        Text(
                          AppLocalizations.of(context)?.fullName ?? 'Full Name',
                          style: theme.semiBoldTxt,
                        ),
                        Text(
                          '${AppLocalizations.of(context)?.id ?? 'ID'}: 1234567890',
                          style: theme.regularTxt,
                        ),
                      ],
                    ),
                  ),
                  Gap(20.h),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  ///EDIT PROFILE
                  /*InkWell(
                onTap: (){
                  push(context, const ProfilePage());
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Edit Profile',
                          style: theme.regularTxt.copyWith(
                            fontSize: 16.sp
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                      Gap(10.w),
                      Icon(
                        Icons.arrow_forward_ios_outlined,
                        color: Colors.grey,
                        size: 15.r,
                      )
                    ],
                  ),
                ),
              ),
              Divider(color: Colors.grey.shade300, thickness: .5,),*/

                  InkWell(
                    onTap: () {
                      push(context, const KycIntroPage());
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)
                                      ?.accountVerification ??
                                  'Account/Verification',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  InkWell(
                    onTap: () {
                      Utils.toast(msg: 'Not yet implemented');
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.myCards ??
                                  'My Cards',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),
                  Gap(35.h),

                  // Language Settings
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LanguageSettingsPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.language ??
                                  'Language',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          // Show current language code
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              localizationService
                                  .getCurrentLanguageCode()
                                  .toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SettingsPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.settings ??
                                  'Settings',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => InviteFriendPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.inviteFriend ??
                                  'Invite a Friend',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FeedbackPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.feedbackReview ??
                                  'Feedback/Review',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  // Support Tickets
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TicketHistoryPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)!.supportTickets,
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.support_agent,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SupportPage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.contactUs ??
                                  'Contact Us',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PrivacyPolicyPage(
                            title: 'About us',
                          ),
                        ),
                      );
                      // launchUrl(Uri.parse(Strings.aboutUrl),
                      //     mode: LaunchMode.externalApplication);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.aboutUs ??
                                  'About Us',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PrivacyPolicyPage(
                            title: 'policy',
                          ),
                        ),
                      );
                      // launchUrl(Uri.parse(Strings.privacyUrl),
                      //     mode: LaunchMode.externalApplication);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)?.privacyPolicy ??
                                  'Privacy Policy',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PrivacyPolicyPage(
                            title: 'Terme and conditions',
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 16.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)
                                      ?.termsAndConditions ??
                                  'Terms and Conditions',
                              style: theme.regularTxt.copyWith(fontSize: 16.sp),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          Gap(10.w),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Colors.grey,
                            size: 15.r,
                          )
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    color: Colors.grey.shade300,
                    thickness: .5,
                  ),
                  Gap(25.h),

                  Padding(
                    padding: theme.screenPadding,
                    child: TextButton(
                      onPressed: () async {
                        await auth.signOut();

                        Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (_) => const LoginPage()),
                            (route) => false);
                      },
                      style: theme.priBtnStyle.copyWith(
                          backgroundColor:
                              const WidgetStatePropertyAll(Colors.red)),
                      child: SizedBox(
                        width: double.infinity,
                        height: theme.kBtnHeight,
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)?.logout ?? 'Logout',
                            style:
                                theme.semiBoldTxt.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(50.h)
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
