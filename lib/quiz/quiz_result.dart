import 'package:flutter/material.dart';

class QuizResultPage extends StatelessWidget {
  final bool correct;
  const QuizResultPage({super.key, required this.correct});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Result")),
      body: Center(
        child: Text(
          correct ? "🎉 Correct Answer!" : "❌ Wrong Answer",
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
