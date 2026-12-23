import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexivo/app.dart';

void main() {
  testWidgets('Lexivo shows app bar and navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const LexivoApp());
    await tester.pump();
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
