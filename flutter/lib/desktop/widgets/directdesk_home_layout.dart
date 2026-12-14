import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Presentation-only layout; callers retain the original controllers and actions.
class DirectDeskHomeLayout extends StatelessWidget {
  const DirectDeskHomeLayout({
    super.key,
    required this.header,
    this.localAccess,
    required this.remoteAccess,
    required this.notice,
    required this.peers,
    this.status,
  });

  final Widget header;
  final Widget? localAccess;
  final Widget remoteAccess;
  final Widget notice;
  final Widget peers;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF101C28) : const Color(0xFFF5F5F7),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 680;
                final sideBySide = wide && localAccess != null;
                final peerHeight = math.max(
                  200.0,
                  constraints.maxHeight -
                      (localAccess == null || wide ? 335.0 : 555.0),
                );
                return SingleChildScrollView(
                  key: const ValueKey('directdesk-home-scroll'),
                  padding: EdgeInsets.fromLTRB(
                    wide ? 24 : 12, 16, wide ? 24 : 12, 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: 18),
                          if (sideBySide)
                            Row(
                              key: const ValueKey('directdesk-two-columns'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: localAccess!),
                                const SizedBox(width: 14),
                                Expanded(child: remoteAccess),
                              ],
                            )
                          else ...[
                            if (localAccess != null) ...[
                              localAccess!,
                              const SizedBox(height: 12),
                            ],
                            remoteAccess,
                          ],
                          notice,
                          const SizedBox(height: 14),
                          SizedBox(
                            height: peerHeight,
                            child: DirectDeskPanel(
                              padding: const EdgeInsets.all(12),
                              child: peers,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (status != null) ...[
            const Divider(height: 1),
            status!,
          ],
        ],
      ),
    );
  }
}

/// One quiet surface: flat fill, thin border, no gradient or shadow.
class DirectDeskPanel extends StatelessWidget {
  const DirectDeskPanel({
    super.key,
    required this.child,
    this.minHeight = 0,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? const Color(0xFF344454) : const Color(0xFFE2E2E7),
        ),
      ),
      child: Material(
        color: dark ? const Color(0xFF1B2B3B) : Colors.white,
        borderRadius: BorderRadius.circular(13),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
