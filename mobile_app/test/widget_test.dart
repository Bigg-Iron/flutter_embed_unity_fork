import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:unity_mobile_app/main.dart';

void main() {
  testWidgets('App shell renders with title and info action', (
    WidgetTester tester,
  ) async {
    // The EmbedUnity platform view has no real Unity player to attach to in
    // the widget-test environment, so this only verifies the Flutter shell
    // (app bar, loading overlay, control panel) renders without throwing.
    await tester.pumpWidget(const UnityMobileApp());

    expect(find.text('Unity Mobile'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.text('Starting Unity…'), findsOneWidget);
  });
}
