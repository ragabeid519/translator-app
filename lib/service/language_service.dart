import 'package:dio/dio.dart';
import 'package:translator_app/model/lang_response.dart';

class LanguageService {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.mymemory.translated.net/',
      // baseUrl: 'https://api.mymemory.translated.net/get?q=Hello%20World!&langpair=en|ar',
      headers: {'Content-Type': 'application/json'},
    ),
  );
  Future<LangResponse> translate(
    String text,
    String sourceLang,
    String targetLang,
  ) async {
    try {
      final response = await dio.get(
        '/get',
        queryParameters: {'q': text, 'langpair': '$sourceLang|$targetLang'},
      );
      if (response.statusCode == 200) {
        print('================================');
        print(response.data);
        print('================================');
        return LangResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to translate');
      }
    } catch (e) {
      print(e);
      throw Exception('Error occurred while translating');
    }
  }
}
