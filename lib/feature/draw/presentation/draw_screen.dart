import 'package:drawingtodo/feature/draw/model/stroke.dart';
import 'package:flutter/material.dart';
// import 'dart:developer';
import 'package:hive_flutter/hive_flutter.dart';

class Drawscreen extends StatefulWidget {
  const Drawscreen({super.key});

  @override
  State<Drawscreen> createState() => _DrawscreenState();
}

class _DrawscreenState extends State<Drawscreen> {
  List<Stroke> _strokes = [];
  final List<Stroke> _redoStrokes = [];
  final List<Offset> _currentStroke = [];
  Color _selectedColor = Colors.black;
  double _brushSize = 4.0;
  late Box<List<Stroke>> _drawingBox;
  String? _drawingName;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeHive();
    });
    super.initState();
  }

  Future<void> _initializeHive() async {
    _drawingBox = Hive.box<List<Stroke>>('drawing');
    final name = ModalRoute.of(context)?.settings.arguments as String?;
    if (name != null) {
      _drawingName = name;
      _strokes = _drawingBox.get(name, defaultValue: <Stroke>[]) ?? [];
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _saveDrawing(String name) async {
    if (!_drawingBox.isOpen) {
      _drawingBox = await Hive.openBox<List<Stroke>>('drawing');
    }

    await _drawingBox.put(name, _strokes);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Drawing "$name" saved successfully!')),
      );
    }
  }

  void _showSaveDialog() {
    final TextEditingController contoller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Save Drawing'),
          content: TextField(
            controller: contoller,
            decoration: const InputDecoration(hintText: ' Drawing Name'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = contoller.text.trim();
                if (name.isNotEmpty) {
                  setState(() {
                    _drawingName = name;
                  });
                  _saveDrawing(name);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_drawingName ?? 'Draw Your Dreams')),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onPanStart: (details) {
                setState(() {
                  _currentStroke.add(details.localPosition);
                  // log(details.localPosition.toString());
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  _currentStroke.add(details.localPosition);
                });
              },
              onPanEnd: (details) {
                setState(() {
                  _strokes.add(
                    Stroke.fromOffsets(
                      points: List.from(_currentStroke),
                      color: _selectedColor,
                      brushSize: _brushSize,
                    ),
                  );
                  _currentStroke.clear();
                  _redoStrokes.clear();
                });
              },
              child: CustomPaint(
                painter: DrawPainter(
                  strokes: _strokes,
                  currentPoints: _currentStroke,
                  currentColor: _selectedColor,
                  currentBrushSize: _brushSize,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          _buildToolBar(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showSaveDialog,
        child: const Icon(Icons.save),
      ),
    );
  }

  Widget _buildToolBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[200],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          //for undo and redo
          IconButton(
            onPressed: _strokes.isNotEmpty
                ? () => {
                    setState(() {
                      _redoStrokes.add(_strokes.removeLast());
                    }),
                  }
                : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            onPressed: _redoStrokes.isNotEmpty
                ? () => {
                    setState(() {
                      _strokes.add(_redoStrokes.removeLast());
                    }),
                  }
                : null,
            icon: const Icon(Icons.redo),
          ),
          //Brush size option
          DropdownButton(
            value: _brushSize,
            items: [
              DropdownMenuItem(value: 2.0, child: const Text('Small')),
              DropdownMenuItem(value: 4.0, child: const Text('medium')),
              DropdownMenuItem(value: 6.0, child: const Text('Large')),
            ],
            onChanged: (value) {
              setState(() {
                _brushSize = value!;
                // log(_brushSize.toString());
              });
            },
          ),
          Row(
            children: [
              _buildColorButton(Colors.black),
              _buildColorButton(Colors.red),
              _buildColorButton(Colors.lightGreenAccent),
              _buildColorButton(Colors.deepPurpleAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorButton(Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedColor = color;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: _selectedColor == color ? Colors.grey : Colors.transparent,
            width: 2,
          ),
        ),
      ),
    );
  }
}

class DrawPainter extends CustomPainter {
  final List<Stroke> strokes;
  final List<Offset> currentPoints;
  final Color currentColor;
  final double currentBrushSize;

  DrawPainter({
    required this.strokes,
    required this.currentPoints,
    required this.currentColor,
    required this.currentBrushSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw completed strokes
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.strokeColor
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke.brushSize;

      final points = stroke.offsetPoints;
      for (int i = 0; i < stroke.points.length - 1; i++) {
        if (points[i] != Offset.zero && points[i + 1] != Offset.zero) {
          canvas.drawLine(points[i], points[i + 1], paint);
        }
      }
    }

    // Draw the current active stroke
    final paint = Paint()
      ..color = currentColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = currentBrushSize;

    for (int i = 0; i < currentPoints.length - 1; i++) {
      if (currentPoints[i] != Offset.zero &&
          currentPoints[i + 1] != Offset.zero) {
        canvas.drawLine(currentPoints[i], currentPoints[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
