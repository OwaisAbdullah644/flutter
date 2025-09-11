import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResultPage extends StatelessWidget {
  final String userId;
  final int totalScore;
  final int totalQuestions;
  final String attemptId; // ✅ added

  const QuizResultPage({
    super.key,
    required this.userId,
    required this.totalScore,
    required this.totalQuestions,
    required this.attemptId,
  });

  Future<Map<String, int>> _fetchSkillScores() async {
    final query = await FirebaseFirestore.instance
        .collection("attempts")
        .where("userId", isEqualTo: userId)
        .where("attemptId", isEqualTo: attemptId) // ✅ fetch only this attempt
        .get();

    Map<String, int> skillScores = {};
    for (var doc in query.docs) {
      var data = doc.data();
      String skill = data['selectedSkill'] ?? "Unknown";
      int score = data['score'] ?? 0;
      skillScores[skill] = (skillScores[skill] ?? 0) + score;
    }

    return skillScores;
  }

  String _suggestCareer(Map<String, int> skillScores) {
    if (skillScores.isEmpty) return "No data";

    var sorted = skillScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    String topSkill = sorted.first.key;

    switch (topSkill) {
      case "Technical":
        return "💻 Recommended Career: Software Engineer";
      case "Communication":
        return "🗣 Recommended Career: HR / Public Speaker";
      case "Leadership":
        return "👑 Recommended Career: Project Manager";
      case "Creativity":
        return "🎨 Recommended Career: Designer / Content Creator";
      default:
        return "🤔 Recommended Career: Explore More Fields!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quiz Result")),
      body: FutureBuilder<Map<String, int>>(
        future: _fetchSkillScores(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No attempts found."));
          }

          final skillScores = snapshot.data!;
          final careerSuggestion = _suggestCareer(skillScores);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Your Total Score: $totalScore / $totalQuestions",
                  style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                const Text("Skill Breakdown:",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                ...skillScores.entries.map((entry) {
                  return ListTile(
                    title: Text(entry.key),
                    trailing: Text(
                      entry.value.toString(),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  );
                }),

                const Divider(),
                Text(
                  careerSuggestion,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue),
                ),

                const Spacer(),
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.home),
                    label: const Text("Back to Quiz Catalog"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
