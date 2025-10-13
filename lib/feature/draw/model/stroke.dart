import 'package:drawingtodo/feature/draw/model/offset.dart';
import 'package:flutter/widgets.dart';
// import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';

part 'stroke.g.dart';

@HiveType(typeId: 0)
class Stroke extends HiveObject {
  @HiveField(0)
  final List<OffsetCustom> points;

  @HiveField(1)
  final int color;

  @HiveField(2)
  final double brushSize;

  Stroke({required this.points, required this.color, required this.brushSize});

  Color get strokeColor => Color(color);
  List<Offset> get offsetPoints => points.map((e) => e.toOffset()).toList();

  factory Stroke.fromOffsets({
    required List<Offset> points,
    required Color color,
    required double brushSize,
  }) {
    return Stroke(
      points: points.map((e) => OffsetCustom.fromOffset(e)).toList(),
      color: color.value,
      brushSize: brushSize,
    );
  }
}
