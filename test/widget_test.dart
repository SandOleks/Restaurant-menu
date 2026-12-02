
import 'package:flutter_test/flutter_test.dart';
import 'package:first_pr/main.dart';

void main() {
  testWidgets('Restaurant app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const RestaurantApp());

    expect(find.byType(RestaurantApp), findsOneWidget);
  });
}
