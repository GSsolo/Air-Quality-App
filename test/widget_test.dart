
import 'package:flutter_test/flutter_test.dart';
import 'package:air_quality_app/main.dart';

void main() {
  testWidgets('Home screen displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Air Quality'), findsOneWidget);
    expect(find.text('Breathe better,'), findsOneWidget);
    expect(find.text('live healthier.'), findsOneWidget);
    expect(find.text('Air Quality Overview'), findsOneWidget);
    expect(find.text('Pollutant Details'), findsOneWidget);
  });
}
