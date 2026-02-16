import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CounterImageToggleApp());
}

class CounterImageToggleApp extends StatelessWidget {
  const CounterImageToggleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CW1 Counter & Toggle',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  int _counter = 0;
  int _step = 1;       // current step size
  int? _goal; 
  bool _isDark = false;
  bool _isFirstImage = true;

  late final AnimationController _controller;
  late final Animation<double> _fade;

  _loadState() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    _counter = prefs.getInt('counter') ?? 0;
    _isFirstImage = prefs.getBool('isFirstImage') ?? true;
  });
}

_saveState() async {
  final prefs = await SharedPreferences.getInstance();
  prefs.setInt('counter', _counter);
  prefs.setBool('isFirstImage', _isFirstImage);
}

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _loadState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _increment() {
    setState(() => _counter += _step);
    _saveState();
    _checkGoal();
  }

  void _checkGoal() {
  if (_goal != null && _counter >= _goal!) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Goal Reached!'),
        content: Text('You hit your target of $_goal!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Nice!'),
          ),
        ],
      ),
    );
  }
}

void _setGoal() {
  final tc = TextEditingController(text: _goal?.toString() ?? '');
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Set Goal'),
      content: TextField(
        controller: tc,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(hintText: 'Enter target number'),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() => _goal = null);
            Navigator.pop(context);
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () {
            setState(() => _goal = int.tryParse(tc.text));
            Navigator.pop(context);
          },
          child: const Text('Set'),
        ),
      ],
    ),
  );
}

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
  }

  void _toggleImage() {
    if (_isFirstImage) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() => _isFirstImage = !_isFirstImage);
    _saveState();
  }

  Future<void> _showResetDialog() async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // User must tap a button
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Confirm Reset'),
        content: const Text('Are you sure you want to clear all data?'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Reset'),
            onPressed: () {
              _resetApp(); //reset function
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}

Future<void> _resetApp() async {
  setState(() {
    _counter = 0;
    _isFirstImage = true;
  });
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('CW1 Counter & Toggle'),
          actions: [
            IconButton(
              onPressed: _setGoal,
              icon: const Icon(Icons.flag),
              tooltip: 'Set Goal',
            ),
            IconButton(
              onPressed: _toggleTheme,
              icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode),
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Counter: $_counter',
                 style: Theme.of(context).textTheme.headlineMedium,
              ),
                const SizedBox(height: 8),

              // When this is clicked the user can select the step size for incrementing the counter
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                const Text('Step: '),
                for (final s in [1, 5, 10])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                    label: Text('+$s'),
                      selected: _step == s,
                      onSelected: (_) => setState(() => _step = s),
                      ),
                    ),
                  ],
              ),
              const SizedBox(height: 12),
              // Increment button
              ElevatedButton(
                onPressed: _increment,
                child: Text('+$_step'),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 24), 
              // Image toggle with fade animation from sun to moon             
              AnimatedCrossFade(
                firstChild: Image.asset(
                  'assets/sun.png',
                    width: 180,
                    height: 180,
                  fit: BoxFit.cover,
                ),
                secondChild: Image.asset(
                  'assets/moon.png',
                    width: 180,
                    height: 180,
                  fit: BoxFit.cover,
                ),
                crossFadeState: _isFirstImage
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
                duration: const Duration(milliseconds: 500),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _toggleImage,
                child: const Text('Toggle Image'),
              ),
              // Goal meter for the counter with progress bar and celebration message when goal is reached
              if (_goal != null) ...[
              Text('Goal: $_counter / $_goal'),
              const SizedBox(height: 4),
              SizedBox(
               width: 250,
               child: LinearProgressIndicator(
                  value: (_counter / _goal!).clamp(0.0, 1.0),
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade300,
                  color: (_counter >= _goal!) ? Colors.green : Colors.blue,
                ),
              ),
              if (_counter >= _goal!)
              const Text(' Goal reached!',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ],
              const SizedBox(height: 12),
              // Reset button with confirmation dialog (Graduate Task)
              ElevatedButton(
                onPressed: _showResetDialog,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Reset', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}