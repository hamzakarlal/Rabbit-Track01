import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_track/widgets/rabbit_meadow_animation.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('meadow renders with reduced motion $reduced', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: const Scaffold(body: Center(
            child: SizedBox(width: 480, child: RabbitMeadowAnimation()),
          )),
        ),
      ));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(RabbitMeadowAnimation), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
