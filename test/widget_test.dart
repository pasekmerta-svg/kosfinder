import 'package:flutter_test/flutter_test.dart';

import 'package:kosfinder/config/app_config.dart';
import 'package:kosfinder/main.dart';

void main() {
  test('AppConfig throws StateError when dart-define values are missing', () {
    expect(AppConfig.supabaseUrl, isEmpty);
    expect(AppConfig.supabaseAnonKey, isEmpty);
    expect(AppConfig.isConfigured, isFalse);
    expect(AppConfig.validate, throwsStateError);
  });

  testWidgets('KosFinderApp renders initial MaterialApp shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp());

    expect(find.text('KosFinder'), findsOneWidget);
  });
}
