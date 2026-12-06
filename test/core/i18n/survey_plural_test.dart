import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String locale) =>
    jsonDecode(File('assets/i18n/$locale.json').readAsStringSync())
        as Map<String, dynamic>;

Translations _translations(String locale) => Translations(_load(locale));

void _use(Locale locale, Translations fallback) {
  Localization.load(
    locale,
    translations: _translations('${locale.languageCode}-${locale.countryCode}'),
    fallbackTranslations: fallback,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('survey question count pluralizes and localizes', () {
    final en = _translations('en-US');

    _use(const Locale('en', 'US'), en);
    expect(
      'surveyEditorQuestionsConfigured'.plural(0),
      '0 questions configured',
    );
    expect(
      'surveyEditorQuestionsConfigured'.plural(1),
      '1 question configured',
    );
    expect(
      'surveyEditorQuestionsConfigured'.plural(3),
      '3 questions configured',
    );

    _use(const Locale('zh', 'CN'), en);
    expect('surveyEditorQuestionsConfigured'.plural(1), '已配置 1 个问题');
    expect('surveyEditorQuestionsConfigured'.plural(3), '已配置 3 个问题');

    _use(const Locale('zh', 'TW'), en);
    expect('surveyEditorQuestionsConfigured'.plural(2), '已設定 2 個問題');
  });
}
