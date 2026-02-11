import 'dart:convert';
import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../models/flashcard.dart';
import '../models/persona.dart';
import '../services/gemini_service.dart';

class FlashcardScreen extends StatefulWidget {
  final List<Persona> personas;
  const FlashcardScreen({super.key, required this.personas});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final topicController = TextEditingController();
  Persona? selected;
  List<Flashcard> cards = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    selected = widget.personas.first;
  }

  Future<void> generate() async {
    final topic = topicController.text.trim();
    if (topic.isEmpty || loading || selected == null) return;

    setState(() => loading = true);
    final app = AppScope.of(context);

    final jsonText = await GeminiService.generateFlashcardsJson(
      topic: topic,
      personaPrompt: selected!.systemPrompt,
      lang: app.lang,
      count: 10,
    );

    try {
      final decoded = jsonDecode(jsonText);
      final list = (decoded as List).cast<Map<String, dynamic>>();
      cards = list.map(Flashcard.fromJson).toList();
    } catch (_) {
      cards = [];
    }

    setState(() => loading = false);
  }

  @override
  void dispose() {
    topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(app.t('Flashcards', 'Flashcards'))),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButtonFormField<Persona>(
              value: selected,
              items: widget.personas
                  .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                  .toList(),
              onChanged: (p) => setState(() => selected = p),
              decoration: InputDecoration(
                labelText: app.t('Subject Persona', 'Subject Persona'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: topicController,
                    onSubmitted: (_) => generate(),
                    decoration: InputDecoration(
                      labelText: app.t('Topic', 'Paksa'),
                      hintText: app.t('e.g. Quadratic formula, Photosynthesis...', 'hal. Quadratic formula, Photosynthesis...'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: loading ? null : generate,
                  child: loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(app.t('Generate', 'Gumawa')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: cards.isEmpty
                  ? Center(child: Text(app.t('Generate flashcards to start.', 'Gumawa muna ng flashcards.')))
                  : PageView.builder(
                itemCount: cards.length,
                itemBuilder: (_, i) => _FlashCardView(
                  card: cards[i],
                  index: i,
                  total: cards.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashCardView extends StatefulWidget {
  final Flashcard card;
  final int index;
  final int total;

  const _FlashCardView({required this.card, required this.index, required this.total});

  @override
  State<_FlashCardView> createState() => _FlashCardViewState();
}

class _FlashCardViewState extends State<_FlashCardView> {
  bool flipped = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return GestureDetector(
      onTap: () => setState(() => flipped = !flipped),
      child: Card(
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Card ${widget.index + 1}/${widget.total}', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: Text(
                    flipped ? widget.card.answer : widget.card.question,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              Text(
                flipped ? app.t('Tap to see question', 'Tap para makita ang tanong') : app.t('Tap to see answer', 'Tap para makita ang sagot'),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
