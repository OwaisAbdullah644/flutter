import 'package:aspire_edge/admin/add_quiz.dart';
import 'package:aspire_edge/admin/quiz_list.dart';
import 'package:aspire_edge/quiz/quiz_catalog.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AspireEdge Quiz',
      theme: ThemeData(primarySwatch: Colors.blue),

      // ✅ Start from Quiz Catalog Page (with dummy userId)
      home: QuizCatalogPage(userId: 'userId')
    );
  }
}
