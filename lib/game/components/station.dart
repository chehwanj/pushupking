import 'package:flame/components.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'package:pushupking/game/components/chef.dart';
import 'package:pushupking/game/components/ingredient.dart';

abstract class Station extends PositionComponent {
  Station() : super(size: Vector2(60, 60), anchor: Anchor.center);

  void interact(Chef chef);
}

class Dispenser extends Station {
  final IngredientType type;
  Dispenser(this.type);

  @override
  Future<void> onLoad() async {
    add(RectangleComponent(
      size: size,
      paint: BasicPalette.gray.paint(),
    ));
    add(TextComponent(
      text: "GET\n${type.name.toUpperCase()}",
      textRenderer: TextPaint(style: const TextStyle(color: Colors.white, fontSize: 10)),
      anchor: Anchor.center,
      position: size / 2,
    ));
    add(RectangleHitbox());
  }

  @override
  void interact(Chef chef) {
    if (chef.heldIngredient == null) {
      final ingredient = Ingredient(type: type);
      chef.heldIngredient = ingredient;
      chef.add(ingredient);
      ingredient.position = Vector2(0, -30);
    }
  }
}

class ChoppingBoard extends Station {
  Ingredient? currentIngredient;

  @override
  Future<void> onLoad() async {
    add(RectangleComponent(
      size: size,
      paint: BasicPalette.brown.paint(),
    ));
    add(TextComponent(
      text: "CHOP",
      textRenderer: TextPaint(style: const TextStyle(color: Colors.white, fontSize: 10)),
      anchor: Anchor.center,
      position: size / 2,
    ));
    add(RectangleHitbox());
  }

  @override
  void interact(Chef chef) {
    if (chef.heldIngredient != null && currentIngredient == null) {
      // Place item
      currentIngredient = chef.heldIngredient;
      chef.heldIngredient = null;
      chef.remove(currentIngredient!);
      add(currentIngredient!);
      currentIngredient!.position = size / 2;
    } else if (chef.heldIngredient == null && currentIngredient != null) {
      // Pick up item
      chef.heldIngredient = currentIngredient;
      currentIngredient = null;
      remove(chef.heldIngredient!);
      chef.add(chef.heldIngredient!);
      chef.heldIngredient!.position = Vector2(0, -30);
    }
  }
}

class Stove extends Station {
  List<Ingredient> ingredients = [];
  double cookingTimer = 0.0;
  bool isCooking = false;
  late TextComponent statusText;

  @override
  Future<void> onLoad() async {
    add(RectangleComponent(
      size: size,
      paint: BasicPalette.darkRed.paint(),
    ));
    statusText = TextComponent(
      text: "COOK",
      textRenderer: TextPaint(style: const TextStyle(color: Colors.white, fontSize: 10)),
      anchor: Anchor.center,
      position: size / 2,
    );
    add(statusText);
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isCooking) {
      cookingTimer += dt;
      statusText.text = "COOKING\n${(5.0 - cookingTimer).toStringAsFixed(1)}";

      if (cookingTimer > 5.0) {
        finishCooking();
      }
    } else {
      if (ingredients.isNotEmpty && ingredients.first.type == IngredientType.tteokbokki) {
         statusText.text = "READY!";
      } else {
         statusText.text = "STOVE\n(${ingredients.length})";
      }
    }
  }

  void finishCooking() {
    isCooking = false;
    cookingTimer = 0;

    // Remove raw ingredients
    for (final i in ingredients) {
      remove(i);
    }
    ingredients.clear();

    // Add cooked dish
    final dish = Ingredient(type: IngredientType.tteokbokki);
    dish.state = IngredientState.cooked;
    add(dish);
    ingredients.add(dish);
    dish.position = size / 2;
  }

  @override
  void interact(Chef chef) {
     if (isCooking) return; // Can't interact while cooking

     if (chef.heldIngredient != null) {
       // Add to pot
       ingredients.add(chef.heldIngredient!);
       chef.remove(chef.heldIngredient!);
       add(chef.heldIngredient!);
       chef.heldIngredient!.position = size / 2 + Vector2((ingredients.length * 10).toDouble() - 20, 0);
       chef.heldIngredient = null;

       checkRecipe();
     } else if (ingredients.isNotEmpty && chef.heldIngredient == null) {
       // Pick up logic
       // Only allow pick up if cooked dish OR if we want to retrieve raw ingredients (simplified: LIFO)
       final item = ingredients.removeLast();
       chef.heldIngredient = item;
       remove(item);
       chef.add(item);
       chef.heldIngredient!.position = Vector2(0, -30);

       // If we picked up a raw ingredient, stop cooking check (though technically we check on add)
       // If cooking was in progress, we can't interact, so this is fine.
     }
  }

  void checkRecipe() {
    bool hasTteok = ingredients.any((i) => i.type == IngredientType.tteok);
    bool hasGochujang = ingredients.any((i) => i.type == IngredientType.gochujang);

    if (hasTteok && hasGochujang) {
      isCooking = true;
    }
  }
}
