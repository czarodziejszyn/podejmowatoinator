import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  final String apiKey;
  final String model;

  GroqService({required this.apiKey, required this.model});

  Future<String> sendMessage(String userText) async {
    final url = Uri.parse("https://api.groq.com/openai/v1/chat/completions");

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $apiKey",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "model": model,
        "messages": [
          {"role": "system", "content": "Jesteś pomocnym asystentem."},
          {"role": "user", "content": userText},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'].toString().trim();
    } else {
      return "Błąd: ${response.statusCode}";
    }
  }
}
