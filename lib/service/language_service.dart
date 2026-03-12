import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:translator_app/model/lang_response.dart';

class LanguageService {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.mymemory.translated.net/',
      // baseUrl: 'https://api.mymemory.translated.net/get?q=Hello%20World!&langpair=en|ar',
      headers: {'Content-Type': 'application/json'},
      connectTimeout: 10.seconds, // 5 seconds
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
        options: Options(responseType: ResponseType.plain),
      );
      if (response.statusCode == 200) {
        final result = compute(parseLangResponse, response.data);

        return result;
      } else {
        throw Exception('Failed to translate text');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print(
          'Dio error! Status: ${e.response?.statusCode}, Data: ${e.response?.data}',
        );
      } else if (e.type == DioExceptionType.connectionTimeout) {
        print('Connection timeout occurred');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        print('Receive timeout occurred');
      } else if (e.type == DioExceptionType.sendTimeout) {
        print('Send timeout occurred');
      }
      // 404, 500, etc.
      else if (e.type == DioExceptionType.badResponse) {
        print(
          'Bad response: ${e.response?.statusCode} - ${e.response?.data['message']}',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        print('Connection error: ${e.message}');
      } else {
        print('Unexpected error: $e');
      }
      throw Exception('Error occurred while translating text: $e');
    }
  }
}

LangResponse parseLangResponse(dynamic data) {
  final dart = jsonDecode(data);
  return LangResponse.fromJson(dart);
}
