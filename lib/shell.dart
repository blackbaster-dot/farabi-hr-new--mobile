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

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final items = [
      (Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, 'Home', 0),
      (Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Requests', st.approvals.length),
      (Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Attendance', 0),
      (Icons.people_outline_rounded, Icons.people_rounded, 'People', 0),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile', 0),
    ];
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.96),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: C.lineCard),
          boxShadow: [BoxShadow(color: C.ink.withOpacity(.10), blurRadius: 30, offset: const Offset(0, 10), spreadRadius: -8)],
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final it = items[i];
            final on = i == index;
            return Expanded(
              flex: on ? 15 : 10,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutBack,
                  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
                  decoration: BoxDecoration(
                    gradient: on ? C.darkGradient : null,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Icon(on ? it.$2 : it.$1, size: 22, color: on ? Colors.white : C.ink4),
                      if (it.$4 > 0)
                        PositionedDirectional(
                          top: -5,
                          end: -9,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(color: C.badFill, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 1.5)),
                            child: Text('${it.$4}', style: const TextStyle(fontFamily: 'Bricolage', color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                          ),
                        ),
                    ]),
                    Flexible(
                      child: AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: on
                          ? Padding(
                              padding: const EdgeInsetsDirectional.only(start: 7),
                              child: Text(tr(context, it.$3),
                                  maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: Ty.ui(context, 12.5, w: FontWeight.w600, color: Colors.white)),
                            )
                          : const SizedBox.shrink(),
                    ),
                    ),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
