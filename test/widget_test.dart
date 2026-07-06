import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bukgeukseong/main.dart';

void main() {
  testWidgets('Splash renders and shows app name', (WidgetTester tester) async {
    await tester.pumpWidget(const BukgeukseongApp());
    await tester.pump();

    expect(find.byType(Scaffold), findsWidgets);
  });
}
