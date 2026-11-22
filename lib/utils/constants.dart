import 'package:flutter/material.dart';

class AppConstants {
  // Replace with your local machine's IP address if testing on a physical device.
  // '10.0.2.2' is the standard alias for the host machine in the Android Emulator.
  // Use 'localhost' or '127.0.0.1' for web/desktop or iOS emulator.
  static const String apiBaseUrl = 'http://10.226.181.37:8080';
  
  // Timeout for API requests in seconds
  static const int apiTimeoutSeconds = 60;

  // Domain Cards Data
  static const List<Map<String, dynamic>> domains = [
    {
      'name': 'Web Development',
      'icon': Icons.code,
      'description': 'HTML/CSS, JS, React, Node.js, databases, and frontend/backend architecture.',
    },
    {
      'name': 'Android Development',
      'icon': Icons.android,
      'description': 'Kotlin, Java, Jetpack Compose, XML layout, and Android SDK components.',
    },
    {
      'name': 'Flutter Development',
      'icon': Icons.flutter_dash,
      'description': 'Dart, cross-platform widgets, state management, and native integrations.',
    },
    {
      'name': 'Data Analyst',
      'icon': Icons.analytics,
      'description': 'Data analysis, statistics, SQL, Pandas, NumPy, and data visualization tools.',
    },
    {
      'name': 'Artificial Intelligence (AI)',
      'icon': Icons.psychology,
      'description': 'Machine learning, deep learning, LLMs, neural networks, and NLP.',
    },
    {
      'name': 'Java',
      'icon': Icons.coffee,
      'description': 'Core Java, OOP principles, multi-threading, JVM internals, and collection frameworks.',
    },
    {
      'name': 'Python',
      'icon': Icons.terminal,
      'description': 'Python syntax, scripting, automation, web frameworks, and data processing.',
    },
    {
      'name': 'Data Structures & Algorithms',
      'icon': Icons.account_tree,
      'description': 'Trees, graphs, dynamic programming, sorting, searching, and complexity analysis.',
    },
    {
      'name': 'Cyber Security',
      'icon': Icons.security,
      'description': 'Network security, ethical hacking, cryptography, vulnerability assessment, penetration testing, and threat detection.',
    },
  ];
}
