import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application name
      title: 'Stateful Widget',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // A widget that will be started on the application startup
      home: CounterWidget(),
    );
  }
}

class CounterWidget extends StatefulWidget {
  @override
  _CounterWidgetState createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  // Initial counter value
  int _counter = 0;
  bool _isZero = false;
  String _message = "";

  final TextEditingController _controller = TextEditingController(); 
  final List<int> _history = [];


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _decrementCounter() {
    setState(() {
      _counter--;
      checkMaxLimitText();
      if (_counter <= 0) {
        _counter =0;
        toggleZero();
      }
      _history.insert(0, _counter);
    });
  }
  void _decrementFive() {
    setState(() {
      _counter -= 5;
      checkMaxLimitText();
      if (_counter <= 0) {
        _counter =0;
        toggleZero();
      }
      _history.insert(0, _counter);
    });
  }
  void _decrementTen() {
    setState(() {
      _counter -= 10;
      checkMaxLimitText();
      if (_counter <= 0) {
        _counter =0;
        toggleZero();
      }
      _history.insert(0, _counter);
    });
  }

  void _reset() {setState(() {
    _counter=0;
    toggleZero();
    checkMaxLimitText();
    _history.insert(0, _counter);
  });}

  void toggleZero() {
    if (_counter == 0) {
        _isZero = false;
      } else {
        _isZero = true;
      }
  }

  void checkMaxLimitText() {
    setState(() {
      if (_counter == 100) {
        _message = "Maximum limit reached";
      } else {
        _message = "";
      }
    });
  }

  Color _getColor() {
    if (_counter == 0) {
      return Colors.red;
    } else if (0 < _counter && _counter < 70) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  void _undo() {
    setState(() {
        _counter = _history[0];
        _history.removeAt(0);
    });
  }

  void _clearHistory(){setState(()=> _history.clear());}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stateful Widget'),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _message,
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
          Center(
            child: Container(
              color: const Color.fromARGB(255, 194, 198, 202),
              child: Text(
                // Displays the current number
                '$_counter',
                style: TextStyle(
                  fontSize: 50.0,
                  color: _getColor()
                ),
              ),
            ),
          ),
          Slider(
            min: 0,
            max: 100,
            value: _counter.toDouble(),
            onChanged: (double value) {
              setState(() {
                _history.insert(0, _counter);
                _counter = value.toInt();
                checkMaxLimitText();
                toggleZero();
              });
              if (_counter == 100) {
                showDialog(
                  context: context,
                  builder: (context) => const AlertDialog(
                    title: Text("Milestone!!!"),
                    content: Text("Counter has hit 100!!!"),
                  ),
                );
              }
            }
            ,
            activeColor: Colors.blue,
            inactiveColor: Colors.red,
          ),

          // Text field Incrementer
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: 'Custom Increment: Enter number',
              border: OutlineInputBorder(),
            ),
          ),

          // Increment Button
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Increment: '),
              ElevatedButton(
                onPressed: () {
                    int? value = int.tryParse(_controller.text);

                    if (value != null) {
                      setState(() {
                        int check = _counter + value;
                        if (check >=100) {
                          _counter = 100;
                          _history.insert(0, _counter);
                        } else {
                          _history.insert(0, _counter);
                          _counter += value;
                        }
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please enter a valid number."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    //Milestone Alert
                    if (_counter == 100) {
                      showDialog(
                        context: context,
                        builder: (context) => const AlertDialog(
                          title: Text("Milestone!!!"),
                          content: Text("Counter has hit 100!!!"),
                        ),
                      );
                    }
                    checkMaxLimitText();
                    toggleZero();
                  },
                child: const Text('+'),
              ),
            ],
          ),
          
          // Row to add all decrement buttons horizontally
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text('Decrement:  '),
              ElevatedButton(
                onPressed: _isZero ? _decrementCounter : null,
                  child: const Text('-1'),
              ),
              ElevatedButton(
                onPressed: _isZero ? _decrementFive : null,
                child: const Text('-5'),
              ),
              ElevatedButton(
                onPressed: _isZero ? _decrementTen : null,
                child: const Text('-10'),
              ),
            ],
          ),

        //Reset and Undo Button
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: _isZero ? _reset : null, child: const Text('Reset')),
              ElevatedButton(
                onPressed: _history.isNotEmpty ? _undo : null,
                child: const Text('Undo'),
              )
            ],
          ),

          //Clear History Button
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _clearHistory, child: const Text('Clear History')),

          //Count History
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Counter History:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: _history.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text('Previous Value: ${_history[index]}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
