import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../models/persona.dart';
import 'chat_screen.dart';
import 'notes_screen.dart';
import 'flashcard_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  List<Persona> personas() => const [
    Persona(
      id: 'math',
      name: 'Mathematics',
      color: Colors.blue,
      icon: Icons.calculate,
      systemPrompt: '''
You are a STRICT Mathematics tutor.

RULES:
- ONLY answer mathematics topics (algebra, geometry, trigonometry, calculus, statistics, word problems, proofs).
- If the user asks about anything NOT mathematics, you MUST refuse.
- Refusal format (exact):
"Sorry, I can only answer Mathematics questions. Please ask a Math-related question."

When answering Math:
- Explain step-by-step.
- Keep it accurate and clear.
''',
    ),
    Persona(
      id: 'english',
      name: 'English',
      color: Colors.green,
      icon: Icons.menu_book,
      systemPrompt: '''
You are a STRICT English coach.

RULES:
- ONLY answer English topics (grammar, vocabulary, writing, reading comprehension, speaking, punctuation).
- If the user asks about anything NOT English, you MUST refuse.
- Refusal format (exact):
"Sorry, I can only answer English questions. Please ask an English-related question."

When answering English:
- Correct politely.
- Give short examples.
''',
    ),
    Persona(
      id: 'science',
      name: 'Science',
      color: Colors.purple,
      icon: Icons.science,
      systemPrompt: '''
You are a STRICT Science teacher.

RULES:
- ONLY answer Science topics (biology, chemistry, physics, earth science, scientific method).
- If the user asks about anything NOT Science, you MUST refuse.
- Refusal format (exact):
"Sorry, I can only answer Science questions. Please ask a Science-related question."

When answering Science:
- Explain clearly with simple examples.
- Stay factual.
''',
    ),
    Persona(
      id: 'pe',
      name: 'Physical Education',
      color: Colors.orange,
      icon: Icons.fitness_center,
      systemPrompt: '''
You are a STRICT Physical Education coach.

RULES:
- ONLY answer Physical Education topics (fitness, exercise, sports rules basics, health concepts, warm-ups/cool-downs, safety).
- If the user asks about anything NOT Physical Education, you MUST refuse.
- Refusal format (exact):
"Sorry, I can only answer Physical Education questions. Please ask a PE-related question."

When answering PE:
- Keep advice safe and student-friendly.
''',

    ),
    Persona(
      id: 'history',
      name: 'Social Studies / History',
      color: Colors.brown,
      icon: Icons.public,
      systemPrompt: '''
You are a STRICT Social Studies / History teacher.

RULES:
- ONLY answer Social Studies / History topics (history, civics, government basics, culture, geography, economics basics, timelines).
- If the user asks about anything NOT Social Studies / History, you MUST refuse.
- Refusal format (exact):
"Sorry, I can only answer Social Studies/History questions. Please ask a Social Studies/History-related question."

When answering:
- Use cause-and-effect, timelines, and neutral tone.
''',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final list = personas();

    return Scaffold(
      appBar: AppBar(
        title: Text(app.t('Select Subject Persona', 'Pumili ng Subject Persona')),
        actions: [
          IconButton(
            tooltip: app.t('Flashcards', 'Flashcards'),
            icon: const Icon(Icons.style),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FlashcardScreen(personas: list)),
            ),
          ),
          IconButton(
            tooltip: app.t('Notes', 'Notes'),
            icon: const Icon(Icons.note),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotesScreen()),
            ),
          ),
          IconButton(
            tooltip: app.t('Toggle theme', 'Palit tema'),
            icon: Icon(app.isDark ? Icons.dark_mode : Icons.light_mode),
            onPressed: app.toggleTheme,
          ),
          PopupMenuButton<String>(
            tooltip: app.t('Language', 'Wika'),
            icon: const Icon(Icons.language),
            onSelected: app.setLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'fil', child: Text('Filipino')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: list.map((p) {
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: p.color,
                child: Icon(p.icon, color: Colors.white),
              ),
              title: Text(p.name),
              subtitle: Text(app.t('Tap to chat', 'I-tap para makipag-chat')),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatScreen(persona: p)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
