import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pace/app/app.dart';
import 'package:pace/app/providers.dart';

void main() {
  testWidgets('starts in Indonesian and shows offline mode without backend', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendReadyProvider.overrideWithValue(false)],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fondasi PACE siap'), findsOneWidget);
    expect(
      find.text('Mode offline: server belum dikonfigurasi'),
      findsOneWidget,
    );
  });
}
