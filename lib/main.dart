import 'game.dart';
import 'game_config.dart';
import 'package:flutter/material.dart';
import 'definition_feature/definition_builder.dart';


void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Align(
            alignment: Alignment.center,
            child: Text('WordleClone'),
          ),
        ),
        body: Center(
          child: GamePage(), // NEW
        ),
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile(this.letter, this.hitType, {super.key});

  final String letter;
  final HitType hitType;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration : Duration(milliseconds: 500),
      curve : Curves.easeInOut,
      width : tileSize,
      height: tileSize,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade600),
        color : switch (hitType) {
          HitType.hit => Colors.green,
          HitType.partial => Colors.yellow,
          HitType.miss => Colors.grey,
          _ => Colors.white,
        },
      ),
      child: Center(
        child: Text(
          letter.toUpperCase(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      )
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final Game _game = Game();


  void _restartGame() {
    _game.resetGame();
    setState((){});
  }

  Future<void> _showEndGameDialog(bool isWin) async {
  final wordDefinition = DefinitionViewModel();

  return showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(isWin ? 'Congratulations! You won!' : 'Game Over'),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text(isWin ? 'You successfully guessed the word ${_game.hiddenWord.toString().toUpperCase()} in ${_game.numGuesses} guesses!' : 'The word was: ${_game.hiddenWord.toString().toUpperCase()}'),
              Text(""),
              FutureBuilder(
                future: wordDefinition.fetchDefinition(_game.hiddenWord.toString()),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else {
                    final definitionString = wordDefinition.buildDefinitionString();
                    return Text(definitionString.toString());
                  }
                },
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Dismiss'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: const Text('Restart Game'),
            onPressed: () {
              Navigator.of(context).pop();
              _restartGame();
              },
            ),
          ],
        );
      },
    );
  } 
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: gameWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing : tileSpacingColumn,
            children: [
              for (final guess in _game.guesses)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: tileSpacingRow,
                  children: [
                    for (final letter in guess)
                      Tile(letter.char, letter.type),
                  ],
                ),
              GuessInput(
                onSubmitGuess: (String guess) {
                  setState(() {
                    _game.guess(guess);
                    if (_game.didWin){
                      _showEndGameDialog(true);
                    } else if (_game.didLose){
                      _showEndGameDialog(false);
                    }
                  }
                  );
                },
                enabled: !(_game.didWin || _game.didLose),
              ),
              if (_game.didWin || _game.didLose)
                ElevatedButton(
                  onPressed: _restartGame,
                  child: const Text('Restart Game'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


class GuessInput extends StatefulWidget {
  const GuessInput({super.key, required this.onSubmitGuess, required this.enabled});

  final void Function(String) onSubmitGuess;
  final bool enabled;


  @override
  State<GuessInput> createState() => _GuessInputState();

}

class _GuessInputState extends State<GuessInput> {

  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _textEditingController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _textSubmitted() {
  widget.onSubmitGuess(_textEditingController.text);
  _textEditingController.clear();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && widget.enabled) {
      _focusNode.requestFocus();
        }
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              enabled : widget.enabled,
              maxLength: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
              ),
              controller: _textEditingController,
              autofocus: true,
              focusNode: _focusNode,
              onSubmitted: (value) {
                _textSubmitted();
              },
            ),
          ),
        ),
        IconButton(
          padding : EdgeInsets.zero,
          icon : const Icon(Icons.arrow_circle_up),
          onPressed: widget.enabled ? _textSubmitted : null,
        )
      ],
    );
  }
}

