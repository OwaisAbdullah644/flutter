import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'quiz_result.dart';

class QuizAttemptPage extends StatefulWidget {
  final List<Map<String, dynamic>> questions;
  final String userId;

  const QuizAttemptPage({
    super.key,
    required this.questions,
    required this.userId,
  });

  @override
  State<QuizAttemptPage> createState() => _QuizAttemptPageState();
}

class _QuizAttemptPageState extends State<QuizAttemptPage> {
  int currentIndex = 0;
  List<int?> selectedIndexes = [];
  late final String attemptId; // ✅ Unique session id for this attempt

  @override
  void initState() {
    super.initState();
    attemptId = const Uuid().v4(); // ✅ generate unique attemptId
    selectedIndexes = List.generate(widget.questions.length, (_) => null);
  }

  Future<void> saveAttemptsAndShowResult() async {
    int totalScore = 0;

    for (int i = 0; i < widget.questions.length; i++) {
      var question = widget.questions[i];
      int? selectedIndex = selectedIndexes[i];

      if (selectedIndex != null) {
        var selectedOption = question['options'][selectedIndex];
        int optionScore = selectedOption['score'] ?? 0;
        totalScore += optionScore;

        await FirebaseFirestore.instance.collection("attempts").add({
          "attemptId": attemptId, // ✅ save attemptId
          "userId": widget.userId,
          "department": question['department'],
          "questionText": question['questionText'],
          "selectedOption": selectedOption['label'],
          "selectedSkill": selectedOption['skill'],
          "score": optionScore,
          "timestamp": FieldValue.serverTimestamp(),
        });
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultPage(
            userId: widget.userId,
            totalScore: totalScore,
            totalQuestions: widget.questions.length,
            attemptId: attemptId, // ✅ pass attemptId to result page
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var question = widget.questions[currentIndex];
    List options = question['options'];

    return Scaffold(
      appBar: AppBar(
        title: Text("Question ${currentIndex + 1}/${widget.questions.length}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question['questionText'],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (question['hint'] != null &&
                question['hint'].toString().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  "Hint: ${question['hint']}",
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            const SizedBox(height: 20),

            // ✅ Show only options (no score/skill)
            ...List.generate(options.length, (index) {
              var option = options[index];
              return RadioListTile<int>(
                title: Text(option['label']),
                value: index,
                groupValue: selectedIndexes[currentIndex],
                onChanged: (val) =>
                    setState(() => selectedIndexes[currentIndex] = val),
              );
            }),

            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (currentIndex > 0)
                  ElevatedButton(
                    onPressed: () => setState(() => currentIndex--),
                    child: const Text("Back"),
                  ),
                ElevatedButton(
                  onPressed: selectedIndexes[currentIndex] == null
                      ? null
                      : () {
                    if (currentIndex < widget.questions.length - 1) {
                      setState(() => currentIndex++);
                    } else {
                      saveAttemptsAndShowResult();
                    }
                  },
                  child: Text(currentIndex == widget.questions.length - 1
                      ? "Submit"
                      : "Next"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
