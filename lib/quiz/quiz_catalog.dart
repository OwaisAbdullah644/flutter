import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aspire_edge/quiz/quiz_attempt.dart';

class QuizCatalogPage extends StatelessWidget {
  final String userId;
  final String? selectedDepartment;

  const QuizCatalogPage({super.key, required this.userId, this.selectedDepartment});

  @override
  Widget build(BuildContext context) {
    // ✅ Base query (orderBy hata diya safe test ke liye)
    var query = FirebaseFirestore.instance
        .collection("quizzes")
        .where("isActive", isEqualTo: true);

    if (selectedDepartment != null) {
      query = query.where("department", isEqualTo: selectedDepartment);
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Available Quizzes")),
      body: StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "⚠ Error loading quizzes: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No quizzes available."));
          }

          final quizzes = snapshot.data!.docs;
          Map<String, List<Map<String, dynamic>>> groupedQuestions = {};

          for (var doc in quizzes) {
            final data = doc.data() as Map<String, dynamic>;

            // ✅ Skip invalid documents (missing options)
            if (data['options'] == null || data['options'] is! List) {
              debugPrint("⚠ Skipping doc ${doc.id} because 'options' is missing or not a list.");
              continue;
            }

            String dept = data['department'] ?? "General";
            groupedQuestions.putIfAbsent(dept, () => []);
            groupedQuestions[dept]!.add({"id": doc.id, ...data});
          }

          if (groupedQuestions.isEmpty) {
            return const Center(child: Text("No valid quizzes available."));
          }

          return ListView(
            padding: const EdgeInsets.all(10),
            children: groupedQuestions.entries.map((entry) {
              final questions = entry.value;

              // ✅ Check if at least 10 questions are available
              final isCompleteSet = questions.length >= 10;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  title: Text(
                    "Department: ${entry.key}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("${questions.length} questions available"),
                  trailing: Icon(
                    isCompleteSet ? Icons.arrow_forward_ios : Icons.warning_amber_rounded,
                    color: isCompleteSet ? Colors.blue : Colors.orange,
                  ),
                  onTap: isCompleteSet
                      ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizAttemptPage(
                          // ✅ Take exactly first 10 questions
                          questions: questions.take(10).toList(),
                          userId: userId,
                        ),
                      ),
                    );
                  }
                      : () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("At least 10 questions required to start quiz.")),
                    );
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
