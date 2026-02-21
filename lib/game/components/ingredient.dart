import 'package:flame/components.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart'; // Explicit import for TextPaint
import 'package:flutter/material.dart';

enum IngredientType {
  tteok,
  gochujang,
  fishcake,
  tteokbokki, // Cooked dish
}

enum IngredientState {
  raw,
  chopped,
  cooked,
}

class Ingredient extends PositionComponent with HasGameRef {
  final IngredientType type;
  IngredientState state = IngredientState.raw;

  Ingredient({required this.type}) : super(size: Vector2(30, 30), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Basic visualization: Colored square
    add(RectangleComponent(
      size: size,
      paint: _getPaint(),
    ));

    // Add text label for clarity
    add(TextComponent(
      text: type.name.substring(0, 3).toUpperCase(), // Short name
      textRenderer: TextPaint(style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
      anchor: Anchor.center,
      position: size / 2,
    ));
  }

  Paint _getPaint() {
    switch (type) {
      case IngredientType.tteok: return BasicPalette.white.paint();
      case IngredientType.gochujang: return BasicPalette.red.paint();
      case IngredientType.fishcake: return BasicPalette.yellow.paint();
      case IngredientType.tteokbokki: return BasicPalette.orange.paint();
    }
  }
}
