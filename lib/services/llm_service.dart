import 'dart:convert';
import 'package:dio/dio.dart';

class LLMService {
  static const _endpoint = "https://api.openai.com/v1/chat/completions";
  static const _model = "gpt-4o-mini";

  final Dio _dio;

  LLMService(String apiKey)
      : _dio = Dio(
          BaseOptions(
            headers: {
              "Authorization": "Bearer $apiKey",
              "Content-Type": "application/json",
            },
          ),
        );

  Future<String> sendMessage(String prompt) async {
    try {
      final response = await _dio.post(
        _endpoint,
        data: jsonEncode({
          "model": _model,
          "messages": [
            {"role": "system", "content": "Jesteś pomocnym asystentem."},
            {"role": "user", "content": prompt},
          ],
        }),
      );

      return response.data["choices"][0]["message"]["content"].trim();
    } catch (e) {
      return "❌ Błąd komunikacji z LLM";
    }
  }
}

