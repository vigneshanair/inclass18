import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/question.dart';

class QuizScreen extends StatefulWidget {
  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = [];
  int _currentQ = 0;
  int _score = 0;

  bool _loading = true;
  bool _answered = false;
  String _selected = "";
  String _feedback = "";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final q = await ApiService.fetchQuestions();
      setState(() {
        _questions = q;
        _loading = false;
      });
    } catch (e) {
      print(e);
    }
  }

  void _submit(String ans) {
    final correct = _questions[_currentQ].correctAnswer;

    setState(() {
      _answered = true;
      _selected = ans;

      if (ans == correct) {
        _score++;
        _feedback = "Correct! The answer is $correct.";
      } else {
        _feedback = "Incorrect. Correct answer: $correct.";
      }
    });
  }

  void _next() {
    setState(() {
      _currentQ++;
      _answered = false;
      _selected = "";
      _feedback = "";
    });
  }

  Widget _optionBtn(String opt) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton(
        onPressed: _answered ? null : () => _submit(opt),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
        child: Text(opt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentQ >= _questions.length) {
      return Scaffold(
        body: Center(
          child: Text(
            "Quiz Completed!\nScore: $_score / ${_questions.length}",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24),
          ),
        ),
      );
    }

    final q = _questions[_currentQ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Trivia Quiz"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Question ${_currentQ + 1} / ${_questions.length}",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            Text(q.question, style: TextStyle(fontSize: 18)),

            SizedBox(height: 20),

            ...q.options.map((e) => _optionBtn(e)),

            SizedBox(height: 20),

            if (_answered)
              Text(
                _feedback,
                style: TextStyle(
                  fontSize: 16,
                  color: _selected == q.correctAnswer
                      ? Colors.green
                      : Colors.red,
                ),
              ),

            if (_answered)
              Center(
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black87,
                  ),
                  child: Text("Next Question"),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
