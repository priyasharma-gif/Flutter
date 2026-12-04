import 'package:flutter_test/flutter_test.dart';
import 'package:proxy_baseline_app/main.dart';

void main() {
  testWidgets('App renders the two buttons', (tester) async {
    await tester.pumpWidget(const BaselineApp());
    expect(find.text('Proxy Baseline App'), findsOneWidget);
    expect(find.text('Call with Dio'), findsOneWidget);
    expect(find.text('Call with http'), findsOneWidget);
  });
}
