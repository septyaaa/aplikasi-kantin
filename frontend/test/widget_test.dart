import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apk_kantin/main.dart';

void main() {
  testWidgets('KantinHomePage renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: KantinHomePage()));
    expect(find.text('Kantin (Pembeli)'), findsOneWidget);
  });
}