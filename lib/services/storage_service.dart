import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';

class StorageService {
  static String _chatKey(String personaId) => 'chat_$personaId';
  static const String _notesKey = 'notes_all';

  // ----- Chat per persona -----
  static Future<void> saveChat(String personaId, List<ChatMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString(_chatKey(personaId), encoded);
  }

  static Future<List<ChatMessage>> loadChat(String personaId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_chatKey(personaId));
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(ChatMessage.fromJson).toList();
  }

  static Future<void> clearChat(String personaId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chatKey(personaId));
  }

  // ----- Notes global -----
  static Future<List<Map<String, dynamic>>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notesKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  static Future<void> addNote({
    required String personaId,
    required String personaName,
    required String text,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await loadNotes();
    notes.insert(0, {
      'personaId': personaId,
      'personaName': personaName,
      'text': text,
      'role': role,
      'time': DateTime.now().toIso8601String(),
    });
    await prefs.setString(_notesKey, jsonEncode(notes));
  }

  static Future<void> deleteNote(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await loadNotes();
    if (index < 0 || index >= notes.length) return;
    notes.removeAt(index);
    await prefs.setString(_notesKey, jsonEncode(notes));
  }

  static Future<void> clearNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notesKey);
  }
}
