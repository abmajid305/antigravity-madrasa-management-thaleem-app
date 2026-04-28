import 'package:flutter/material.dart';

class PlayerScore {
  final String name;
  final int totalScore;

  PlayerScore({required this.name, required this.totalScore});
}


class GameState extends ChangeNotifier {
  String _playerName = '';
  int _currentLevelIndex = 0; // 0-indexed: 0=Basic, 1=Fatha, 2=Kasra, 3=Damma, 4=Words
  List<int> _scores = [0, 0, 0, 0, 0];
  int _mistakes = 0;
  int _score = 0;
  List<PlayerScore> _allPlayersScores = [];
  String _lastPlayerName = '';
  
  String get playerName => _playerName;
  int get currentLevelIndex => _currentLevelIndex;
  List<int> get scores => _scores;
  int get mistakes => _mistakes;
  int get score => _score;
  List<PlayerScore> get allPlayersScores => _allPlayersScores;
  String get lastPlayerName => _lastPlayerName;

  final List<String> levelNames = [
    'الحروف الأساسية',
    'الفتحة',
    'الكسرة',
    'الضمة',
    'الكلمات',
  ];

  void setPlayerName(String name) {
    _playerName = name.isEmpty ? 'بطل' : name;
    notifyListeners();
  }

  void resetMistakes() {
    _mistakes = 0;
    notifyListeners();
  }

  void addMistake() {
    _mistakes++;
    notifyListeners();
  }

  void addScore(int value) {
    _score += value;
    notifyListeners();
  }

  void setScore(int value) {
    _score = value;
    notifyListeners();
  }

  void updateLevelScore() {
    _scores[_currentLevelIndex] = _score;
    notifyListeners();
  }

  void saveCurrentPlayerScore() {
    int total = _scores.reduce((a, b) => a + b);
    _lastPlayerName = _playerName;
    // Check if player already exists in the list to avoid duplicates if they click multiple times
    _allPlayersScores.removeWhere((p) => p.name == _playerName);
    _allPlayersScores.add(PlayerScore(name: _playerName, totalScore: total));
    notifyListeners();
  }

  void nextLevel() {
    if (_currentLevelIndex < levelNames.length - 1) {
      _currentLevelIndex++;
      _score = 0;
      _mistakes = 0;
      notifyListeners();
    }
  }

  void resetGame() {
    _currentLevelIndex = 0;
    _scores = [0, 0, 0, 0, 0];
    _score = 0;
    _mistakes = 0;
    notifyListeners();
  }
}
