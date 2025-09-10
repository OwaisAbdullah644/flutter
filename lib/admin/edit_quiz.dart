import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditQuizPage extends StatefulWidget {
  final String docId;
  final dynamic data;
  const EditQuizPage({super.key, required this.docId, required this.data});

  @override
  State<EditQuizPage> createState() => _EditQuizPageState();
}

class _EditQuizPageState extends State<EditQuizPage> {
  final _formKey = GlobalKey<FormState>();
  late String question, a, b, c, d, correct;

  @override
  void initState() {
    super.initState();
    question = widget.data['questionText'];
    a = widget.data['optionA'];
    b = widget.data['optionB'];
    c = widget.data['optionC'];
    d = widget.data['optionD'];
    correct = widget.data['correctAnswer'];
  }

  Future<void> updateQuiz() async {
    await FirebaseFirestore.instance.collection("quizzes").doc(widget.docId).update({
      "questionText": question,
      "optionA": a,
      "optionB": b,
      "optionC": c,
      "optionD": d,
      "correctAnswer": correct,
      "updatedAt": FieldValue.serverTimestamp(),
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Quiz")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(initialValue: question, onSaved: (v) => question = v!, decoration: const InputDecoration(labelText: "Question")),
              TextFormField(initialValue: a, onSaved: (v) => a = v!, decoration: const InputDecoration(labelText: "Option A")),
              TextFormField(initialValue: b, onSaved: (v) => b = v!, decoration: const InputDecoration(labelText: "Option B")),
              TextFormField(initialValue: c, onSaved: (v) => c = v!, decoration: const InputDecoration(labelText: "Option C")),
              TextFormField(initialValue: d, onSaved: (v) => d = v!, decoration: const InputDecoration(labelText: "Option D")),
              DropdownButtonFormField(
                value: correct,
                items: ["A", "B", "C", "D"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => correct = val!),
                decoration: const InputDecoration(labelText: "Correct Answer"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                child: const Text("Update"),
                onPressed: () {
                  _formKey.currentState!.save();
                  updateQuiz();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
