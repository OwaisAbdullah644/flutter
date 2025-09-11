import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddQuizPage extends StatefulWidget {
  const AddQuizPage({super.key});

  @override
  State<AddQuizPage> createState() => _AddQuizPageState();
}

class _AddQuizPageState extends State<AddQuizPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _deptCtrl = TextEditingController();
  final _qCtrl = TextEditingController();
  final _hintCtrl = TextEditingController();

  final _aCtrl = TextEditingController();
  final _bCtrl = TextEditingController();
  final _cCtrl = TextEditingController();
  final _dCtrl = TextEditingController();

  final _aScoreCtrl = TextEditingController();
  final _bScoreCtrl = TextEditingController();
  final _cScoreCtrl = TextEditingController();
  final _dScoreCtrl = TextEditingController();

  String difficulty = "Easy";

  // Skill dropdown values
  final List<String> skills = ["Communication", "Technical", "Leadership", "Creativity"];
  String aSkill = "Communication";
  String bSkill = "Communication";
  String cSkill = "Communication";
  String dSkill = "Communication";

  int questionCount = 0; // ✅ live count of questions in current department

  @override
  void initState() {
    super.initState();
    _deptCtrl.addListener(_fetchQuestionCount);
  }

  Future<void> _fetchQuestionCount() async {
    if (_deptCtrl.text.isEmpty) {
      setState(() => questionCount = 0);
      return;
    }
    final snapshot = await FirebaseFirestore.instance
        .collection("quizzes")
        .where("department", isEqualTo: _deptCtrl.text.trim())
        .get();

    setState(() => questionCount = snapshot.docs.length);
  }

  Future<void> addQuestion() async {
    if (questionCount >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ You already have 10 questions for this department."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("quizzes").add({
      "department": _deptCtrl.text.trim(),
      "difficulty": difficulty,
      "questionText": _qCtrl.text.trim(),
      "hint": _hintCtrl.text.trim(),
      "options": [
        {"label": _aCtrl.text.trim(), "skill": aSkill, "score": int.tryParse(_aScoreCtrl.text) ?? 0},
        {"label": _bCtrl.text.trim(), "skill": bSkill, "score": int.tryParse(_bScoreCtrl.text) ?? 0},
        {"label": _cCtrl.text.trim(), "skill": cSkill, "score": int.tryParse(_cScoreCtrl.text) ?? 0},
        {"label": _dCtrl.text.trim(), "skill": dSkill, "score": int.tryParse(_dScoreCtrl.text) ?? 0},
      ],
      "isActive": true,
      "createdAt": FieldValue.serverTimestamp(),
      "updatedAt": FieldValue.serverTimestamp(),
    });

    _clearFields();
    _fetchQuestionCount(); // refresh counter

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ Question Added! Total: ${questionCount + 1}/10")),
    );
  }

  void _clearFields() {
    _qCtrl.clear();
    _hintCtrl.clear();
    _aCtrl.clear();
    _bCtrl.clear();
    _cCtrl.clear();
    _dCtrl.clear();
    _aScoreCtrl.clear();
    _bScoreCtrl.clear();
    _cScoreCtrl.clear();
    _dScoreCtrl.clear();
    setState(() {
      difficulty = "Easy";
      aSkill = bSkill = cSkill = dSkill = "Communication";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Career Path Question")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _deptCtrl,
                      decoration: const InputDecoration(labelText: "Department (e.g. IT, Business)"),
                      validator: (v) => v!.isEmpty ? "Enter department" : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: questionCount >= 10 ? Colors.red : Colors.blue,
                    child: Text(
                      "$questionCount",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: difficulty,
                items: ["Easy", "Medium", "Hard"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => difficulty = val!),
                decoration: const InputDecoration(labelText: "Difficulty Level"),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _qCtrl,
                decoration: const InputDecoration(labelText: "Question"),
                validator: (v) => v!.isEmpty ? "Enter question" : null,
              ),
              TextFormField(
                controller: _hintCtrl,
                decoration: const InputDecoration(labelText: "Optional Hint / Explanation"),
              ),
              const SizedBox(height: 10),

              _buildOptionField("Option A", _aCtrl, aSkill, (val) => setState(() => aSkill = val!), _aScoreCtrl),
              _buildOptionField("Option B", _bCtrl, bSkill, (val) => setState(() => bSkill = val!), _bScoreCtrl),
              _buildOptionField("Option C", _cCtrl, cSkill, (val) => setState(() => cSkill = val!), _cScoreCtrl),
              _buildOptionField("Option D", _dCtrl, dSkill, (val) => setState(() => dSkill = val!), _dScoreCtrl),

              const SizedBox(height: 20),
              ElevatedButton(
                child: const Text("Save & Add Another"),
                onPressed: () {
                  if (_formKey.currentState!.validate()) addQuestion();
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                child: const Text("Done"),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionField(
      String label,
      TextEditingController textCtrl,
      String selectedSkill,
      Function(String) onSkillChange,
      TextEditingController scoreCtrl,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: textCtrl,
          decoration: InputDecoration(labelText: label),
          validator: (v) => v!.isEmpty ? "Enter $label" : null,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                value: selectedSkill,
                items: skills.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => onSkillChange(val!),
                decoration: const InputDecoration(labelText: "Skill"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 1,
              child: TextFormField(
                controller: scoreCtrl,
                decoration: const InputDecoration(labelText: "Score"),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
