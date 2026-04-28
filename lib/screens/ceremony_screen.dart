import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../game_state.dart';
import 'home_screen.dart';

class CeremonyScreen extends StatefulWidget {
  const CeremonyScreen({super.key});

  @override
  State<CeremonyScreen> createState() => _CeremonyScreenState();
}

class _CeremonyScreenState extends State<CeremonyScreen> {
  late ConfettiController _confettiController;
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 10));
    _flutterTts.setLanguage("ar-SA");
    
    final gameState = context.read<GameState>();
    final sortedPlayers = List<PlayerScore>.from(gameState.allPlayersScores)
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));

    // Get the score of the player who just finished
    final lastPlayerScore = gameState.allPlayersScores.firstWhere(
      (p) => p.name == gameState.lastPlayerName,
      orElse: () => PlayerScore(name: '', totalScore: 0),
    ).totalScore;

    // Only celebrate if the top score is positive AND the current player got a positive score
    if (sortedPlayers.isNotEmpty && sortedPlayers.first.totalScore > 0 && lastPlayerScore > 0) {
      _confettiController.play();
      
      // Handle ties for announcement
      int maxScore = sortedPlayers.first.totalScore;
      List<String> winners = sortedPlayers
          .where((p) => p.totalScore == maxScore)
          .map((p) => p.name)
          .toList();
      
      String announcement = 'تهانينا من تعليم الإسلام مدرسة بادجاراكارا. ';
      if (winners.length == 1) {
        announcement += 'الفائز الأول ${winners.first}';
      } else {
        announcement += 'الفائزون الأوائل هم ${winners.join(' و ')}';
      }
      
      _flutterTts.speak(announcement);
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final sortedPlayers = List<PlayerScore>.from(gameState.allPlayersScores)
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));

    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, Color(0xFFFCE4EC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  const Text(
                    '🏆 حفل التكريم الرسمي 🏆',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFD81B60)),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'تعليم الإسلام - مدرسة بادجاراكارا',
                    style: TextStyle(fontSize: 20, color: Color(0xFF1E88E5), fontWeight: FontWeight.bold),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: sortedPlayers.isEmpty
                        ? const Center(child: Text('لا توجد نتائج بعد'))
                        : Column(
                            children: [
                              // Topper Section - Only show if the top score is positive
                              if (sortedPlayers.first.totalScore > 0)
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.amber, width: 2),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
                                      ...() {
                                        int maxScore = sortedPlayers.first.totalScore;
                                        List<PlayerScore> winners = sortedPlayers.where((p) => p.totalScore == maxScore).toList();
                                        return winners.map((p) => Text(
                                          p.name,
                                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                                        ));
                                      }(),
                                      Text(
                                        sortedPlayers.where((p) => p.totalScore == sortedPlayers.first.totalScore).length > 1 
                                          ? '🥇 الفائزون الأوائل 🥇' 
                                          : '🥇 الفائز الأول 🥇',
                                        style: const TextStyle(fontSize: 24, color: Colors.amber, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        'الإجمالي: ${sortedPlayers.first.totalScore}',
                                        style: const TextStyle(fontSize: 20),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 20),
                              const Text(
                                'لوحة الصدارة',
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                              const Divider(indent: 50, endIndent: 50),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: sortedPlayers.length,
                                  itemBuilder: (context, index) {
                                    final player = sortedPlayers[index];
                                    final isLastPlayer = player.name == gameState.lastPlayerName;
                                    
                                    return Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isLastPlayer ? Colors.blue.withOpacity(0.1) : null,
                                        borderRadius: BorderRadius.circular(10),
                                        border: isLastPlayer ? Border.all(color: Colors.blue.shade300) : null,
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: index == 0 ? Colors.amber : Colors.blue.shade100,
                                          child: Text('${index + 1}'),
                                        ),
                                        title: Text(
                                          player.name + (isLastPlayer ? ' (أنت)' : ''),
                                          style: TextStyle(
                                            fontWeight: (index == 0 || isLastPlayer) ? FontWeight.bold : FontWeight.normal,
                                            fontSize: 18,
                                            color: isLastPlayer ? Colors.blue.shade800 : null,
                                          ),
                                        ),
                                        trailing: Text(
                                          '${player.totalScore} نقطة',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      gameState.resetGame();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                      backgroundColor: const Color(0xFFD81B60),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    ),
                    child: const Text('ابدأ لعبة جديدة', style: TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }
}
