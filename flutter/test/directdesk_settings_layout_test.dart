import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/directdesk_settings_layout.dart';

void main() {
  testWidgets('settings navigation searches and selects existing sections',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var selected = 0;
    Widget fixture() => MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(builder: (context, setState) =>
          DirectDeskSettingsLayout(
            header: DirectDeskSettingsHeader(
              title: 'Settings DirectDesk',
              logo: const Icon(Icons.desktop_windows),
              sections: const [
                DirectDeskSettingsSection('General', Icons.settings,
                    keywords: ['Theme', 'Language']),
                DirectDeskSettingsSection('Security', Icons.security,
                    keywords: ['Password', 'Clipboard']),
                DirectDeskSettingsSection('Network', Icons.link,
                    keywords: ['Relay server']),
              ],
              selectedIndex: selected,
              onSelected: (index) => setState(() => selected = index),
              searchHint: 'Find a section',
              noMatches: 'No matching sections',
              clearLabel: 'Clear',
            ),
            body: DirectDeskSettingsGroups(
              first: [Text('Current section: $selected')],
              second: const [Text('Other options')],
            ),
          ),
        ),
      ),
    );
    await tester.binding.setSurfaceSize(const Size(1240, 720));
    await tester.pumpWidget(fixture());
    expect(find.byKey(const ValueKey('directdesk-settings-two-columns')), findsOneWidget);
    final search = find.byKey(const ValueKey('directdesk-settings-search'));
    await tester.enterText(search, 'password');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('directdesk-settings-tab-0')), findsNothing);
    expect(find.byKey(const ValueKey('directdesk-settings-tab-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('directdesk-settings-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Current section: 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('directdesk-settings-tab-0')), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(520, 460));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('directdesk-settings-two-columns')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.enterText(search, 'not a section');
    await tester.pumpAndSettle();
    expect(find.text('No matching sections'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('directdesk-settings-tab-2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switch does not change a locked option and reports user intent',
      (tester) async {
    bool? requested;
    Widget fixture(bool enabled) => MaterialApp(home: Scaffold(
      body: DirectDeskSettingCard(title: 'Permissions', children: [
        DirectDeskSettingSwitch(label: 'Clipboard', value: false,
          onChanged: enabled ? (v) => requested = v : null),
      ]),
    ));
    await tester.pumpWidget(fixture(false));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(requested, isNull);
    await tester.pumpWidget(fixture(true));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(requested, isTrue);
    expect(tester.takeException(), isNull);
  });
}
