import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'new_request.dart';

final _today = DateTime(2026, 12, 3);

DateTime _weekStart(DateTime d) => DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday % 7)); // Sunday first

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  static const _base = 52; // page index of the current week
  late final PageController _pc = PageController(initialPage: _base);
  DateTime selected = _today;
  int view = 0;
  int week = _base;
  final Set<String> open = {};

  DateTime _startFor(int page) => _weekStart(_today).add(Duration(days: 7 * (page - _base)));

  Color? _dot(DateTime d) {
    if (d.isAfter(_today)) return null;
    switch (logFor(d).state) {
      case 'present':
        return C.ok;
      case 'leave':
        return C.blue;
      case 'absent':
        return C.badFill;
      case 'missing':
        return C.amber;
      default:
        return null;
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ws = _startFor(week);
    final days = List.generate(7, (i) => ws.add(Duration(days: i))).where((d) => !d.isAfter(_today)).toList().reversed.toList();
    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          PageTitle(tr(context, 'Attendance'), sub: isAr(context) ? 'وردية 9:00 – 18:00 · برج الفيصلية' : '9:00 – 18:00 shift · Al-Faisaliah Tower'),
          Reveal(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: CreamCard(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 14),
                child: Column(children: [
                  Row(children: [
                    _NavBtn(back: true, onTap: () => _pc.previousPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic)),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(Fmt.monthYear(context, ws.add(const Duration(days: 3))),
                            key: ValueKey('${ws.month}-${ws.year}'), textAlign: TextAlign.center, style: Ty.head(context, 22)),
                      ),
                    ),
                    _NavBtn(back: false, onTap: week >= _base ? null : () => _pc.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic)),
                  ]),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 78,
                    child: PageView.builder(
                      controller: _pc,
                      itemCount: _base + 1,
                      onPageChanged: (i) {
                        HapticFeedback.selectionClick();
                        setState(() => week = i);
                      },
                      itemBuilder: (context, page) {
                        final s = _startFor(page);
                        return Row(
                          children: List.generate(7, (i) {
                            final d = s.add(Duration(days: i));
                            final sel = d.year == selected.year && d.month == selected.month && d.day == selected.day;
                            final isToday = d.year == _today.year && d.month == _today.month && d.day == _today.day;
                            final future = d.isAfter(_today);
                            final dot = _dot(d);
                            return Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: future
                                    ? null
                                    : () {
                                        HapticFeedback.selectionClick();
                                        setState(() {
                                          selected = d;
                                          open.add(_key(d));
                                        });
                                      },
                                child: Column(children: [
                                  Text(Fmt.dayShort(context, d), style: Ty.ui(context, 11.5, w: FontWeight.w600, color: isToday ? C.ink : C.ink5, ls: .4)),
                                  const SizedBox(height: 6),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutBack,
                                    width: 38,
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: sel ? C.darkGradient : null,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: (isToday && !sel) ? C.ink : Colors.transparent, width: 1.4),
                                    ),
                                    child: Text('${d.day}', style: Ty.num(17, color: sel ? Colors.white : (future ? C.ink5 : C.ink))),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(width: 6, height: 6, decoration: BoxDecoration(color: dot ?? Colors.transparent, borderRadius: BorderRadius.circular(2))),
                                ]),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                ]),
              ),
            ),
          ),
          Reveal(
            index: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(children: [
                Expanded(child: _Stat(icon: Icons.how_to_reg_outlined, label: tr(context, 'Present'), value: '21', of: '/24', color: C.ok, share: 21 / 24)),
                const SizedBox(width: 10),
                Expanded(child: _Stat(icon: Icons.beach_access_outlined, label: tr(context, 'Leaves'), value: '01', of: ' ${tr(context, 'days')}', color: C.blue, pills: 1)),
                const SizedBox(width: 10),
                Expanded(child: _Stat(icon: Icons.event_busy_outlined, label: tr(context, 'Absent'), value: '02', of: ' ${tr(context, 'days')}', color: C.badFill, pills: 2)),
              ]),
            ),
          ),
          Reveal(
            index: 2,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Segmented(labels: [tr(context, 'Records'), tr(context, 'Punch logs')], index: view, onChanged: (i) => setState(() => view = i)),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .03), end: Offset.zero).animate(a), child: c)),
            child: Column(
              key: ValueKey('v$view-$week'),
              children: [
                for (int i = 0; i < days.length; i++)
                  Reveal(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: view == 0 ? _RecordCard(logFor(days[i]), highlight: _same(days[i], selected)) : _PunchCard(logFor(days[i]), open: open.contains(_key(days[i])) || (open.isEmpty && i == 0), onToggle: () => setState(() {
                            final k = _key(days[i]);
                            if (open.isEmpty && i == 0) {
                              open.add('_none');
                            } else if (!open.remove(k)) {
                              open.add(k);
                            }
                          })),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';
}

class _NavBtn extends StatelessWidget {
  final bool back;
  final VoidCallback? onTap;
  const _NavBtn({required this.back, this.onTap});
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: onTap == null ? .3 : 1,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(13)),
            child: Center(child: Chev(back: back, color: C.ink, size: 22)),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label, value, of;
  final Color color;
  final double? share;
  final int? pills;
  const _Stat({required this.icon, required this.label, required this.value, required this.of, required this.color, this.share, this.pills});
  @override
  Widget build(BuildContext context) => CreamCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        radius: 20,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12.5, w: FontWeight.w600, color: C.ink2))),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(value, style: Ty.num(28)),
            Flexible(child: Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(of, maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 11.5, color: C.ink5)))),
          ]),
          const SizedBox(height: 10),
          if (share != null)
            TickTrack(share!, color: color, height: 16)
          else
            Row(
              children: List.generate(
                  5,
                  (i) => Expanded(
                        child: Container(
                          height: 7,
                          margin: EdgeInsetsDirectional.only(end: i == 4 ? 0 : 3),
                          decoration: BoxDecoration(color: i < (pills ?? 0) ? color : C.dotOff, borderRadius: BorderRadius.circular(4)),
                        ),
                      )),
            ),
        ]),
      );
}

String _dayLabel(BuildContext c, DateTime d) {
  final diff = DateTime(2026, 12, 3).difference(d).inDays;
  if (diff == 0) return tr(c, 'Today');
  if (diff == 1) return tr(c, 'Yesterday');
  return Fmt.dayName(c, d);
}

class _DateChip extends StatelessWidget {
  final DateTime d;
  final bool dark;
  const _DateChip(this.d, {this.dark = false});
  @override
  Widget build(BuildContext context) => Container(
        width: 62,
        height: 70,
        decoration: BoxDecoration(gradient: dark ? C.darkGradient : null, color: dark ? null : C.fill, borderRadius: BorderRadius.circular(18)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(d.day.toString().padLeft(2, '0'), style: Ty.num(28, color: dark ? Colors.white : C.ink)),
          const SizedBox(height: 2),
          Text(Fmt.dayShort(context, d), style: Ty.ui(context, 11, w: FontWeight.w600, color: dark ? Colors.white70 : C.ink4)),
        ]),
      );
}

class _RecordCard extends StatelessWidget {
  final DayLog l;
  final bool highlight;
  const _RecordCard(this.l, {this.highlight = false});
  @override
  Widget build(BuildContext context) {
    final t = l.total;
    String hm(int? h, int? m) => h == null ? '--:--' : Fmt.time(context, h, m!);
    if (l.state == 'weekend' || l.state == 'leave' || l.state == 'absent') {
      final c = l.state == 'leave' ? C.blue : (l.state == 'absent' ? C.badFill : C.ink5);
      final label = tr(context, l.state == 'leave' ? 'On leave' : (l.state == 'absent' ? 'Absent' : 'Weekend'));
      return CreamCard(
        padding: const EdgeInsets.all(12),
        color: l.state == 'weekend' ? C.fill2 : C.card,
        child: Row(children: [
          _DateChip(l.day),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_dayLabel(context, l.day), style: Ty.ui(context, 12.5, color: C.ink4)),
            const SizedBox(height: 4),
            Row(children: [Dot(c, size: 8), const SizedBox(width: 8), Text(label, style: Ty.ui(context, 15, w: FontWeight.w600))]),
          ])),
        ]),
      );
    }
    final missing = l.state == 'missing';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: highlight ? C.lifted : const []),
      child: CreamCard(
        padding: const EdgeInsets.all(12),
        border: highlight ? C.ink : (missing ? const Color(0xFFF2DDB0) : null),
        child: Column(children: [
          Row(children: [
            _DateChip(l.day, dark: highlight),
            const SizedBox(width: 12),
            Expanded(child: _cell(context, tr(context, 'First in'), hm(l.inH, l.inM))),
            Expanded(child: _cell(context, tr(context, 'Last out'), hm(l.outH, l.outM), warn: missing)),
            Expanded(child: _cell(context, tr(context, 'Total'), t == null ? '--:--' : Fmt.dur(context, t))),
          ]),
          const SizedBox(height: 10),
          Container(height: 1, color: C.lineRow),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 16, color: C.bad),
            const SizedBox(width: 6),
            Expanded(child: Text(officeName.of(context), maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12.5, color: C.ink3))),
            if (missing) ...[
              Tag(tr(context, 'Missing punch'), fg: C.warn, bg: C.warnBg),
              const SizedBox(width: 6),
              Press(
                onTap: () => showNewRequest(context, kind: ReqKind.punch),
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(gradient: C.darkGradient, borderRadius: BorderRadius.circular(10)),
                  child: Center(child: Text(tr(context, 'Fix'), style: Ty.ui(context, 12.5, w: FontWeight.w600, color: Colors.white))),
                ),
              ),
            ],
          ]),
        ]),
      ),
    );
  }

  Widget _cell(BuildContext c, String k, String v, {bool warn = false}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: Ty.ui(c, 11.5, color: C.ink4)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(v, style: Ty.ui(c, 14, w: FontWeight.w600, color: warn ? C.warn : C.ink)),
        ),
      ]);
}

class _PunchCard extends StatelessWidget {
  final DayLog l;
  final bool open;
  final VoidCallback onToggle;
  const _PunchCard(this.l, {required this.open, required this.onToggle});
  @override
  Widget build(BuildContext context) {
    if (l.punches.isEmpty) return _RecordCard(l);
    const kinds = {
      'Check in': (Icons.fingerprint, C.ok),
      'Break out': (Icons.free_breakfast_outlined, C.amber),
      'Break in': (Icons.fingerprint, C.amber),
      'Check out': (Icons.fingerprint, C.badFill),
    };
    return CreamCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        Press(
          onTap: onToggle,
          scale: .99,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              _DateChip(l.day, dark: open),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_dayLabel(context, l.day), style: Ty.ui(context, 12.5, color: C.ink4)),
                const SizedBox(height: 2),
                Text('${l.punches.length} ${isAr(context) ? 'بصمات' : 'punches'} · ${l.total == null ? tr(context, 'Missing punch') : Fmt.dur(context, l.total!)}',
                    style: Ty.ui(context, 15, w: FontWeight.w600, color: l.total == null ? C.warn : C.ink)),
              ])),
              AnimatedRotation(turns: open ? .5 : 0, duration: const Duration(milliseconds: 260), child: const Icon(Icons.keyboard_arrow_down_rounded, color: C.ink3)),
            ]),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !open
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Column(children: [
                    Container(height: 1, color: C.lineRow),
                    const SizedBox(height: 6),
                    for (int i = 0; i < l.punches.length; i++)
                      IntrinsicHeight(
                        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          SizedBox(
                            width: 36,
                            child: Column(children: [
                              const SizedBox(height: 10),
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(color: kinds[l.punches[i].kind]!.$2.withOpacity(.12), shape: BoxShape.circle),
                                child: Icon(kinds[l.punches[i].kind]!.$1, size: 18, color: kinds[l.punches[i].kind]!.$2),
                              ),
                              if (i < l.punches.length - 1) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: C.lineCard)),
                            ]),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(children: [
                                Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(tr(context, l.punches[i].kind), style: Ty.ui(context, 14.5, w: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(l.punches[i].place.of(context), style: Ty.ui(context, 12.5, color: C.ink4)),
                                ])),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(10)),
                                  child: Text(Fmt.time(context, l.punches[i].h, l.punches[i].m), style: Ty.ui(context, 12.5, w: FontWeight.w600)),
                                ),
                              ]),
                            ),
                          ),
                        ]),
                      ),
                  ]),
                ),
        ),
      ]),
    );
  }
}
