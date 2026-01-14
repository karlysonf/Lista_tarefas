import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(MaterialApp(home: Home()));
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _toDoController = TextEditingController();

  // Lista simples
  List _toDoList = [];

  // Remover da lista
  Map<String, dynamic>? _lastRemoved;
  int? _lastRemovedPos;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _addToDo() {
    setState(() {
      _toDoList.add({"title": _toDoController.text, "ok": false});
      _toDoController.clear();
    });

    _saveData();
  }

  void _loadData() async {
    String? data = await _readData();

    if (data == null) return;

    var decoded = json.decode(data);

    setState(() {
      if (decoded is List) {
        _toDoList = decoded;
      } else if (decoded is Map) {
        _toDoList = decoded.values.toList();
      } else {
        _toDoList = [];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de Tarefas"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(17, 1, 7, 1),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _toDoController,
                    decoration: const InputDecoration(
                      labelText: "Nova Tarefa",
                      labelStyle: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                  ),
                  onPressed: _addToDo,
                  child: const Text(
                    "ADD",
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 10),
              itemCount: _toDoList is List ? _toDoList.length : 0,
              itemBuilder: itemBuild,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- É o que cria a lista ----------

  Widget itemBuild(BuildContext context, int index) {
    final item = _toDoList[index];

    return Dismissible(
      background: Container(
        color: Colors.red,
        child: Align(
          alignment: Alignment(-0.9, 0.0),
          child: Icon(Icons.delete, color: Colors.white),
        ),
      ),
      direction: DismissDirection.startToEnd,
      key: Key(DateTime.now().microsecondsSinceEpoch.toString()),
      child: CheckboxListTile(
        title: Text(item["title"]),
        value: item["ok"],
        secondary: CircleAvatar(
          child: Icon(item["ok"] ? Icons.check : Icons.error),
        ),
        onChanged: (bool? value) {
          setState(() {
            item["ok"] = value;
          });
          _saveData();
        },
      ),
      onDismissed: (direction) {
        setState(() {
          _lastRemoved = Map.from(_toDoList[index]);
          _lastRemovedPos = index;
          _toDoList.removeAt(index);

          _saveData();

          final snack = SnackBar(
            content: Text("Tarefa \"${_lastRemoved?["title"]}\" removida"),
            action: SnackBarAction(
              label: "Desfazer",
              onPressed: () {
                setState(() {
                  _toDoList.insert(_lastRemovedPos!, _lastRemoved!);
                  _saveData();
                });
              },
            ),
            duration: Duration(seconds: 5),
          );
          ScaffoldMessenger.of(context).showSnackBar(snack);
        });
      },
    );
  }
}

// Arquivo onde salva os dados
Future<File> _getFile() async {
  final directory = await getApplicationCacheDirectory();
  return File("${directory.path}/data.json");
}

// Salvar lista
Future<File> _saveData() async {
  Object? _toDoList;
  String data = json.encode(_toDoList);

  final file = await _getFile();
  return file.writeAsString(data);
}

// Ler lista
Future<String?> _readData() async {
  try {
    final file = await _getFile();
    return file.readAsString();
  } catch (e) {
    return null;
  }
}
