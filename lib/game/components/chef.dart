import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flame/palette.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/services.dart';
import 'package:pushupking/game/components/ingredient.dart';
import 'package:pushupking/game/components/station.dart';

class Chef extends PositionComponent with HasGameRef, KeyboardHandler, CollisionCallbacks {
  final double speed = 200.0;
  Vector2 velocity = Vector2.zero();
  Ingredient? heldIngredient;
  Station? currentStation;
  final JoystickComponent? joystick;

  Chef({this.joystick}) : super(size: Vector2(50, 50), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    // Visual representation (Blue square)
    add(RectangleComponent(
      size: size,
      paint: BasicPalette.blue.paint(),
    ));
    // Add hitbox for collision with stations
    add(RectangleHitbox());

    debugMode = true; // Visualize hitbox
  }

  @override
  void update(double dt) {
    super.update(dt);

    Vector2 movement = velocity;

    // Joystick overrides keyboard if active
    if (joystick != null && !joystick!.delta.isZero()) {
      movement = joystick!.relativeDelta * speed;
    }

    position.add(movement * dt);

    // Note: heldIngredient position is handled by parent-child relationship
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Station) {
      currentStation = other;
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other == currentStation) {
      currentStation = null;
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    final isUp = keysPressed.contains(LogicalKeyboardKey.arrowUp) || keysPressed.contains(LogicalKeyboardKey.keyW);
    final isDownKey = keysPressed.contains(LogicalKeyboardKey.arrowDown) || keysPressed.contains(LogicalKeyboardKey.keyS);
    final isLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) || keysPressed.contains(LogicalKeyboardKey.keyA);
    final isRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) || keysPressed.contains(LogicalKeyboardKey.keyD);

    velocity.x = 0;
    velocity.y = 0;

    if (isLeft) velocity.x = -speed;
    if (isRight) velocity.x = speed;
    if (isUp) velocity.y = -speed;
    if (isDownKey) velocity.y = speed;

    // Interaction logic (Space)
    if (event is KeyDownEvent && keysPressed.contains(LogicalKeyboardKey.space)) {
      currentStation?.interact(this);
    }

    return true;
  }
}
