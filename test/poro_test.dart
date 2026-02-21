import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushupking/poro/data/quiz_data.dart'; // Make sure the package name is correct based on pubspec.yaml
import 'package:pushupking/poro/models/quiz_model.dart';
import 'package:pushupking/poro/screens/welcome_screen.dart';

void main() {
  group('Poro Library Logic Tests', () {
    test('getRecommendation returns a valid champion', () {
      // Create a dummy list of answers favoring Top/Garen
      final answers = [
        Answer(text: 'Solo', scores: {'Top': 5, 'Melee': 5, 'Tank': 5}),
      ];
      final champion = getRecommendation(answers);
      expect(champion.role, contains('Top'));
      // Since Garen is the first/default or strong match for Top/Melee/Tank
      expect(champion.name, contains('Garen'));
    });

    test('getRecommendation returns Support for support answers', () {
      final answers = [
        Answer(text: 'Support', scores: {'Support': 10, 'Team': 5}),
      ];
      final champion = getRecommendation(answers);
      expect(champion.role, contains('Support'));
    });
  });

  testWidgets('WelcomeScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    expect(find.text('포로의 서재'), findsOneWidget);
    expect(find.text('시작하기'), findsOneWidget);
  });

  testWidgets('Clicking Start navigates to SurveyScreen', (WidgetTester tester) async {
     await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

     await tester.tap(find.text('시작하기'));
     await tester.pumpAndSettle(); // Wait for navigation

     // SurveyScreen should be visible (title contains '질문 1 /')
     expect(find.textContaining('질문 1 /'), findsOneWidget);
  });
}
