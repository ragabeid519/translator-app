import 'package:hive/hive.dart';

part 'stored_data.g.dart';

@HiveType(typeId: 0)
class StoredData {
  @HiveField(0)
  final String sourceLang;
  @HiveField(1)
  final String targetLang;
  @HiveField(2)
  final String text;
  @HiveField(3)
  final String translatedText;
  @HiveField(4)
  final List<String> matchs;
  // dart run build_runner to generate the stored_data.g.dart file
  StoredData({
    required this.sourceLang,
    required this.targetLang,
    required this.text,
    required this.translatedText,
    required this.matchs,
  });
  // make empty constructor for hive
  StoredData.empty()
    : sourceLang = '',
      targetLang = '',
      text = '',
      translatedText = '',
      matchs = [];
}
