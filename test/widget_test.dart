import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:event_app/features/auth/presentation/auth_screen.dart';

void main() {
  testWidgets('auth screen renders planora login actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Planora AI'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
    expect(find.text('User login'), findsOneWidget);
    expect(find.text('Organizer'), findsOneWidget);
  });
}
