import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stateful Widget',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CounterWidget(),
    );
  }
}

class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  static const int _maxCounter = 100;
  static const int _greenThreshold = 50;
  static const List<int> _targetValues = [50, 100];

  int _counter = 0;
  final List<int> _history = [0];
  final TextEditingController _incrementController = TextEditingController(text: '1');
  final Set<int> _targetsReached = {};

  @override
  void initState() {
    super.initState();
    _incrementController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _incrementController.dispose();
    super.dispose();
  }

  int _getCustomIncrement() {
    final value = int.tryParse(_incrementController.text.trim());
    return (value != null && value > 0) ? value : 1;
  }

  void _addToHistory(int value) {
    setState(() {
      _counter = value.clamp(0, _maxCounter);
      _history.add(_counter);
      _checkAndShowTargetDialog();
    });
  }

  void _incrementCounter() {
    final step = _getCustomIncrement();
    final newValue = (_counter + step).clamp(0, _maxCounter);
    _addToHistory(newValue);
  }

  void _decrementCounter() {
    final step = _getCustomIncrement();
    final newValue = (_counter - step).clamp(0, _maxCounter);
    _addToHistory(newValue);
  }

  void _resetCounter() {
    _addToHistory(0);
  }

  void _undo() {
    if (_history.length > 1) {
      setState(() {
        _history.removeLast();
        _counter = _history.last;
      });
    }
  }

  void _onSliderChanged(double value) {
    final int newValue = value.round().clamp(0, _maxCounter);
    _addToHistory(newValue);
  }

  void _checkAndShowTargetDialog() {
    for (final target in _targetValues) {
      if (_counter == target && !_targetsReached.contains(target)) {
        _targetsReached.add(target);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _showSuccessDialog(target);
        });
        break;
      }
    }
  }

  void _showSuccessDialog(int target) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Congratulations!'),
        content: Text(
          'You reached the target value of $target!',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Color _getCounterColor() {
    if (_counter == 0) return Colors.red;
    if (_counter > _greenThreshold) return Colors.green;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    final isValidIncrement = int.tryParse(_incrementController.text.trim()) != null &&
        int.tryParse(_incrementController.text.trim())! > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stateful Widget'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                decoration: BoxDecoration(
                  color: _getCounterColor(),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _getCounterColor().withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  '$_counter',
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (_counter >= _maxCounter) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange.shade800),
                    const SizedBox(width: 8),
                    Text(
                      'Maximum limit reached!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Increment by:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _incrementController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: '1',
                      errorText: isValidIncrement ? null : 'Enter a positive number',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: _counter >= _maxCounter
                      ? null
                      : _incrementCounter,
                  icon: const Icon(Icons.add),
                  label: const Text('Increment'),
                ),
                FilledButton.tonalIcon(
                  onPressed: _counter <= 0 ? null : _decrementCounter,
                  icon: const Icon(Icons.remove),
                  label: const Text('Decrement'),
                ),
                OutlinedButton.icon(
                  onPressed: _resetCounter,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
                OutlinedButton.icon(
                  onPressed: _history.length > 1 ? _undo : null,
                  icon: const Icon(Icons.undo),
                  label: const Text('Undo'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Slider (0–100):', style: TextStyle(fontSize: 16)),
            Slider(
              min: 0,
              max: _maxCounter.toDouble(),
              value: _counter.toDouble().clamp(0.0, _maxCounter.toDouble()),
              onChanged: (double value) => _onSliderChanged(value),
              activeColor: Colors.blue,
              inactiveColor: Colors.red.shade200,
            ),
            const SizedBox(height: 24),
            const Text('Counter history', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _history.length,
                reverse: true,
                itemBuilder: (context, index) {
                  final i = _history.length - 1 - index;
                  final value = _history[i];
                  final isLatest = i == _history.length - 1;
                  return ListTile(
                    dense: true,
                    leading: Text(
                      '#${i + 1}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    title: Text(
                      '$value',
                      style: TextStyle(
                        fontWeight: isLatest ? FontWeight.bold : FontWeight.normal,
                        color: isLatest ? Theme.of(context).colorScheme.primary : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
