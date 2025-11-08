import 'package:flutter/material.dart';
import '../models/flashcard.dart';
import '../widgets/flashcard_item.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({Key? key}) : super(key: key);

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<Flashcard> _flashcards = [];
  int _learnedCount = 0;
  int _idCounter = 1;

  @override
  void initState() {
    super.initState();
    _loadInitialFlashcards();
  }

  void _loadInitialFlashcards() {
    final initialCards = [
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is Flutter?',
        answer: 'Flutter is an open-source UI toolkit by Google for building natively compiled applications.',
      ),
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is a Widget in Flutter?',
        answer: 'Widgets are the building blocks of a Flutter app\'s user interface.',
      ),
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is setState() used for?',
        answer: 'setState() notifies the framework that the internal state has changed and triggers a rebuild.',
      ),
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is the difference between StatelessWidget and StatefulWidget?',
        answer: 'StatelessWidget is immutable, while StatefulWidget maintains mutable state.',
      ),
    ];

    for (var card in initialCards) {
      _flashcards.add(card);
      _listKey.currentState?.insertItem(_flashcards.length - 1);
    }
  }

  Future<void> _refreshFlashcards() async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 2));

    // Generate new quiz set
    final newCards = [
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is Dart?',
        answer: 'Dart is the programming language used to write Flutter applications.',
      ),
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is hot reload?',
        answer: 'Hot reload allows you to see changes instantly without losing app state.',
      ),
      Flashcard(
        id: '${_idCounter++}',
        question: 'What is a BuildContext?',
        answer: 'BuildContext represents the location of a widget in the widget tree.',
      ),
    ];

    setState(() {
      _flashcards.clear();
      _learnedCount = 0;
    });

    for (int i = 0; i < newCards.length; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      _flashcards.add(newCards[i]);
      _listKey.currentState?.insertItem(i);
    }
  }

  void _addNewFlashcard() {
    final newCard = Flashcard(
      id: '${_idCounter++}',
      question: 'What is an AnimatedList?',
      answer: 'AnimatedList is a scrollable container that animates items when inserted or removed.',
    );

    setState(() {
      _flashcards.insert(0, newCard);
    });
    _listKey.currentState?.insertItem(0);
  }

  void _removeFlashcard(int index) {
    final removedCard = _flashcards[index];
    setState(() {
      _flashcards.removeAt(index);
      _learnedCount++;
    });

    _listKey.currentState?.removeItem(
      index,
          (context, animation) => FlashcardItem(
        flashcard: removedCard,
        onDismissed: () {},
        animation: animation,
      ),
      duration: const Duration(milliseconds: 400),
    );
  }

  Widget _buildFlashcardItem(
      BuildContext context,
      int index,
      Animation<double> animation,
      ) {
    return FlashcardItem(
      flashcard: _flashcards[index],
      onDismissed: () => _removeFlashcard(index),
      animation: animation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCards = _flashcards.length + _learnedCount;
    final progressText = totalCards > 0
        ? '$_learnedCount of $totalCards learned'
        : 'No cards yet';

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshFlashcards,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 140.0,
              floating: false,
              pinned: true,
              backgroundColor: Colors.blue[700],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.blue[900]!,
                        Colors.blue[700]!,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.school,
                          size: 60,
                          color: Colors.white,
                        ),
                        SizedBox(height: 15,),
                        Text(
                          progressText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _flashcards.isEmpty
                      ? 'Pull down to refresh and load new quiz set'
                      : 'Tap a card to see the answer. Swipe left to mark as learned.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _flashcards.isEmpty ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.celebration,
                        size: 80,
                        color: Colors.green[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'All cards learned!',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  : AnimatedList(
                key: _listKey,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                initialItemCount: _flashcards.length,
                itemBuilder: _buildFlashcardItem,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewFlashcard,
        icon: const Icon(Icons.add),
        label: const Text('Add Card'),
        backgroundColor: Colors.white,
      ),
    );
  }
}