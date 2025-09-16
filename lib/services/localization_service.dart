import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siopay/common.dart';

class LocalizationService extends ChangeNotifier {
  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';

  Locale _currentLocale = const Locale('en');
  Locale get currentLocale => _currentLocale;

  // Supported locales
  static const List<Locale> supportedLocales = [
    Locale('bn'), // Bengali
    Locale('en'), // English
    Locale('es'), // Spanish
    Locale('fr'), // French
    Locale('it'), // Italian
    Locale('pt'), // Portuguese
  ];

  // Localized language names
  static const Map<String, String> languageNames = {
    'en': 'English',
    'bn': 'বাংলা',
    'es': 'Español',
    'fr': 'Français',
    'pt': 'Português',
    'it': 'Italiano',
  };

  // Localized language names in English
  static const Map<String, String> languageNamesEnglish = {
    'en': 'English',
    'bn': 'Bengali',
    'es': 'Spanish',
    'fr': 'French',
    'pt': 'Portuguese',
    'it': 'Italian',
  };

  LocalizationService() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString(_languageKey) ?? _defaultLanguage;
      await setLanguage(savedLanguage);
    } catch (e) {
      // If there's an error, use default language
      _currentLocale = const Locale(_defaultLanguage);
      notifyListeners();
    }
  }

  Future<void> setLanguage(String languageCode) async {
    print('LocalizationService: Setting language to $languageCode');

    if (!supportedLocales
        .any((locale) => locale.languageCode == languageCode)) {
      print(
          'LocalizationService: Invalid language code, using default: $_defaultLanguage');
      languageCode = _defaultLanguage;
    }

    print('LocalizationService: Setting locale to $languageCode');
    _currentLocale = Locale(languageCode);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, languageCode);
      print(
          'LocalizationService: Saved language preference to SharedPreferences');

      // Post language change to backend if user is authenticated
      try {
        if (auth.token != "") {
          await auth.postLanguage({'language': languageCode});
        }
        print('LocalizationService: Successfully updated language on backend');
      } catch (e) {
        // Handle API error silently - language change should still work locally
        print('LocalizationService: Failed to update language on backend: $e');
      }
    } catch (e) {
      // Handle error silently
      print('LocalizationService: Failed to save language preference: $e');
    }

    print('LocalizationService: Notifying listeners of locale change');
    notifyListeners();
  }

  String getCurrentLanguageCode() {
    return _currentLocale.languageCode;
  }

  String getCurrentLanguageName() {
    return languageNames[_currentLocale.languageCode] ??
        languageNames[_defaultLanguage]!;
  }

  String getCurrentLanguageNameInEnglish() {
    return languageNamesEnglish[_currentLocale.languageCode] ??
        languageNamesEnglish[_defaultLanguage]!;
  }

  bool isCurrentLanguage(String languageCode) {
    return _currentLocale.languageCode == languageCode;
  }

  // Get localized language name for a specific language code
  String getLanguageName(String languageCode, {bool inEnglish = false}) {
    if (inEnglish) {
      return languageNamesEnglish[languageCode] ?? languageCode;
    }
    return languageNames[languageCode] ?? languageCode;
  }

  // Get all available languages with their names
  List<Map<String, String>> getAvailableLanguages(
      {bool namesInEnglish = false}) {
    return supportedLocales.map((locale) {
      return {
        'code': locale.languageCode,
        'name': getLanguageName(locale.languageCode, inEnglish: namesInEnglish),
        'nativeName': getLanguageName(locale.languageCode, inEnglish: false),
      };
    }).toList();
  }

  // Reset to default language
  Future<void> resetToDefault() async {
    await setLanguage(_defaultLanguage);
  }
}
