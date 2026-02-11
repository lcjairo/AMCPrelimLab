import 'package:flutter/material.dart';

class Persona {
  final String id;
  final String name;
  final String systemPrompt;
  final Color color;
  final IconData icon;

  const Persona({
    required this.id,
    required this.name,
    required this.systemPrompt,
    required this.color,
    required this.icon,
  });
}
