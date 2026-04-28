import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../game_state.dart';
import 'home_screen.dart';
import 'ceremony_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _flutterTts.setLanguage("ar-SA");
    _checkTotalScore();
  }

  void _checkTotalScore() async {
    final gameState = context.read<GameState>();
    int total = gameState.scores.reduce((a, b) => a + b);
    if (total <= 0) {
      await _flutterTts.speak('يُرجى تحسين الأداء');
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    int total = gameState.scores.reduce((a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: Text('نتائج ${gameState.playerName}'),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Table(
                border: TableBorder.all(color: Colors.grey.shade300),
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Colors.orange),
                    children: [
                      _tableHeader('المستوى'),
                      _tableHeader('النقاط'),
                    ],
                  ),
                  ...List.generate(gameState.levelNames.length, (index) {
                    return TableRow(
                      children: [
                        _tableCell(gameState.levelNames[index]),
                        _tableCell(gameState.scores[index].toString()),
                      ],
                    );
                  }),
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey.shade100),
                    children: [
                      _tableCell('الإجمالي', isBold: true),
                      _tableCell(total.toString(), isBold: true),
                    ],
                  ),
                ],
              ),
              if (total <= 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'يُرجى تحسين الأداء',
                    style: TextStyle(color: Colors.red, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      gameState.saveCurrentPlayerScore();
                      gameState.resetGame();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('لاعب جديد', style: TextStyle(fontSize: 18)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      gameState.saveCurrentPlayerScore();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CeremonyScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      backgroundColor: const Color(0xFFD81B60),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('إنهاء اللعبة وتوزيع الجوائز', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _tableCell(String text, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 18),
        textAlign: TextAlign.center,
      ),
    );
  }
}
