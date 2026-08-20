import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';

class Puzzle {
  final String emoji1;
  final String emoji2;
  final String answer;

  Puzzle({required this.emoji1, required this.emoji2, required this.answer});
}

class GameProvider extends ChangeNotifier {
  final List<Puzzle> _puzzles = [
    Puzzle(emoji1: '☀️', emoji2: '🌻', answer: 'SUNFLOWER'),
    Puzzle(emoji1: '❄️', emoji2: '👨', answer: 'SNOWMAN'),
    Puzzle(emoji1: '🌧️', emoji2: '🏹', answer: 'RAINBOW'),
    Puzzle(emoji1: '🌙', emoji2: '🚶', answer: 'MOONWALK'),
    Puzzle(emoji1: '🍯', emoji2: '🐝', answer: 'HONEYBEE'),
    Puzzle(emoji1: '🏀', emoji2: '🧺', answer: 'BASKETBALL'),
    Puzzle(emoji1: '🦷', emoji2: '🖌️', answer: 'TOOTHBRUSH'),
    Puzzle(emoji1: '🔥', emoji2: '🪰', answer: 'FIREFLY'),
    Puzzle(emoji1: '⭐', emoji2: '🐟', answer: 'STARFISH'),
    Puzzle(emoji1: '🥞', emoji2: '🍰', answer: 'PANCAKE'),
  ];

  int _currentIndex = 0;
  List<String> _currentGuess = [];
  List<String> _availableLetters = [];
  int _score = 0;

  int get currentIndex => _currentIndex;
  List<String> get currentGuess => _currentGuess;
  List<String> get availableLetters => _availableLetters;
  int get score => _score;
  Puzzle get currentPuzzle => _puzzles[_currentIndex];
  bool get isGameOver => _currentIndex >= _puzzles.length;

  GameProvider() {
    _setupPuzzle();
  }

  void _setupPuzzle() {
    if (isGameOver) return;
    
    final puzzle = currentPuzzle;
    _currentGuess = List.filled(puzzle.answer.length, '');
    
    List<String> letters = puzzle.answer.split('');
    Random random = Random();
    
    // Add some random letters to make it a challenge
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    while (letters.length < 16) {
      letters.add(alphabet[random.nextInt(alphabet.length)]);
    }
    letters.shuffle();
    _availableLetters = letters;
  }

  void guessLetter(String letter, int indexInGrid) {
    // Find first empty slot in the guess
    int emptySlot = _currentGuess.indexOf('');
    if (emptySlot != -1) {
      _currentGuess[emptySlot] = letter;
      
      // Remove the used letter from the grid by replacing it with a null/empty state
      // For simplicity in this UI, we mark it as used or just leave it. 
      // Let's replace the specific grid index with an empty string to show it's used.
      _availableLetters[indexInGrid] = ''; 
      
      notifyListeners();

      if (_isAnswerCorrect()) {
        _score += 10;
        _currentIndex++;
        Future.delayed(Duration(milliseconds: 500), () {
          _setupPuzzle();
          notifyListeners();
        });
      }
    }
  }

  void removeLetter(int slotIndex) {
    String letter = _currentGuess[slotIndex];
    if (letter == '') return;

    // Put the letter back into the available letters grid
    int emptyGridSlot = _availableLetters.indexOf('');
    if (emptyGridSlot != -1) {
      _availableLetters[emptyGridSlot] = letter;
    } else {
      // This case shouldn't happen given the logic, but for safety:
      _availableLetters.add(letter);
    }

    _currentGuess[slotIndex] = '';
    notifyListeners();
  }

  void useHint() {
    int emptySlot = -1;
    List<int> emptyIndices = [];
    for (int i = 0; i < _currentGuess.length; i++) {
      if (_currentGuess[i] == '') emptyIndices.add(i);
    }

    if (emptyIndices.isNotEmpty) {
      emptySlot = emptyIndices[Random().nextInt(emptyIndices.length)];
      String correctLetter = currentPuzzle.answer[emptySlot];
      
      // Find that letter in the available grid
      int letterIndex = _availableLetters.indexOf(correctLetter);
      if (letterIndex != -1) {
        _currentGuess[emptySlot] = correctLetter;
        _availableLetters[letterIndex] = '';
        _score = max(0, _score - 2); // Penalty for hint
        notifyListeners();
      }
    }
  }

  bool _isAnswerCorrect() {
    return _currentGuess.join('') == currentPuzzle.answer;
  }

  void resetGame() {
    _currentIndex = 0;
    _score = 0;
    _setupPuzzle();
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: MaterialApp(
        title: 'Emoji Equation Game',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => Home(),
          '/game': (context) => GameScreen(),
          '/result': (context) => ResultScreen(),
        },
      ),
    ),
  );
}

class Home extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Emoji\nEquation',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Combine emojis to find the word!',
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
            SizedBox(height: 50),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/game'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('START GAME', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GameProvider>(context);
    final puzzle = provider.currentPuzzle;

    if (provider.isGameOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/result');
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Score: ${provider.score}'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          SizedBox(height: 40),
          // Equation Area
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(puzzle.emoji1, style: TextStyle(fontSize: 60)),
              Text(' + ', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              Text(puzzle.emoji2, style: TextStyle(fontSize: 60)),
              Text(' = ', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              Icon(Icons.help_outline, size: 60, color: Colors.grey),
            ],
          ),
          SizedBox(height: 40),
          // Answer Slots
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: List.generate(puzzle.answer.length, (index) {
              return GestureDetector(
                onTap: () => provider.removeLetter(index),
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.1),
                    border: Border.all(color: Colors.indigo, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    provider.currentGuess[index],
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                ),
              );
            }),
          ),
          Spacer(),
          // Letter Grid
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: provider.availableLetters.length,
                  itemBuilder: (context, index) {
                    String letter = provider.availableLetters[index];
                    return GestureDetector(
                      onTap: () {
                        if (letter != '') {
                          provider.guessLetter(letter, index);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: letter == '' ? Colors.transparent : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: letter == '' ? [] : [
                            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                          ],
                          border: Border.all(
                            color: letter == '' ? Colors.transparent : Colors.indigo,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          letter,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => provider.useHint(),
                  icon: Icon(Icons.lightbulb),
                  label: Text('HINT (-2 pts)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
                SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GameProvider>(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events, size: 100, color: Colors.amber),
            SizedBox(height: 20),
            Text(
              'Game Complete!',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 10),
            Text(
              'Your Final Score',
              style: TextStyle(fontSize: 20, color: Colors.white70),
            ),
            Text(
              '${provider.score}',
              style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                provider.resetGame();
                Navigator.pushReplacementNamed(context, '/game');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('PLAY AGAIN', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/'),
              child: Text('Back to Home', style: TextStyle(color: Colors.white60)),
            ),
          ],
        ),
      ),
    );
  }
}