import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flame/events.dart';
import 'package:flame/collisions.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';
import 'package:pushupking/game/components/chef.dart';
import 'package:pushupking/game/components/ingredient.dart';
import 'package:pushupking/game/components/station.dart';

class KitchenGame extends FlameGame with HasKeyboardHandlerComponents, HasCollisionDetection {
  late final Chef chef;
  late final JoystickComponent joystick;

  @override
  Future<void> onLoad() async {
    // Create Joystick UI
    final knobPaint = BasicPalette.blue.withAlpha(200).paint();
    final backgroundPaint = BasicPalette.blue.withAlpha(100).paint();
    joystick = JoystickComponent(
      knob: CircleComponent(radius: 20, paint: knobPaint),
      background: CircleComponent(radius: 50, paint: backgroundPaint),
      margin: const EdgeInsets.only(left: 40, bottom: 40),
    );

    // Initialize chef at center, passing joystick for movement logic
    chef = Chef(joystick: joystick)
      ..position = Vector2(0, 0);

    // Add stations to the world
    // Tteok Dispenser
    world.add(Dispenser(IngredientType.tteok)..position = Vector2(-150, -100));

    // Gochujang Dispenser
    world.add(Dispenser(IngredientType.gochujang)..position = Vector2(0, -100));

    // Fishcake Dispenser
    world.add(Dispenser(IngredientType.fishcake)..position = Vector2(150, -100));

    // Chopping Board
    world.add(ChoppingBoard()..position = Vector2(-100, 100));

    // Stove
    world.add(Stove()..position = Vector2(100, 100));

    // Add chef to the game world
    world.add(chef);

    // Add joystick to the HUD (viewport) so it stays fixed on screen
    camera.viewport.add(joystick);

    // Set camera to follow the chef
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(chef);
  }
}
