import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'directdesk_home_layout.dart';

/// UI-only components. The caller owns the real option values, authorization
/// gates and persistence. Search navigates to existing sections, not new options.
class DirectDeskSettingsSection {
  const DirectDeskSettingsSection(this.label, this.icon,
      {this.keywords = const []});

  final String label;
  final IconData icon;
  final List<String> keywords;

  bool matches(String query) {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
    final text = [label, ...keywords].join(' ').toLowerCase();
    return words.every(text.contains);
  }
}

class DirectDeskSettingsLayout extends StatelessWidget {
  const DirectDeskSettingsLayout({
    super.key,
    required this.header,
    required this.body,
  });

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF101C28) : const Color(0xFFF5F5F7),
      child: Theme(
        data: theme.copyWith(
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: theme.colorScheme.onSurface,
              side: BorderSide(color: dark
                  ? const Color(0xFF344454) : const Color(0xFFD8DCE3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            filled: true,
            fillColor: dark ? const Color(0xFF142333) : const Color(0xFFF5F5F7),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: dark
                  ? const Color(0xFF344454) : const Color(0xFFD8DCE3)),
            ),
          ),
        ),
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: header,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                // Older, complex option editors need a minimum canvas.
                // Keep them reachable at small window sizes rather than clipping.
                final width = math.min(1200.0, math.max(580.0, constraints.maxWidth));
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: math.max(width, constraints.maxWidth),
                    height: constraints.maxHeight,
                    child: Center(
                      child: SizedBox(
                        width: width,
                        height: constraints.maxHeight,
                        child: body,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class DirectDeskSettingsHeader extends StatefulWidget {
  const DirectDeskSettingsHeader({
    super.key,
    required this.title,
    required this.logo,
    required this.sections,
    required this.selectedIndex,
    required this.onSelected,
    required this.searchHint,
    required this.noMatches,
    required this.clearLabel,
  });

  final String title;
  final Widget logo;
  final List<DirectDeskSettingsSection> sections;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String searchHint;
  final String noMatches;
  final String clearLabel;

  @override
  State<DirectDeskSettingsHeader> createState() => _DirectDeskSettingsHeaderState();
}

class _DirectDeskSettingsHeaderState extends State<DirectDeskSettingsHeader> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<int> get _matches => [
    for (var i = 0; i < widget.sections.length; i++)
      if (widget.sections[i].matches(_query.text)) i,
  ];

  void _select(int index) {
    _query.clear();
    FocusScope.of(context).unfocus();
    setState(() {});
    widget.onSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    final matches = _matches;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final title = Row(
              children: [
                widget.logo,
                const SizedBox(width: 8),
                Expanded(child: Text(widget.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 20, fontWeight: FontWeight.w600))),
              ],
            );
            final search = TextField(
              key: const ValueKey('directdesk-settings-search'),
              controller: _query,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_matches.isNotEmpty) _select(_matches.first);
              },
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Icons.search, size: 18),
                suffixIcon: _query.text.isEmpty ? null : IconButton(
                  tooltip: widget.clearLabel,
                  icon: const Icon(Icons.close, size: 17),
                  onPressed: () {
                    _query.clear();
                    setState(() {});
                  },
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            );
            if (constraints.maxWidth >= 620) {
              return Row(children: [
                Expanded(child: title),
                const SizedBox(width: 16),
                SizedBox(width: 260, child: search),
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [title, const SizedBox(height: 8), search]);
          }),
          const SizedBox(height: 12),
          Material(
            color: dark ? const Color(0xFF1B2B3B) : const Color(0xFFECEEF2),
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: matches.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(widget.noMatches,
                          style: theme.textTheme.bodySmall),
                    )
                  : Wrap(
                      spacing: 4, runSpacing: 4,
                      children: matches.map((index) {
                        final section = widget.sections[index];
                        final selected = widget.selectedIndex == index;
                        return Semantics(
                          selected: selected,
                          button: true,
                          child: Material(
                            color: selected
                                ? accent.withOpacity(dark ? .20 : .11)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              key: ValueKey('directdesk-settings-tab-$index'),
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _select(index),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 9),
                                child: Row(mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(section.icon, size: 17,
                                        color: selected ? accent : theme.colorScheme.onSurface.withOpacity(.72)),
                                    const SizedBox(width: 6),
                                    Text(section.label, style: TextStyle(
                                      fontSize: 13,
                                      color: selected ? accent : theme.colorScheme.onSurface,
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                    )),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keep each logical group together. Two columns only when existing editors
/// have ample room; otherwise all groups are shown in their original order.
class DirectDeskSettingsGroups extends StatelessWidget {
  const DirectDeskSettingsGroups({super.key, required this.first, required this.second});
  final List<Widget> first;
  final List<Widget> second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 1120) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [...first, ...second],
        );
      }
      return Row(
        key: const ValueKey('directdesk-settings-two-columns'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: first)),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: second)),
        ],
      );
    });
  }
}

class DirectDeskSettingCard extends StatelessWidget {
  const DirectDeskSettingCard({
    super.key,
    required this.title,
    required this.children,
    this.titleActions = const [],
  });
  final String title;
  final List<Widget> children;
  final List<Widget> titleActions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: DirectDeskPanel(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(child: Text(title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 17, fontWeight: FontWeight.w600))),
              ...titleActions,
            ]),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            ...children.map((child) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2), child: child)),
          ],
        ),
      ),
    );
  }
}

/// A real value and callback come from the original settings controller.
/// Disabled/fixed/locked options pass a null callback.
class DirectDeskSettingSwitch extends StatelessWidget {
  const DirectDeskSettingSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.leading,
    this.trailing,
  });
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            Expanded(child: Text(label, style: TextStyle(
              fontSize: 14,
              color: onChanged == null ? theme.disabledColor : theme.colorScheme.onSurface,
            ))),
            if (trailing != null) ...[const SizedBox(width: 5), trailing!],
            const SizedBox(width: 6),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF2563EB),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}
