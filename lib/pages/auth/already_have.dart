import 'package:flutter/material.dart';
import 'package:siopay/common.dart';
import 'package:siopay/pages/auth/login_page.dart';
import 'package:siopay/l10n/app_localizations.dart';

class AlreadyHaveAccount extends StatelessWidget {
  const AlreadyHaveAccount({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        push(context, const LoginPage());
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            AppLocalizations.of(context)?.alreadyHaveAccount ??
                "Already have an account?",
            style: theme.regularTxt.copyWith(color: Colors.grey.shade600),
          ),
          Text(
            ' ${AppLocalizations.of(context)?.login ?? 'Login'}',
            style: theme.mediumTxt.copyWith(color: theme.primaryColor),
          )
        ],
      ),
    );
  }
}
