// Smoke test: the app boots to the splash screen without throwing. Replaces the default counter
// app test scaffolded by `flutter create`, which referenced a MyApp/counter UI this app doesn't
// have.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lamaerp_mobile_parent/main.dart';

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: LamaSchoolApp()));
    await tester.pump();

    expect(find.text('Lama School'), findsOneWidget);
  });
}
