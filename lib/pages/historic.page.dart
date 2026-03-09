import 'package:flutter/material.dart';

class HistoricPage extends StatefulWidget {
  final List<String> history;
  final VoidCallback? onClear;

  const HistoricPage({Key? key, this.history = const [], this.onClear}) : super(key: key);

  @override
  State<HistoricPage> createState() => _HistoricPageState();
}

class _HistoricPageState extends State<HistoricPage> {
  late List<String> _history;

  @override
  void initState() {
    super.initState();
    _history = List<String>.from(widget.history);
  }

  void clearHistory() {
    if (widget.onClear != null) widget.onClear!();
    setState(() {
      _history.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: clearHistory,
          ),
        ],
      ),
      body: _history.isEmpty
          ? const Center(
              child: Text('Nenhuma operação registrada'),
            )
          : ListView.builder(
              itemCount: _history.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_history[index]),
                  leading: Text('${index + 1}'),
                );
              },
            ),
    );
  }
}