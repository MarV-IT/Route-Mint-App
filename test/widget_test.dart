import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/app/app.dart';

import 'subscription/fakes.dart';

void main() {
  // One frame of a build without store keys. Starting the app with a
  // store is tested in subscription/app_subscription_test.dart, where
  // the store is really asked.
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      RouteMintApp(subscription: subscriptionWithoutStore()),
    );
    expect(find.byType(RouteMintApp), findsOneWidget);
  });
}
