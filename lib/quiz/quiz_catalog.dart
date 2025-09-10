import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'quiz_attempt.dart';

class QuizCatalogPage extends StatelessWidget {
  const QuizCatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Available Quizzes")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("quizzes")
            .where("isActive", isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final quizzes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              var quiz = quizzes[index];
              return Card(
                child: ListTile(
                  title: Text(quiz['questionText']),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => QuizAttemptPage(data: quiz),
                    ));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
