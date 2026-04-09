import 'package:flutter_test/flutter_test.dart';
import 'package:ar_flutter_plugin_2_example/main.dart';

void main() {
  testWidgets('launcher renders example titles', (WidgetTester tester) async {
    await tester.pumpWidget(const ExampleRunnerApp());

    expect(find.text('AR Flutter Examples'), findsOneWidget);
    expect(find.text('Debug Options'), findsOneWidget);
    expect(find.text('Objects on Planes'), findsOneWidget);
    expect(find.text('Object Gestures'), findsOneWidget);
    expect(find.text('Object Controls'), findsOneWidget);
    expect(find.text('Transform Controls'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Screenshot'), 200);
    expect(find.text('Screenshot'), findsOneWidget);
  });
}
