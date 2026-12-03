import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'i18n.dart';
import 'screens/attendance.dart';
import 'screens/home.dart';
import 'screens/profile.dart';
import 'screens/requests.dart';
import 'screens/users.dart';
import 'theme.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  static void go(BuildContext context, int tab) => context.findAncestorStateOfType<_ShellState>()?.go(tab);
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  void go(int i) {
    if (i == tab) return;
    HapticFeedback.selectionClick();
    setState(() => tab = i);
  }

  @override
  Widget build(BuildContext context) {
    App.of(context); // rebuild on state changes (badges, language)
    final pages = const [HomeScreen(), RequestsScreen(), AttendanceScreen(), PeopleScreen(), ProfileScreen()];
    return Scaffold(
      backgroundColor: C.canvas,
      extendBody: true,
      body: Stack(children: [
        for (int i = 0; i < pages.length; i++)
          IgnorePointer(
            ignoring: i != tab,
            child: AnimatedOpacity(
              opacity: i == tab ? 1 : 0,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              child: AnimatedSlide(
                offset: i == tab ? Offset.zero : const Offset(0, .015),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: TickerMode(enabled: i == tab, child: pages[i]),
              ),
            ),
          ),
      ]),
      bottomNavigationBar: _NavBar(index: tab, onTap: go),
    );
  }
}

class _NavBar extends StatefulWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.onTap});
  @override
  State<_NavBar> createState() => _NavBarState();
}

/// iOS-style "liquid glass" tab bar: a frosted pill that blurs the page
/// behind it, every tab shows icon + label, and a lighter glass capsule
/// slides under the active tab.
class _NavBarState extends State<_NavBar> {
  int? pressed;

  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final items = [
      (Icons.space_dashboard_rounded, 'Home', 0),
      (Icons.inventory_2_rounded, 'Requests', st.approvals.length),
      (Icons.calendar_month_rounded, 'Attendance', 0),
      (Icons.people_alt_rounded, 'People', 0),
      (Icons.person_rounded, 'Profile', 0),
    ];
    const h = 66.0, pad = 5.0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: DecoratedBox(
          // soft drop shadow sits outside the clip so the glass can float
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(h / 2),
            boxShadow: [
              BoxShadow(color: C.ink.withOpacity(.14), blurRadius: 34, offset: const Offset(0, 14), spreadRadius: -10),
              BoxShadow(color: C.ink.withOpacity(.05), blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(h / 2),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                height: h,
                padding: const EdgeInsets.all(pad),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(h / 2),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withOpacity(.72), Colors.white.withOpacity(.48)],
                  ),
                  border: Border.all(color: Colors.white.withOpacity(.85), width: 1),
                ),
                child: LayoutBuilder(builder: (context, c) {
                  final w = c.maxWidth / items.length;
                  return Stack(children: [
                    // sliding glass lens under the active tab
                    AnimatedPositionedDirectional(
                      duration: const Duration(milliseconds: 460),
                      curve: Curves.easeOutBack,
                      start: widget.index * w,
                      top: 0,
                      bottom: 0,
                      width: w,
                      child: AnimatedScale(
                        scale: pressed == widget.index ? 1.06 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular((h - pad * 2) / 2),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [C.ink.withOpacity(.05), C.ink.withOpacity(.09)],
                            ),
                            border: Border.all(color: Colors.white.withOpacity(.9), width: 1),
                            boxShadow: [BoxShadow(color: C.ink.withOpacity(.06), blurRadius: 10, offset: const Offset(0, 3))],
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(items.length, (i) {
                        final it = items[i];
                        final on = i == widget.index;
                        final col = on ? C.ink : C.ink3;
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (_) => setState(() => pressed = i),
                            onTapCancel: () => setState(() => pressed = null),
                            onTapUp: (_) => setState(() => pressed = null),
                            onTap: () => widget.onTap(i),
                            child: Semantics(
                              selected: on,
                              button: true,
                              label: tr(context, it.$2),
                              child: AnimatedScale(
                                scale: pressed == i ? .88 : 1,
                                duration: const Duration(milliseconds: 160),
                                curve: Curves.easeOut,
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Stack(clipBehavior: Clip.none, children: [
                                    TweenAnimationBuilder<Color?>(
                                      tween: ColorTween(end: col),
                                      duration: const Duration(milliseconds: 260),
                                      builder: (_, v, __) => Icon(it.$1, size: 23, color: v),
                                    ),
                                    if (it.$3 > 0)
                                      PositionedDirectional(
                                        top: -4,
                                        end: -10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                          decoration: BoxDecoration(
                                              color: C.badFill, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 1.5)),
                                          child: Text('${it.$3}',
                                              style: const TextStyle(fontFamily: 'Bricolage', color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1.2)),
                                        ),
                                      ),
                                  ]),
                                  const SizedBox(height: 3),
                                  AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 260),
                                    style: Ty.ui(context, 10.5, w: on ? FontWeight.w600 : FontWeight.w500, color: col, h: 1.1),
                                    child: Text(tr(context, it.$2), maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ]);
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
