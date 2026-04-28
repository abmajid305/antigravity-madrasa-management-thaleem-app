import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../game_state.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  String? _selectedItem;
  int _selectedTime = 60;
  final FlutterTts _flutterTts = FlutterTts();

  final List<List<String>> _levelData = [
    ['ا','ب','ت','ث','ج','ح','خ','د','ذ','ر','ز','س','ش','ص','ض','ط','ظ','ع','غ','ف','ق','ك','ل','م','ن','ه','و','ي'],
    ['اَ','بَ','تَ','ثَ','جَ','حَ','خَ','دَ','ذَ','رَ','زَ','سَ','شَ','صَ','ضَ','طَ','ظَ','عَ','غَ','فَ','قَ','كَ','لَ','مَ','نَ','هَ','وَ','يَ'],
    ['اِ','بِ','تِ','ثِ','جِ','حِ','خِ','دِ','ذِ','رِ','زِ','سِ','شِ','صِ','ضِ','طِ','ظِ','عِ','غِ','فِ','قِ','كِ','لِ','مِ','نِ','هِ','وِ','يِ'],
    ['اُ','بُ','تُ','ثُ','جُ','حُ','خُ','دُ','ذُ','رُ','زُ','سُ','شُ','صُ','ضُ','طُ','ظُ','عُ','غُ','فُ','قُ','كُ','لُ','مُ','نُ','هُ','وُ','يُ'],
    ['اَدَبٌ','اِبْنٌ','اُمٌّ','اِبَرٌ','مَهْدٌ','وَرْدٌ'],
  ];

  final Map<String, String> _letterNames = {
    'ا':'ألف','ب':'باء','ت':'تاء','ث':'ثاء','ج':'جيم',
    'ح':'حاء','خ':'خاء','د':'دال','ذ':'ذال','ر':'راء',
    'ز':'زاي','س':'سين','ش':'شين','ص':'صاد','ض':'ضاد',
    'ط':'طاء','ظ':'ظاء','ع':'عين','غ':'غين','ف':'فاء',
    'ق':'قاف','ك':'كاف','ل':'لام','م':'ميم','ن':'نون',
    'ه':'هاء','و':'واو','ي':'ياء'
  };

  @override
  void initState() {
    super.initState();
    _flutterTts.setLanguage("ar-SA");
    _flutterTts.setSpeechRate(0.5);
  }

  void _speak(String text) async {
    String toSpeak = text;
    int currentLevel = context.read<GameState>().currentLevelIndex;
    if (currentLevel == 0 && _letterNames.containsKey(text)) {
      toSpeak = _letterNames[text]!;
    }
    await _flutterTts.speak(toSpeak);
  }

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final items = _levelData[gameState.currentLevelIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر حرفًا لنبدأ!'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  children: [
                    const Text(
                      'تعليم الإسلام - مدرسة بادجاراكارا',
                      style: TextStyle(fontSize: 18, color: Color(0xFF1E88E5), fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'المستوى ${gameState.currentLevelIndex + 1}: ${gameState.levelNames[gameState.currentLevelIndex]}',
                      style: const TextStyle(fontSize: 22, color: Color(0xFFFF9800), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = _selectedItem == item;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedItem = item;
                        });
                        _speak(item);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..scale(isSelected ? 1.2 : 1.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isSelected
                              ? const LinearGradient(colors: [Colors.green, Colors.lightGreen])
                              : const LinearGradient(colors: [Color(0xFFFFCA28), Color(0xFFFFB300)]),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: item.length > 2 ? 24 : 32,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('اختر الوقت:', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 20),
                        DropdownButton<int>(
                          value: _selectedTime,
                          items: const [
                            DropdownMenuItem(value: 30, child: Text('30 ثانية')),
                            DropdownMenuItem(value: 60, child: Text('60 ثانية')),
                            DropdownMenuItem(value: 90, child: Text('90 ثانية')),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedTime = val!;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_selectedItem != null)
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GameScreen(
                                targetItem: _selectedItem!,
                                initialTime: _selectedTime,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                        ),
                        child: const Text('ابدأ المستوى', style: TextStyle(fontSize: 22)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
