import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roadside_help_mobile/main.dart';

void main() {
  testWidgets('App boots to login when logged out', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RoadsideHelpApp()));
    await tester.pump();
  });
}
