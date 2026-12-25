import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/router/nav_sections.dart';
import '../core/theme/app_tokens.dart';

/// The segmented strip that moves between a section's sibling screens.
///
/// This is what replaced the "More" list. Budget is not somewhere else in the
/// app; it is one tap sideways from Activity, under Money, where it belongs.
/// Siblings sit next to each other because that is how people think about
/// them — not because a menu happened to list them adjacently.
///
/// Equal segments in one row, never a sideways scroll: testers did not find the
/// fifth tab ("Accounts") when it sat half off the edge of a scrolling strip.
/// A label that does not fit its fifth of the width (a long word at a large
/// text size) shrinks to fit rather than being cut off.
class SectionTabs extends StatelessWidget {
  const SectionTabs({required this.section, super.key});

  final NavSection section;

  @override
  Widget build(BuildContext context) {
    if (section.children.isEmpty) return const SizedBox.shrink();

    final here = GoRouterState.of(context).matchedLocation;
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 38,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        // On a tablet, five segments stretched across the whole width read as
        // a toolbar; capped, they stay a phone-sized strip on the left.
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Row(
              children: [
                for (var i = 0; i < section.children.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _Segment(
                      label: section.children[i].label,
                      // Longest match, so `/app/investments/breakdown` selects
                      // Holdings rather than Portfolio, whose route is a prefix.
                      selected: _isSelected(
                        here,
                        section.children[i].route,
                        section,
                      ),
                      onTap: () => context.go(section.children[i].route),
                      scheme: scheme,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static bool _isSelected(String here, String route, NavSection section) {
    // Exact wins outright.
    if (here == route) return true;
    // A sibling that matches exactly owns the location outright.
    if (section.children.any((c) => c.route == here)) return false;
    // Otherwise the longest sibling that prefixes the location owns it, so a
    // sub-page keeps its parent segment lit.
    final owner = section.children
        .map((c) => c.route)
        .where((r) => here.startsWith('$r/'))
        .fold<String?>(
          null,
          (best, r) => best == null || r.length > best.length ? r : best,
        );
    return owner == route;
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.scheme,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? scheme.primary
          : (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF222226)
                : Colors.white),
      elevation: 0,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.1,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
