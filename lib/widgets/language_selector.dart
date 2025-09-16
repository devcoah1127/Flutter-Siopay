import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:siopay/common.dart';
import '../services/localization_service.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        final currentLanguage = localizationService.getCurrentLanguageCode();
        final availableLanguages = localizationService.getAvailableLanguages();

        return ExpansionTile(
          title: Row(
            children: [
              Icon(Icons.language, color: Theme.of(context).primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Language / ${localizationService.getCurrentLanguageNameInEnglish()}',
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Text(
            localizationService.getCurrentLanguageName(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
          children: [
            ...availableLanguages.map((language) {
              final isSelected = language['code'] == currentLanguage;

              return RadioListTile<String>(
                value: language['code']!,
                groupValue: currentLanguage,
                onChanged: (value) async {
                  if (value != null) {
                    localizationService.setLanguage(value);
                  }
                },
                title: Row(
                  children: [
                    Text(
                      language['nativeName']!,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (language['code'] != 'en') ...[
                      const SizedBox(width: 8),
                      Text(
                        '(${language['name']!})',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
                secondary: isSelected
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).primaryColor,
                      )
                    : null,
                activeColor: Theme.of(context).primaryColor,
              );
            }).toList(),
          ],
        );
      },
    );
  }
}

// Simple language picker dialog
class LanguagePickerDialog extends StatelessWidget {
  const LanguagePickerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        final currentLanguage = localizationService.getCurrentLanguageCode();
        final availableLanguages = localizationService.getAvailableLanguages();

        return AlertDialog(
          title: const Text('Select Language'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: availableLanguages.length,
              itemBuilder: (context, index) {
                final language = availableLanguages[index];
                final isSelected = language['code'] == currentLanguage;

                return ListTile(
                  title: Row(
                    children: [
                      Text(
                        language['nativeName']!,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (language['code'] != 'en') ...[
                        const SizedBox(width: 8),
                        Text(
                          '(${language['name']!})',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(context).primaryColor,
                        )
                      : null,
                  onTap: () {
                    localizationService.setLanguage(language['code']!);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}

// Language selector button for app bar
class LanguageSelectorButton extends StatelessWidget {
  const LanguageSelectorButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return PopupMenuButton<String>(
          icon: const Icon(Icons.language),
          onSelected: (languageCode) {
            localizationService.setLanguage(languageCode);
          },
          itemBuilder: (context) {
            final availableLanguages =
                localizationService.getAvailableLanguages();

            return availableLanguages.map((language) {
              final isSelected = language['code'] ==
                  localizationService.getCurrentLanguageCode();

              return PopupMenuItem<String>(
                value: language['code'],
                child: Row(
                  children: [
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      )
                    else
                      const SizedBox(width: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            language['nativeName']!,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (language['code'] != 'en')
                            Text(
                              language['name']!,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList();
          },
        );
      },
    );
  }
}
