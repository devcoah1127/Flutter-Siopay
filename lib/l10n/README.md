# Localization System for Siopay Flutter App

This directory contains the localization files and configuration for the Siopay Flutter app, supporting multiple languages:

- **English (en)** - Default language
- **Bengali/Bangla (bn)** - বাংলা
- **Spanish (es)** - Español
- **French (fr)** - Français
- **Portuguese (pt)** - Português
- **Italian (it)** - Italiano

## File Structure

```
lib/l10n/
├── app_en.arb          # English (base language)
├── app_bn.arb          # Bengali
├── app_es.arb          # Spanish
├── app_fr.arb          # French
├── app_pt.arb          # Portuguese
├── app_it.arb          # Italian
├── l10n.yaml           # Flutter localization configuration
└── README.md           # This file
```

## Setup Instructions

### 1. Generate Localization Files

After adding or modifying the `.arb` files, run the following command to generate the localization code:

```bash
flutter gen-l10n
```

This will create the `lib/l10n/generated/` directory with the necessary localization classes.

### 2. Update pubspec.yaml

Make sure your `pubspec.yaml` includes the necessary dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0
  provider: ^6.1.1
  shared_preferences: ^2.0.11

flutter:
  generate: true
```

### 3. Configure MaterialApp

Update your `MaterialApp` to include localization support:

```dart
MaterialApp(
  // ... other properties
  locale: localizationService.currentLocale,
  supportedLocales: LocalizationService.supportedLocales,
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  // ... rest of your app
)
```

## Usage

### 1. Using Localized Strings

#### Option A: Using Generated AppLocalizations (Recommended)

```dart
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// In a widget
Text(AppLocalizations.of(context)!.welcome)

// Or with null safety
Text(AppLocalizations.of(context)?.welcome ?? 'Welcome')
```

#### Option B: Using LocalizedStrings Helper (Current Implementation)

```dart
import '../utils/localized_strings.dart';

// In a widget
Text(LocalizedStrings.get(context, 'welcome'))
```

### 2. Language Selection

Use the provided language selector widgets:

```dart
import '../widgets/language_selector.dart';

// Expansion tile for settings
const LanguageSelector()

// Simple dialog picker
const LanguagePickerDialog()

// App bar button
const LanguageSelectorButton()
```

### 3. Accessing Localization Service

```dart
import '../services/localization_service.dart';

// Get current language
final currentLanguage = context.read<LocalizationService>().getCurrentLanguageCode();

// Change language
context.read<LocalizationService>().setLanguage('es');

// Get language name
final languageName = context.read<LocalizationService>().getCurrentLanguageName();
```

## Adding New Languages

### 1. Create ARB File

Create a new `.arb` file for your language (e.g., `app_de.arb` for German):

```json
{
  "@@locale": "de",
  "welcome": "Willkommen",
  "login": "Anmelden",
  // ... add all your strings
}
```

### 2. Update Configuration

Add the new language to `l10n.yaml`:

```yaml
preferred-supported-locales: [en, bn, es, fr, pt, it, de]
```

### 3. Update LocalizationService

Add the new language to `LocalizationService.supportedLocales` and language maps.

### 4. Regenerate

Run `flutter gen-l10n` to generate the new localization files.

## Adding New Strings

### 1. Add to Base Language

Add the new string to `app_en.arb`:

```json
{
  "@@locale": "en",
  "existingString": "Existing String",
  "newString": "New String"
}
```

### 2. Add to All Languages

Add the translation to all other language files:

```json
// app_es.arb
{
  "@@locale": "es",
  "newString": "Nueva Cadena"
}

// app_fr.arb
{
  "@@locale": "fr",
  "newString": "Nouvelle Chaîne"
}
// ... continue for all languages
```

### 3. Regenerate

Run `flutter gen-l10n` to update the generated files.

## Best Practices

1. **Always use the base language (English) as the template**
2. **Keep string keys descriptive and consistent**
3. **Use placeholders for dynamic content**: `"welcomeUser": "Welcome, {userName}"`
4. **Test all languages thoroughly**
5. **Consider text length differences between languages**
6. **Use proper pluralization when needed**

## Troubleshooting

### Common Issues

1. **Strings not updating**: Make sure to regenerate with `flutter gen-l10n`
2. **Language not changing**: Check that the locale is properly set in MaterialApp
3. **Missing translations**: Ensure all languages have the same string keys

### Debug Commands

```bash
# Check localization setup
flutter doctor -v

# Regenerate localization files
flutter gen-l10n

# Clean and rebuild
flutter clean
flutter pub get
flutter gen-l10n
```

## Current Implementation Status

- ✅ Basic localization structure
- ✅ Language switching functionality
- ✅ Persistent language preferences
- ✅ UI components for language selection
- ✅ Support for 6 languages
- ⚠️ Manual string mapping (temporary)
- 🔄 Full ARB generation integration (in progress)

## Next Steps

1. Run `flutter gen-l10n` to generate proper localization files
2. Replace `LocalizedStrings` usage with `AppLocalizations.of(context)`
3. Add more comprehensive string coverage
4. Implement proper pluralization and formatting
5. Add RTL language support if needed 