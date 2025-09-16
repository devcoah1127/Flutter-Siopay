import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/localization_service.dart';
import '../l10n/app_localizations.dart';

/// A widget that automatically rebuilds when the language changes
/// Use this instead of AppLocalizations.of(context) directly
class LocalizedText extends StatelessWidget {
  final String Function(AppLocalizations l10n) builder;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const LocalizedText({
    super.key,
    required this.builder,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        final l10n = AppLocalizations.of(context);
        if (l10n == null) {
          return const Text('Loading...');
        }

        return Text(
          builder(l10n),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// A widget that automatically rebuilds when the language changes
/// Use this for widgets that need access to AppLocalizations
class LocalizedWidget extends StatelessWidget {
  final Widget Function(AppLocalizations l10n) builder;

  const LocalizedWidget({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        final l10n = AppLocalizations.of(context);
        if (l10n == null) {
          return const SizedBox.shrink();
        }

        return builder(l10n);
      },
    );
  }
}
