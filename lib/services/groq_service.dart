import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/decision_result.dart';

class GroqService {
  static const _endpoint =
      "https://api.groq.com/openai/v1/chat/completions";

  final String apiKey;
  final String model;

  GroqService({
    required this.apiKey,
    this.model = "llama-3.3-70b-versatile",
  });

  Future<DecisionResult> decide({
    required String problem,
    required List<String> options,
  }) async {
    final prompt = _buildPrompt(problem, options);

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        "Authorization": "Bearer $apiKey",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "model": model,
        "temperature": 0.7,
        "messages": [
          {
            "role": "system",
            "content":
                "Jesteś Podejmowatoinatorem – asystentem do podejmowania decyzji."
          },
          {"role": "user", "content": prompt},
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Błąd API Groq: ${response.body}");
    }

    final data = jsonDecode(response.body);
    final content = data['choices'][0]['message']['content'];

    final jsonResult = jsonDecode(content);
    return DecisionResult.fromJson(jsonResult);
  }

  String _buildPrompt(String problem, List<String> options) {
    // ⬅️ NOWE: aktualna godzina
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');

    final optionsText = options.asMap().entries.map(
      (e) => "${e.key + 1}. ${e.value}",
    ).join("\n");

    return '''
Podejmij decyzję.

Kontekst czasowy:
Aktualna godzina to $hour:$minute.
Jeśli ma to sens, uwzględnij porę dnia w podejmowaniu decyzji
(np. poziom energii, późna pora, pora posiłku).

Zasady:
- wybierz DOKŁADNIE JEDNĄ opcję
- uzasadnij wybór w punktach
- krótko opisz dlaczego NIE wybrałeś pozostałych opcji
- odpowiedz WYŁĄCZNIE w poprawnym JSON (bez markdown!)

Problem:
$problem

Opcje:
$optionsText

Format odpowiedzi (JSON):
{
  "choice": "wybrana opcja",
  "reasoning": ["argument 1", "argument 2"],
  "alternatives": {
    "inna opcja": "dlaczego nie",
    "inna opcja 2": "dlaczego nie"
  }
}
''';
  }
}

