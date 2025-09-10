import 'package:flutter/material.dart';
import 'quiz_result.dart';

class QuizAttemptPage extends StatefulWidget {
  final dynamic data;
  const QuizAttemptPage({super.key, required this.data});

  @override
  State<QuizAttemptPage> createState() => _QuizAttemptPageState();
}

class _QuizAttemptPageState extends State<QuizAttemptPage> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    var quiz = widget.data;
    return Scaffold(
      appBar: AppBar(title: const Text("Attempt Quiz")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(quiz['questionText'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ...["A", "B", "C", "D"].map((opt) {
              return RadioListTile<String>(
                title: Text(quiz["option$opt"]),
                value: opt,
                groupValue: selected,
                onChanged: (val) => setState(() => selected = val),
              );
            }),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Submit"),
              onPressed: () {
                bool correct = (selected == quiz['correctAnswer']);
                Navigator.pushReplacement(context, MaterialPageRoute(
                  builder: (_) => QuizResultPage(correct: correct),
                ));
              },
            )
          ],
        ),
      ),
    );
  }
}
