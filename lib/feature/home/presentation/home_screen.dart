import 'package:drawingtodo/feature/draw/model/stroke.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Box<List<Stroke>>? _drawingBox;

  @override
  void initState() {
    super.initState();
    _initializeHive();
  }

  Future<void> _initializeHive() async {
    // await Hive.deleteFromDisk();
    _drawingBox = await Hive.openBox<List<Stroke>>('drawing');
    setState(() {}); // refresh UI after box is ready
  }

  @override
  Widget build(BuildContext context) {
    if (_drawingBox == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final drawingNames = _drawingBox!.keys.cast<String>().toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Drawings')),
      body: drawingNames.isEmpty
          ? const Center(child: Text('No drawing found'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: drawingNames.length,
              itemBuilder: (context, index) {
                final name = drawingNames[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/draw', arguments: name);
                  },
                  child: Card(
                    elevation: 4,
                    child: Center(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/draw');
        },
        child: const Icon(Icons.draw),
      ),
    );
  }
}
