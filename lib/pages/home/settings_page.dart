import 'package:flutter/material.dart';
import 'package:siopay/pages/home/privacy_policy_page.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:siopay/services/localization_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  void _openPage(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PrivacyPolicyPage(title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        final primaryColor = Theme.of(context).primaryColor;
        final List<_SettingItem> items = [
          _SettingItem(
              AppLocalizations.of(context)?.userAgreement ?? 'User Agreement',
              Icons.assignment,
              'user_agreement'),
          _SettingItem(
              AppLocalizations.of(context)?.privacyPolicy ?? 'Privacy Policy',
              Icons.privacy_tip,
              'policy'),
          _SettingItem(AppLocalizations.of(context)?.terms ?? 'Terms',
              Icons.description, 'Terme and conditions'),
          _SettingItem(AppLocalizations.of(context)?.faqs ?? 'FAQs',
              Icons.help_outline, 'faq'),
          _SettingItem(
              AppLocalizations.of(context)?.thirdPartyNotices ??
                  'Third Party Notices',
              Icons.info_outline,
              'third_party_notices'),
          _SettingItem(
              AppLocalizations.of(context)?.companyRegistration ??
                  'Company Registration',
              Icons.business,
              'company_registration'),
          _SettingItem(
              AppLocalizations.of(context)?.regulatoryInformation ??
                  'Regulatory Information',
              Icons.verified_user,
              'regulatory_information'),
          _SettingItem(
              AppLocalizations.of(context)?.referralProgram ??
                  'Referral Program',
              Icons.card_giftcard,
              'referral_program'),
          _SettingItem(
              AppLocalizations.of(context)?.fraudAwareness ?? 'Fraud Awareness',
              Icons.warning_amber,
              'fraud_awareness'),
        ];
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)?.settings ?? 'Settings',
                style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white,
            foregroundColor: primaryColor,
            elevation: 0,
            iconTheme: IconThemeData(color: primaryColor),
          ),
          body: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: Icon(item.icon, color: primaryColor),
                title: Text(item.title,
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                trailing: Icon(Icons.arrow_forward_ios,
                    size: 18, color: Colors.grey[400]),
                onTap: () => _openPage(item.menu),
              );
            },
          ),
        );
      },
    );
  }
}

class _SettingItem {
  final String title;
  final IconData icon;
  final String menu;
  _SettingItem(this.title, this.icon, this.menu);
}
