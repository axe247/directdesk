import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/directdesk_home_layout.dart';

void main() {
  testWidgets('DirectDesk home is responsive and keeps controls reachable',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Widget fixture() => const MaterialApp(
      home: Scaffold(
        body: DirectDeskHomeLayout(
          header: Text('DirectDesk'),
          localAccess: DirectDeskPanel(minHeight: 208, child: Text('Local ID')),
          remoteAccess: DirectDeskPanel(minHeight: 208, child: Text('Connect')),
          notice: Text('Install notice'),
          peers: Center(child: Text('Recent devices')),
          status: Text('Ready'),
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(900, 650));
    await tester.pumpWidget(fixture());
    expect(find.byKey(const ValueKey('directdesk-two-columns')), findsOneWidget);
    expect(tester.getTopLeft(find.text('Local ID')).dy,
           tester.getTopLeft(find.text('Connect')).dy);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(const Size(460, 420));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('directdesk-two-columns')), findsNothing);
    expect(tester.getTopLeft(find.text('Local ID')).dy,
           lessThan(tester.getTopLeft(find.text('Connect')).dy));
    await tester.scrollUntilVisible(find.text('Recent devices'), 120,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('directdesk-home-scroll')),
          matching: find.byType(Scrollable),
        ));
    expect(find.text('Ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
