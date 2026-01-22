import 'package:flutter/material.dart';
import '../services/groq_service.dart';
import '../models/decision_result.dart';

class DecisionScreen extends StatefulWidget {
  const DecisionScreen({super.key});

  @override
  State<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends State<DecisionScreen> {
  final _problemController = TextEditingController();
  final _optionController = TextEditingController();

  final List<String> _options = [];
  DecisionResult? _result;
  bool _loading = false;

  final _groq = GroqService(
    apiKey: "xxx",
  );

  void _addOption() {
    if (_optionController.text.trim().isEmpty) return;

    setState(() {
      _options.add(_optionController.text.trim());
      _optionController.clear();
    });
  }

  Future<void> _decide() async {
    FocusScope.of(context).unfocus();

    if (_problemController.text.trim().isEmpty || _options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Podaj problem i co najmniej 2 opcje"),
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
      _result = null;
    });

    try {
      final decision = await _groq.decide(
        problem: _problemController.text.trim(),
        options: _options,
      );

      setState(() {
        _result = decision;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Błąd podczas podejmowania decyzji"),
        ),
      );
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Podejmowatoinator",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== LOGO =====
            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/logo.png',
                    height: 80,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),


            // ===== PROBLEM =====
            const Text(
              "Jaki problem chcesz rozwiązać?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _problemController,
              decoration: const InputDecoration(
                hintText: "Np. gdzie iść coś zjeść?",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // ===== OPCJE =====
            const Text(
              "Opcje do wyboru",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            for (final option in _options)
              Card(
                child: ListTile(
                  title: Text(option),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _options.remove(option);
                      });
                    },
                  ),
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _optionController,
                    decoration: const InputDecoration(
                      hintText: "Dodaj opcję",
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addOption(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle, size: 32),
                  onPressed: _addOption,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ===== PRZYCISK =====
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _loading ? null : _decide,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  "PODEJMIJ DECYZJĘ",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),


            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),

            if (_result != null)
              _DecisionResultView(result: _result!),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// ===== WIDOK WYNIKU (OSOBNY WIDGET, POZA STATE!) =====
// =======================================================

class _DecisionResultView extends StatelessWidget {
  final DecisionResult result;

  const _DecisionResultView({required this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 32),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== WYBÓR =====
            Text(
              "PROPOZYCJA",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              result.choice,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // ===== UZASADNIENIE =====
            Text(
              "Dlaczego?",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final reason in result.reasoning)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text("• $reason"),
              ),

            const SizedBox(height: 16),

            // ===== ALTERNATYWY =====
            Text(
              "Alternatywy",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final entry in result.alternatives.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text("• ${entry.key}: ${entry.value}"),
              ),
          ],
        ),
      ),
    );
  }
}

