import 'dart:async';
import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:torch_controller/torch_controller.dart';

void main() {
  TorchController().initialize();
  runApp(const MorseTranslator());
}

class MorseTranslator extends StatelessWidget {
  const MorseTranslator({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final Map<String, String> morseCodeMap = {
    // Letters
    'A': '.-',
    'B': '-...',
    'C': '-.-.',
    'D': '-..',
    'E': '.',
    'F': '..-.',
    'G': '--.',
    'H': '....',
    'I': '..',
    'J': '.---',
    'K': '-.-',
    'L': '.-..',
    'M': '--',
    'N': '-.',
    'O': '---',
    'P': '.--.',
    'Q': '--.-',
    'R': '.-.',
    'S': '...',
    'T': '-',
    'U': '..-',
    'V': '...-',
    'W': '.--',
    'X': '-..-',
    'Y': '-.--',
    'Z': '--..',

    // Digits
    '0': '-----',
    '1': '.----',
    '2': '..---',
    '3': '...--',
    '4': '....-',
    '5': '.....',
    '6': '-....',
    '7': '--...',
    '8': '---..',
    '9': '----.',

    // Punctuation
    '.': '.-.-.-',
    ',': '--..--',
    '?': '..--..',
    '\'': '.----.',
    '!': '-.-.--',
    '/': '-..-.',
    '(': '-.--.',
    ')': '-.--.-',
    '&': '.-...',
    ':': '---...',
    ';': '-.-.-.',
    '=': '-...-',
    '+': '.-.-.',
    '-': '-....-',
    '_': '..--.-',
    '"': '.-..-.',
    '\$': '...-..-',
    '@': '.--.-.',

    // Space (commonly represented as a separator)
    // ' ': '/',
  };

  bool _flashing = false;
  final textController = TextEditingController();
  final torchController = TorchController();

  // Main flashing timer
  Timer? _timer;
  final _timeUnitMS = 500;

  String textToMorse(String text) {
    return text.split(' ').map((word) {
      return word
          .split('')
          .map((c) => morseCodeMap[c.toUpperCase()] ?? '')
          .where((c) => c != '')
          .join(' ');
    }).join('/');
  }

  Future<void> turnLightOn() async {
    bool active = await torchController.isTorchActive ?? false;
    if (!active) {
      await torchController.toggle();
    }
  }

  Future<void> turnLightOff() async {
    bool active = await torchController.isTorchActive ?? false;
    if (active) {
      await torchController.toggle();
    }
  }

  Future<void> _flashMorse(String morse) async {
    // for each dot, dash, or space, set torch to correct state
    // and wait correct amount of time
    final _dashTime = _timeUnitMS * 3;
    final _dotTime = _timeUnitMS;
    final _betweenBeepsTime = _timeUnitMS;
    final _betweenLetterTime = _timeUnitMS * 3;
    final _betweenWordsTime = _timeUnitMS * 7;
    bool torchOn = false;
    for (int i = 0; i < morse.length; i++) {
      String ch = morse[i];
      if (ch == '.' || ch == '-') {
        Duration duration =
            Duration(milliseconds: ch == '.' ? _dotTime : _dashTime);
        await turnLightOn();
        await Future.delayed(duration).then((d) => turnLightOff());
      } else {
        Duration duration = Duration(
            milliseconds: ch == '/' ? _betweenWordsTime : _betweenLetterTime);
        await turnLightOff();
        await Future.delayed(duration);
      }
    }
  }

  void _toggleFlashing() {
    if (_flashing == true) {
      _timer?.cancel();
      torchController.isTorchActive.then((active) async {
        if (active ?? false) await torchController.toggle();
        setState(() {
          _flashing == false;
        });
      });
      return;
    }

    String text = textController.value.text;
    String morseCode = textToMorse(text);
    final betweenLoopsTime = _timeUnitMS * 10;
    setState((){
      _flashing = true;
    });
    _flashMorse(morseCode).then((d)async{
      await turnLightOff();
      setState((){_flashing=false;});
    });
    // _timer =
    //     Timer.periodic(Duration(milliseconds: betweenLoopsTime), (timer) async {
    //   await _flashMorse(morseCode);
    // });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextFormField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your text...',
                ),
                readOnly: _flashing,
                controller: textController
                // Row(mainAxisAlignment: MainAxisAlignment.start,children: <Widget>[Button])
                ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleFlashing,
        tooltip: !_flashing ? 'Play Flashing' : 'Stop Flashing',
        child:
            !_flashing ? const Icon(Icons.play_arrow) : const Icon(Icons.stop),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    textController.dispose();
    super.dispose();
  }
}
