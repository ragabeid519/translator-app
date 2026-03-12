class Language {
  final String name;
  final String code;

  Language({required this.name, required this.code});
}

class LanguageData {
  static List<Language> languages = [
    Language(name: 'Arabic', code: 'ar-SA'),
    Language(name: 'English', code: 'en'),
    Language(name: 'French', code: 'fr'),
    Language(name: 'Spanish', code: 'es'),
    Language(name: 'German', code: 'de'),
    Language(name: 'Italian', code: 'it'),
    Language(name: 'Chinese', code: 'zh'),
    Language(name: 'Japanese', code: 'ja'),
    Language(name: 'Russian', code: 'ru'),
    Language(name: 'Portuguese', code: 'pt'),
    Language(name: 'Turkish', code: 'tr'),
    Language(name: 'Hindi', code: 'hi'),
    Language(name: 'Korean', code: 'ko'),
    Language(name: 'Dutch', code: 'nl'),
    Language(name: 'Greek', code: 'el'),
    Language(name: 'Swedish', code: 'sv'),
    Language(name: 'Polish', code: 'pl'),
    Language(name: 'Danish', code: 'da'),
    Language(name: 'Finnish', code: 'fi'),
    Language(name: 'Norwegian', code: 'no'),
    Language(name: 'Czech', code: 'cs'),
    Language(name: 'Hungarian', code: 'hu'),
    Language(name: 'Romanian', code: 'ro'),
    Language(name: 'Bulgarian', code: 'bg'),
    Language(name: 'Slovak', code: 'sk'),
    Language(name: 'Ukrainian', code: 'uk'),
  ];
}
