import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:pushupking/game/kitchen_game.dart';

void main() {
  testWidgets('KitchenGame loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(GameWidget(game: KitchenGame()));
    expect(find.byType(GameWidget<KitchenGame>), findsOneWidget);
  });
}
