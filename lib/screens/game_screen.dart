import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../game_state.dart';
import 'summary_screen.dart';
import 'level_selection_screen.dart';

class GameScreen extends StatefulWidget {
  final String targetItem;
  final int initialTime;

  const GameScreen({
    super.key,
    required this.targetItem,
    required this.initialTime,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int _timeLeft;
  Timer? _gameTimer;
  Timer? _popTimer;
  Timer? _speakTimer;
  final List<PopItem> _items = [];
  final Random _random = Random();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isGameOver = false;

  final List<List<String>> _levelData = [
    ['ا','ب','ت','ث','ج','ح','خ','د','ذ','ر','ز','س','ش','ص','ض','ط','ظ','ع','غ','ف','ق','ك','ل','م','ن','ه','و','ي'],
    ['اَ','بَ','تَ','ثَ','جَ','حَ','خَ','دَ','ذَ','رَ','زَ','سَ','شَ','صَ','ضَ','طَ','ظَ','عَ','غَ','فَ','قَ','كَ','لَ','مَ','نَ','هَ','وَ','يَ'],
    ['اِ','بِ','تِ','ثِ','جِ','حِ','خِ','دِ','ذِ','رِ','زِ','سِ','شِ','صِ','ضِ','طِ','ظِ','عِ','غِ','فِ','قِ','كِ','لِ','مِ','نِ','هِ','وِ','يِ'],
    ['اُ','بُ','تُ','ثُ','جُ','حُ','خُ','دُ','ذُ','رُ','زُ','سُ','شُ','صُ','ضُ','طُ','ظُ','عُ','غُ','فُ','قُ','كُ','لُ','مُ','نُ','هُ','وُ','يُ'],
    ['اَدَبٌ','اِبْنٌ','اُمٌّ','اِبَرٌ','مَهْدٌ','وَرْدٌ'],
  ];

  @override
  void initState() {
    super.initState();
    _timeLeft = widget.initialTime;
    _flutterTts.setLanguage("ar-SA");
    _flutterTts.setSpeechRate(0.6);
    
    context.read<GameState>().setScore(0);
    context.read<GameState>().resetMistakes();

    _startGame();
    _speak('مدرسة بادجاراكارا');
    _speak(widget.targetItem);
  }

  void _speak(String text) async {
    await _flutterTts.speak(text);
  }

  void _startGame() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _endGame();
        }
      });
    });

    _popTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      if (!_isGameOver) {
        _spawnItem();
      }
    });

    _speakTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!_isGameOver) {
        _speak(widget.targetItem);
      }
    });
  }

  void _spawnItem() {
    final gameState = context.read<GameState>();
    final currentLevelItems = _levelData[gameState.currentLevelIndex];
    
    bool isCorrect = _random.nextDouble() < 0.35;
    String letter = isCorrect ? widget.targetItem : currentLevelItems[_random.nextInt(currentLevelItems.length)];
    
    if (!isCorrect && letter == widget.targetItem) {
      int idx = currentLevelItems.indexOf(widget.targetItem);
      letter = currentLevelItems[(idx + 1) % currentLevelItems.length];
    }

    final id = DateTime.now().millisecondsSinceEpoch;
    final newItem = PopItem(
      id: id,
      text: letter,
      top: _random.nextDouble() * (MediaQuery.of(context).size.height * 0.5),
      left: _random.nextDouble() * (MediaQuery.of(context).size.width - 100),
    );

    setState(() {
      _items.add(newItem);
    });

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        setState(() {
          _items.removeWhere((item) => item.id == id);
        });
      }
    });
  }

  void _handleTap(PopItem item) {
    if (_isGameOver) return;

    bool isCorrect = item.text == widget.targetItem;
    final gameState = context.read<GameState>();

    setState(() {
      item.isPopped = true;
      item.isCorrect = isCorrect;
    });

    if (isCorrect) {
      gameState.addScore(5);
      _speak('صحيح ممتاز');
    } else {
      gameState.addScore(-5);
      gameState.addMistake();
      _speak('خطأ');
      
      // Check mistake limit
      int limit = [0, 4, 3, 2, 2][gameState.currentLevelIndex];
      if (limit > 0 && gameState.mistakes >= limit) {
        _endGame();
      }
    }

    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() {
          _items.removeWhere((i) => i.id == item.id);
        });
      }
    });
  }

  void _endGame() {
    if (_isGameOver) return;
    setState(() {
      _isGameOver = true;
    });
    _gameTimer?.cancel();
    _popTimer?.cancel();
    _speakTimer?.cancel();

    final gameState = context.read<GameState>();
    gameState.updateLevelScore();

    bool passed = gameState.score >= 30;

    if (passed && gameState.currentLevelIndex < 4) {
      _speak('تهانينا انتقل إلى المستوى التالي');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          gameState.nextLevel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
          );
        }
      });
    } else {
      if (!passed) {
        _speak('حاول مرة أخرى');
      } else {
        _speak('أحسنت انتهت المستويات');
      }
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SummaryScreen()),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _popTimer?.cancel();
    _speakTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                   _infoBadge('النقاط: ${gameState.score}', Colors.indigo),
                   _infoBadge('الوقت: $_timeLeft', Colors.orange),
                   _infoBadge('الأخطاء: ${gameState.mistakes}', Colors.red),
                ],
              ),
            ),
            const Text(
              'اضغط على الحرف الصحيح:',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textDirection: TextDirection.rtl,
            ),
            Text(
              widget.targetItem,
              style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.pink),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 4, style: BorderStyle.none),
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white.withOpacity(0.5),
                  image: const DecorationImage(
                    image: AssetImage('assets/logo.png',),
                    opacity: 0.1,
                    scale: 3,
                  )
                ),
                child: Stack(
                  children: _items.map((item) {
                    return Positioned(
                      top: item.top,
                      left: item.left,
                      child: GestureDetector(
                        onTap: () => _handleTap(item),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: child,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.isPopped 
                                  ? (item.isCorrect ? Colors.green : Colors.red)
                                  : Colors.pink.withOpacity(0.9),
                              border: Border.all(color: Colors.pinkAccent, width: 3),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)]
                            ),
                            child: Center(
                              child: Text(
                                item.text,
                                style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        textDirection: TextDirection.rtl,
      ),
    );
  }
}

class PopItem {
  final int id;
  final String text;
  final double top;
  final double left;
  bool isPopped = false;
  bool isCorrect = false;

  PopItem({required this.id, required this.text, required this.top, required this.left});
}
