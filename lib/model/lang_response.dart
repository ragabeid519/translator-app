// To parse this JSON data, do
//
//     final langResponse = langResponseFromJson(jsonString);

import 'dart:convert';

LangResponse langResponseFromJson(String str) =>
    LangResponse.fromJson(json.decode(str));

String langResponseToJson(LangResponse data) => json.encode(data.toJson());

class LangResponse {
  final ResponseData responseData;
  final List<Match> matches;

  LangResponse({required this.responseData, required this.matches});

  factory LangResponse.fromJson(Map<String, dynamic> json) => LangResponse(
    responseData: ResponseData.fromJson(json["responseData"]),
    matches: List<Match>.from(json["matches"].map((x) => Match.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "responseData": responseData.toJson(),
    "matches": List<dynamic>.from(matches.map((x) => x.toJson())),
  };
}

class Match {
  final String translation;

  Match({required this.translation});

  factory Match.fromJson(Map<String, dynamic> json) =>
      Match(translation: json["translation"]);

  Map<String, dynamic> toJson() => {"translation": translation};
}

class ResponseData {
  final String translatedText;

  ResponseData({required this.translatedText});

  factory ResponseData.fromJson(Map<String, dynamic> json) =>
      ResponseData(translatedText: json["translatedText"]);

  Map<String, dynamic> toJson() => {"translatedText": translatedText};
}
