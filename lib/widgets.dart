import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'i18n.dart';
import 'theme.dart';

// ----------------------------------------------------------- motion helpers

/// Fades and lifts its child in once, after a short stagger.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final double dy;
  const Reveal({super.key, required this.child, this.index = 0, this.dy = 18});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 40 + widget.index * 55), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, child) => Opacity(
          opacity: _a.value,
          child: Transform.translate(offset: Offset(0, (1 - _a.value) * widget.dy), child: child),
        ),
        child: widget.child,
      );
}

/// Scales down slightly while pressed, like a physical button.
class Press extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  const Press({super.key, required this.child, this.onTap, this.onLongPress, this.scale = .97, this.haptic = true});
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      );
}

// ----------------------------------------------------------- surfaces

class CreamCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final VoidCallback? onTap;
  final Color? border;
  const CreamCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 24, this.color = C.card, this.onTap, this.border});
  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? C.lineCard),
        boxShadow: C.soft,
      ),
      child: child,
    );
    return onTap == null ? box : Press(onTap: onTap, scale: .985, child: box);
  }
}

class IconChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final double size;
  final double radius;
  const IconChip(this.icon, {super.key, this.color = C.ink3, this.bg = C.fill, this.size = 40, this.radius = 13});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
        child: Icon(icon, size: size * .48, color: color),
      );
}

class StatusPill extends StatelessWidget {
  final ReqStatus status;
  final bool small;
  const StatusPill(this.status, {super.key, this.small = false});
  @override
  Widget build(BuildContext context) {
    final c = statusColors(status);
    return Container(
      height: small ? 24 : 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: c[0], borderRadius: BorderRadius.circular(13)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: c[2], borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(tr(context, statusKey(status)), style: Ty.ui(context, 12, w: FontWeight.w600, color: c[1])),
      ]),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  final Color? border;
  final IconData? icon;
  const Tag(this.text, {super.key, this.fg = C.ink2, this.bg = C.fill, this.border, this.icon});
  @override
  Widget build(BuildContext context) => Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13), border: border == null ? null : Border.all(color: border!)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 5)],
          Text(text, style: Ty.ui(context, 12, w: FontWeight.w600, color: fg)),
        ]),
      );
}

class Dot extends StatelessWidget {
  final Color color;
  final double size;
  const Dot(this.color, {super.key, this.size = 7});
  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size * .3)));
}

/// Chevron that points the reading direction (flips in Arabic).
class Chev extends StatelessWidget {
  final double size;
  final Color color;
  final bool back;
  const Chev({super.key, this.size = 20, this.color = C.ink4, this.back = false});
  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final right = back ? rtl : !rtl;
    return Icon(right ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: size, color: color);
  }
}

// ----------------------------------------------------------- buttons

class DarkButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool expand;
  final double height;
  final Color? color;
  const DarkButton(this.label, {super.key, this.icon, this.onTap, this.expand = false, this.height = 48, this.color});
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            gradient: color == null ? C.darkGradient : null,
            color: color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color ?? const Color(0xFF0A0A0D)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(.18), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, color: Colors.white, size: 18), const SizedBox(width: 8)],
            Text(label, style: Ty.ui(context, 14.5, w: FontWeight.w600, color: Colors.white)),
          ]),
        ),
      );
}

class LightButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color fg;
  final Color border;
  final bool expand;
  final double height;
  const LightButton(this.label, {super.key, this.icon, this.onTap, this.fg = C.ink, this.border = C.lineControl, this.expand = false, this.height = 48});
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: border), boxShadow: C.soft),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, color: fg, size: 18), const SizedBox(width: 8)],
            Text(label, style: Ty.ui(context, 14.5, w: FontWeight.w600, color: fg)),
          ]),
        ),
      );
}

class RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool badge;
  final double size;
  final Color bg;
  final Color fg;
  const RoundIcon(this.icon, {super.key, this.onTap, this.badge = false, this.size = 42, this.bg = Colors.white, this.fg = C.ink});
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle, border: Border.all(color: C.lineControl)),
            child: Icon(icon, size: size * .46, color: fg),
          ),
          if (badge)
            PositionedDirectional(
                top: 9, end: 10, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: C.badFill, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)))),
        ]),
      );
}

// ----------------------------------------------------------- layout pieces

class PageTitle extends StatelessWidget {
  final String title;
  final String? sub;
  final List<Widget> actions;
  const PageTitle(this.title, {super.key, this.sub, this.actions = const []});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (sub != null) Text(sub!, style: Ty.ui(context, 13, color: C.ink4, w: FontWeight.w500)),
              if (sub != null) const SizedBox(height: 2),
              Text(title, style: Ty.head(context, 34)),
            ]),
          ),
          ...actions.expand((w) => [const SizedBox(width: 8), w]),
        ]),
      );
}

class SectionHead extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Widget? trailing;
  const SectionHead(this.title, {super.key, this.action, this.onAction, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Row(children: [
          Expanded(child: Text(title, style: Ty.head(context, 22))),
          if (trailing != null) trailing!,
          if (action != null)
            Press(
              onTap: onAction,
              child: Row(children: [
                Text(action!, style: Ty.ui(context, 13, w: FontWeight.w600, color: C.ink3)),
                const Chev(size: 18, color: C.ink3),
              ]),
            ),
        ]),
      );
}

/// Sliding segmented control (Cream: white raised segment on a fill track).
class Segmented extends StatelessWidget {
  final List<String> labels;
  final List<int?> counts;
  final int index;
  final ValueChanged<int> onChanged;
  final bool dark;
  const Segmented({super.key, required this.labels, required this.index, required this.onChanged, this.counts = const [], this.dark = false});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = (box.maxWidth - 8) / labels.length;
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final left = 4 + w * (rtl ? labels.length - 1 - index : index);
      return Container(
        height: 46,
        decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(15)),
        child: Stack(children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            left: left,
            top: 4,
            width: w,
            height: 38,
            child: Container(
              decoration: BoxDecoration(
                color: dark ? null : Colors.white,
                gradient: dark ? C.darkGradient : null,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [BoxShadow(color: C.ink.withOpacity(.12), blurRadius: 4, offset: const Offset(0, 1))],
              ),
            ),
          ),
          Row(
            children: List.generate(labels.length, (i) {
              final on = i == index;
              final n = i < counts.length ? counts[i] : null;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  },
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: Ty.ui(context, 13.5, w: on ? FontWeight.w600 : FontWeight.w500, color: on ? (dark ? Colors.white : C.ink) : C.ink4),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(child: Text(labels[i], overflow: TextOverflow.ellipsis)),
                        if (n != null) ...[
                          const SizedBox(width: 5),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: on ? (dark ? Colors.white24 : C.fill) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
                            child: Text('$n', style: Ty.ui(context, 11.5, w: FontWeight.w600, color: on ? (dark ? Colors.white : C.ink2) : C.ink5)),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
              );
            }),
          ),
        ]),
      );
    });
  }
}

// ----------------------------------------------------------- avatar

/// Illustrated avatar, same drawing as the Cream web dashboard.
class Avatar extends StatelessWidget {
  final Person person;
  final double size;
  final bool ring;
  final Color ringColor;
  const Avatar(this.person, {super.key, this.size = 44, this.ring = false, this.ringColor = Colors.white});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(ring ? 2.5 : 0),
        decoration: BoxDecoration(shape: BoxShape.circle, color: ring ? ringColor : null),
        child: ClipOval(child: CustomPaint(painter: _AvatarPainter(person.female, person.seed), size: Size.square(size))),
      );
}

class _AvatarPainter extends CustomPainter {
  final bool f;
  final int seed;
  _AvatarPainter(this.f, this.seed);
  static const bgs = [Color(0xFFE6ECF8), Color(0xFFF6E7DD), Color(0xFFE2F1EA), Color(0xFFEFE6F6), Color(0xFFF8EFD9), Color(0xFFE1EEF2)];
  static const skins = [Color(0xFFF1C9A5), Color(0xFFE0A982), Color(0xFFC98C65), Color(0xFFA96D4A), Color(0xFFF4D3B4)];
  static const hairs = [Color(0xFF1D1A18), Color(0xFF3A2A20), Color(0xFF2B2623), Color(0xFF5A3B27)];
  static const cloths = [Color(0xFF2F5FD0), Color(0xFF0F766E), Color(0xFF7C4DDB), Color(0xFFC2570C), Color(0xFF14161C), Color(0xFFB4345A)];
  static const scarves = [Color(0xFFF4F2EE), Color(0xFF3A3F4B), Color(0xFFC9B8E8), Color(0xFFE8C9D3), Color(0xFFCFE3D8)];
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 64;
    canvas.scale(k);
    final paint = Paint()..isAntiAlias = true;
    canvas.drawRect(const Rect.fromLTWH(0, 0, 64, 64), paint..color = bgs[seed % 6]);
    final skin = skins[(seed * 3) % 5], hair = hairs[(seed * 7) % 4], cloth = cloths[(seed * 5) % 6];
    final body = Path()
      ..moveTo(8, 64)
      ..cubicTo(9, 51, 19, 46, 32, 46)
      ..cubicTo(45, 46, 55, 51, 56, 64)
      ..close();
    canvas.drawPath(body, paint..color = cloth);
    if (f) {
      final sc = scarves[seed % 5];
      final scarf = Path()
        ..moveTo(32, 8)
        ..cubicTo(21, 8, 15, 16, 15, 27)
        ..lineTo(15, 41)
        ..lineTo(49, 41)
        ..lineTo(49, 27)
        ..cubicTo(49, 16, 43, 8, 32, 8)
        ..close();
      canvas.drawPath(scarf, paint..color = sc);
      canvas.drawOval(const Rect.fromLTWH(21, 17, 22, 26), paint..color = skin);
      final band = Path()
        ..moveTo(21, 26)
        ..cubicTo(24, 17, 40, 17, 43, 26)
        ..cubicTo(38, 22, 26, 22, 21, 26)
        ..close();
      canvas.drawPath(band, paint..color = sc);
    } else {
      canvas.drawOval(const Rect.fromLTWH(21, 16, 22, 26), paint..color = skin);
      if (seed % 2 == 0) {
        final beard = Path()
          ..moveTo(22, 33)
          ..cubicTo(24, 44, 40, 44, 42, 33)
          ..cubicTo(39, 38, 25, 38, 22, 33)
          ..close();
        canvas.drawPath(beard, paint..color = hair.withOpacity(.85));
      }
      final top = Path()
        ..moveTo(20.5, 27)
        ..cubicTo(19.5, 15, 28.5, 10, 35.5, 11)
        ..cubicTo(42.5, 12, 45.5, 18, 43.5, 27)
        ..cubicTo(41.5, 21, 38.5, 19, 31.5, 19)
        ..cubicTo(24.5, 19, 22.5, 22, 20.5, 27)
        ..close();
      canvas.drawPath(top, paint..color = hair);
    }
    paint.color = const Color(0xFF2B2623);
    canvas.drawCircle(const Offset(27.5, 30), 1.25, paint);
    canvas.drawCircle(const Offset(36.5, 30), 1.25, paint);
    final smile = Path()
      ..moveTo(29, 36)
      ..quadraticBezierTo(32, 38.4, 35, 36);
    canvas.drawPath(
        smile,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF8A4B3A));
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter o) => o.f != f || o.seed != seed;
}

/// Overlapping avatars for approver lists.
class AvatarStack extends StatelessWidget {
  final List<Person> people;
  final double size;
  const AvatarStack(this.people, {super.key, this.size = 28});
  @override
  Widget build(BuildContext context) {
    final n = math.min(people.length, 4);
    return SizedBox(
      width: size + (n - 1) * size * .62,
      height: size,
      child: Stack(children: [
        for (int i = 0; i < n; i++) PositionedDirectional(start: i * size * .62, child: Avatar(people[i], size: size, ring: true)),
      ]),
    );
  }
}

// ----------------------------------------------------------- sheets & toasts

Future<T?> showCreamSheet<T>(BuildContext context, {required Widget Function(BuildContext) builder, bool full = false}) {
  HapticFeedback.lightImpact();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: C.ink.withOpacity(.36),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * (full ? .94 : .86)),
        decoration: const BoxDecoration(color: C.canvas, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 5, decoration: BoxDecoration(color: C.lineStrong, borderRadius: BorderRadius.circular(3))),
          Flexible(child: builder(ctx)),
        ]),
      ),
    ),
  );
}

void toast(BuildContext context, String text, {String? action, VoidCallback? onAction, IconData icon = Icons.check_circle_rounded}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
    duration: const Duration(milliseconds: 3200),
    content: Row(children: [
      Icon(icon, color: const Color(0xFF9FE3CF), size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: Ty.ui(context, 14, color: Colors.white, w: FontWeight.w500))),
    ]),
    action: action == null ? null : SnackBarAction(label: action, onPressed: onAction ?? () {}),
  ));
}

Future<bool> confirmDialog(BuildContext context, {required String title, required String body, required String yes, String? no, bool danger = false}) async {
  final r = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'close',
    barrierColor: C.ink.withOpacity(.36),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, a, b) => Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: math.min(MediaQuery.of(ctx).size.width - 48, 360),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: C.lifted),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Ty.head(ctx, 24)),
            const SizedBox(height: 8),
            Text(body, style: Ty.ui(ctx, 14, color: C.ink4, h: 1.45)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: LightButton(no ?? tr(ctx, 'Cancel'), onTap: () => Navigator.pop(ctx, false))),
              const SizedBox(width: 10),
              Expanded(child: DarkButton(yes, color: danger ? C.bad : null, onTap: () => Navigator.pop(ctx, true))),
            ]),
          ]),
        ),
      ),
    ),
    transitionBuilder: (ctx, a, b, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutBack);
      return FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .92, end: 1.0).animate(c), child: child));
    },
  );
  return r ?? false;
}

// ----------------------------------------------------------- graphics

/// A bar split into rounded segments (Cream "pills" language).
class SegBar extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double height;
  const SegBar(this.values, this.colors, {super.key, this.height = 12});
  @override
  Widget build(BuildContext context) {
    final total = values.fold<double>(0, (a, b) => a + b);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => LayoutBuilder(builder: (context, box) {
        final gap = 4.0;
        final avail = box.maxWidth - gap * (values.length - 1);
        return Row(
          children: List.generate(values.length, (i) {
            final w = total == 0 ? 0.0 : avail * values[i] / total;
            return Padding(
              padding: EdgeInsetsDirectional.only(end: i == values.length - 1 ? 0 : gap),
              child: Container(
                width: w,
                height: height,
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(color: C.dotOff, borderRadius: BorderRadius.circular(height / 2)),
                child: Container(width: w * t, height: height, decoration: BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(height / 2))),
              ),
            );
          }),
        );
      }),
    );
  }
}

/// Fine tick track filled to a share (Cream "present today" graphic).
class TickTrack extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const TickTrack(this.value, {super.key, this.color = C.ok, this.height = 22});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => CustomPaint(size: Size(double.infinity, height), painter: _TickPainter(v, color)),
      );
}

class _TickPainter extends CustomPainter {
  final double v;
  final Color color;
  _TickPainter(this.v, this.color);
  @override
  void paint(Canvas canvas, Size s) {
    const n = 34;
    final p = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < n; i++) {
      final t = i / (n - 1);
      final x = 2 + t * (s.width - 4);
      p.color = t <= v ? color : const Color(0xFFE3DFD8);
      canvas.drawLine(Offset(x, 2), Offset(x, s.height - (i % 5 == 0 ? 2 : 5)), p);
    }
  }

  @override
  bool shouldRepaint(covariant _TickPainter o) => o.v != v;
}

class Legend extends StatelessWidget {
  final Color color;
  final String value;
  final String label;
  const Legend(this.color, this.value, this.label, {super.key});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Dot(color),
        const SizedBox(width: 6),
        Text(value, style: Ty.ui(context, 13, w: FontWeight.w600)),
        const SizedBox(width: 4),
        Text(label, style: Ty.ui(context, 12.5, color: C.ink4)),
      ]);
}

/// Empty state with a soft illustration.
class EmptyState extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;
  const EmptyState(this.title, this.body, {super.key, this.icon = Icons.done_all_rounded});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
        child: Column(children: [
          Container(width: 64, height: 64, decoration: BoxDecoration(color: C.okBg, borderRadius: BorderRadius.circular(22)), child: Icon(icon, color: C.ok, size: 30)),
          const SizedBox(height: 14),
          Text(title, style: Ty.head(context, 22)),
          const SizedBox(height: 4),
          Text(body, textAlign: TextAlign.center, style: Ty.ui(context, 13.5, color: C.ink4)),
        ]),
      );
}
