import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddQuizPage extends StatefulWidget {
  const AddQuizPage({super.key});

  @override
  State<AddQuizPage> createState() => _AddQuizPageState();
}

class _AddQuizPageState extends State<AddQuizPage> {
  final _formKey = GlobalKey<FormState>();
  String question = "", a = "", b = "", c = "", d = "", correct = "A";

  Future<void> addQuiz() async {
    await FirebaseFirestore.instance.collection("quizzes").add({
      "questionText": question,
      "optionA": a,
      "optionB": b,
      "optionC": c,
      "optionD": d,
      "correctAnswer": correct,
      "isActive": true,
      "createdAt": FieldValue.serverTimestamp(),
      "updatedAt": FieldValue.serverTimestamp(),
    });
    Navigator.pop(context); // go back to list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Quiz")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(decoration: const InputDecoration(labelText: "Question"), onSaved: (v) => question = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Option A"), onSaved: (v) => a = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Option B"), onSaved: (v) => b = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Option C"), onSaved: (v) => c = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Option D"), onSaved: (v) => d = v!),
              DropdownButtonFormField(
                value: correct,
                items: ["A", "B", "C", "D"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => correct = val!),
                decoration: const InputDecoration(labelText: "Correct Answer"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                child: const Text("Save"),
                onPressed: () {
                  _formKey.currentState!.save();
                  addQuiz();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
