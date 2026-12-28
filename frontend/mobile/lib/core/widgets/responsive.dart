import 'package:flutter/material.dart';

const double maxTextScale = 1.3;

// the phone every screen was tuned on
const double _designWidth = 448;
const double _designHeight = 998;

double fitHeight(BuildContext context, double value, {double min = 0}) {
  final ratio = MediaQuery.sizeOf(context).height / _designHeight;
  return value * ratio.clamp(min, 1.0);
}

double fitWidth(BuildContext context, double value, {double min = 0}) {
  final ratio = MediaQuery.sizeOf(context).width / _designWidth;
  return value * ratio.clamp(min, 1.0);
}

class ShrinkToFit extends StatelessWidget {
  const ShrinkToFit({
    super.key,
    this.alignment = Alignment.centerLeft,
    required this.child,
  });

  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child);
  }
}

class FillScroll extends StatelessWidget {
  const FillScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          // lets spacers inside the column keep working while it scrolls
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}

class NavBarSpace extends StatelessWidget {
  const NavBarSpace({super.key, this.gap = 0});

  final double gap;

  @override
  Widget build(BuildContext context) {
    // with extendBody the scaffold reports the bar height as bottom padding
    return SizedBox(height: MediaQuery.paddingOf(context).bottom + gap);
  }
}

class BleedRight extends StatelessWidget {
  const BleedRight({super.key, required this.margin, required this.builder});

  final double margin;
  final Widget Function(BuildContext context, double innerFraction) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final inner = constraints.maxWidth;
        final outer = inner + margin;
        return OverflowBox(
          minWidth: outer,
          maxWidth: outer,
          alignment: Alignment.centerLeft,
          child: builder(context, inner / outer),
        );
      },
    );
  }
}

class BleedSides extends StatelessWidget {
  const BleedSides({super.key, required this.margin, required this.child});

  final double margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final outer = constraints.maxWidth + margin * 2;
        return OverflowBox(minWidth: outer, maxWidth: outer, child: child);
      },
    );
  }
}
