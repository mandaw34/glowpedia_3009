import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowpedia_3009/main.dart';

void main() {
  testWidgets('Glowpedia home shows the app title', (tester) async {
    await tester.pumpWidget(const GlowpediaApp());

    expect(find.text('Glowpedia 3009'), findsWidgets);
    expect(find.byType(AppBar), findsOneWidget);
  });
}
