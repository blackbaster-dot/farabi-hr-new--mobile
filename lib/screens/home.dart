import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../shell.dart';
import '../theme.dart';
import '../widgets.dart';
import 'new_request.dart';
import 'request_detail.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final now = DateTime.now();
    final greet = now.hour < 12 ? 'Good morning' : (now.hour < 17 ? 'Good afternoon' : 'Good evening');
    final first = me.name.of(context).split(' ').first;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: C.ink,
        onRefresh: () async {
          HapticFeedback.mediumImpact();
          await Future.delayed(const Duration(milliseconds: 900));
        },
        child: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            Reveal(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
                child: Row(children: [
                  Image.asset('assets/img/logo_ink.png', height: 20),
                  const Spacer(),
                  _LangPill(),
                  const SizedBox(width: 8),
                  RoundIcon(Icons.campaign_outlined, onTap: () => _scrollHint(context)),
                  const SizedBox(width: 8),
                  RoundIcon(Icons.notifications_none_rounded, badge: true, onTap: () => _notifications(context)),
                ]),
              ),
            ),
            Reveal(
              index: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(Fmt.full(context, now), style: Ty.ui(context, 13, color: C.ink4, w: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text('${tr(context, greet)}, $first', style: Ty.head(context, 32)),
                ]),
              ),
            ),
            const Reveal(index: 2, child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: ClockCard())),
            Reveal(index: 3, child: SectionHead(tr(context, 'Quick actions'))),
            Reveal(index: 4, child: const _QuickActions()),
            Reveal(index: 5, child: SectionHead(tr(context, 'Leave balance'), action: tr(context, 'See all'), onAction: () => Shell.go(context, 4))),
            const Reveal(index: 6, child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: LeaveBalanceCard())),
            Reveal(
                index: 7,
                child: SectionHead(tr(context, 'Waiting for you'),
                    trailing: st.approvals.isEmpty
                        ? null
                        : Container(
                            margin: const EdgeInsetsDirectional.only(end: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: C.badBg, borderRadius: BorderRadius.circular(10)),
                            child: Text('${st.approvals.length}', style: Ty.ui(context, 12, w: FontWeight.w700, color: C.bad)),
                          ),
                    action: tr(context, 'See all'),
                    onAction: () => Shell.go(context, 1))),
            const Reveal(index: 8, child: _ApprovalCarousel()),
            Reveal(index: 9, child: SectionHead(tr(context, 'Announcements'))),
            for (int i = 0; i < announcements.length; i++)
              Reveal(index: 10 + i, child: Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: _AnnouncementCard(announcements[i]))),
          ],
        ),
      ),
    );
  }

  void _scrollHint(BuildContext context) => toast(context, tr(context, 'Announcements'), icon: Icons.campaign_rounded);

  void _notifications(BuildContext context) {
    showCreamSheet(context, builder: (ctx) {
      final st = App.read(ctx);
      final items = [
        (Icons.check_circle_outline_rounded, C.ok, isAr(ctx) ? 'تمت الموافقة على طلب العهدة' : 'Your asset request was approved', isAr(ctx) ? 'قبل 5 أيام' : '5 days ago'),
        (Icons.inventory_2_outlined, C.warn, isAr(ctx) ? '${st.approvals.length} طلبات بانتظار موافقتك' : '${st.approvals.length} requests are waiting for you', isAr(ctx) ? 'اليوم' : 'Today'),
        (Icons.campaign_outlined, C.info, isAr(ctx) ? 'ساعات العمل الشتوية تبدأ في 1 ديسمبر' : 'Winter working hours start on 1 December', isAr(ctx) ? 'قبل 5 أيام' : '5 days ago'),
      ];
      return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 30), children: [
        Text(tr(ctx, 'Notifications'), style: Ty.head(ctx, 28)),
        const SizedBox(height: 12),
        for (final it in items)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.lineCard)),
            child: Row(children: [
              IconChip(it.$1, color: it.$2, bg: it.$2.withOpacity(.1)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(it.$3, style: Ty.ui(ctx, 14, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(it.$4, style: Ty.ui(ctx, 12.5, color: C.ink4)),
              ])),
            ]),
          ),
      ]);
    });
  }
}

class _LangPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ar = isAr(context);
    return Press(
      onTap: () => App.read(context).setLocale(ar ? 'en' : 'ar'),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21), border: Border.all(color: C.lineControl)),
        child: Row(children: [
          const Icon(Icons.translate_rounded, size: 17, color: C.ink),
          const SizedBox(width: 6),
          Text(ar ? 'English' : 'عربي',
              style: TextStyle(fontFamily: ar ? 'Bricolage' : 'PlexArabic', fontSize: 13, fontWeight: FontWeight.w600, color: C.ink)),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ clock card

class ClockCard extends StatefulWidget {
  const ClockCard({super.key});
  @override
  State<ClockCard> createState() => _ClockCardState();
}

class _ClockCardState extends State<ClockCard> with SingleTickerProviderStateMixin {
  Timer? _t;
  late final AnimationController _hold = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _hint = false;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _hold.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        final st = App.read(context);
        st.toggleClock();
        _hold.value = 0;
        toast(context, st.clockedIn ? '${tr(context, 'Clocked in at')} ${Fmt.time(context, st.clockedAt.hour, st.clockedAt.minute)}' : '${tr(context, 'You clocked out')} · ${Fmt.dur(context, st.lastShift ?? Duration.zero)}',
            icon: Icons.fingerprint);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final worked = st.clockedIn ? DateTime.now().difference(st.clockedAt) : (st.lastShift ?? Duration.zero);
    final h = worked.inHours, m = worked.inMinutes % 60, s = worked.inSeconds % 60;
    final share = (worked.inMinutes / 540).clamp(0.0, 1.0);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF26282E), Color(0xFF14161C), Color(0xFF0D0E11)]),
        boxShadow: C.lifted,
      ),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _DotGrid())),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.08), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withOpacity(.1))),
                child: Row(children: [
                  const Icon(Icons.location_on_rounded, size: 15, color: Color(0xFFFF8A7A)),
                  const SizedBox(width: 5),
                  Text(isAr(context) ? 'وادي البيضاء' : 'Wadi Al-Baida', style: Ty.ui(context, 12, w: FontWeight.w600, color: Colors.white)),
                ]),
              ),
              const Spacer(),
              _LiveChip(on: st.clockedIn),
            ]),
            const SizedBox(height: 18),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Text(h.toString().padLeft(2, '0'), style: Ty.num(58, color: Colors.white)),
                  Text('h ', style: Ty.num(26, color: Colors.white54)),
                  Text(m.toString().padLeft(2, '0'), style: Ty.num(58, color: Colors.white)),
                  Text('m', style: Ty.num(26, color: Colors.white54)),
                  const SizedBox(width: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .4), end: Offset.zero).animate(a), child: c)),
                    child: Text(s.toString().padLeft(2, '0'), key: ValueKey(s), style: Ty.num(18, color: const Color(0xFF9FE3CF))),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 2),
            Text(st.clockedIn ? tr(context, 'of your 9h shift') : tr(context, 'Not clocked in'), style: Ty.ui(context, 13, color: Colors.white60)),
            const SizedBox(height: 14),
            _ShiftBar(share: share, inAt: st.clockedIn ? Fmt.time(context, st.clockedAt.hour, st.clockedAt.minute) : '--:--'),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _hint = true);
                Future.delayed(const Duration(milliseconds: 1600), () {
                  if (mounted) setState(() => _hint = false);
                });
              },
              onLongPressStart: (_) {
                HapticFeedback.selectionClick();
                _hold.forward();
              },
              onLongPressEnd: (_) {
                if (_hold.status != AnimationStatus.completed) _hold.reverse();
              },
              child: AnimatedBuilder(
                animation: _hold,
                builder: (context, _) => Transform.scale(
                  scale: 1 - _hold.value * .03,
                  child: Container(
                    height: 56,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: Stack(children: [
                      FractionallySizedBox(
                        widthFactor: _hold.value,
                        child: Container(color: st.clockedIn ? const Color(0xFFFDE2DE) : const Color(0xFFD7F0E6)),
                      ),
                      Center(
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.fingerprint, size: 24, color: st.clockedIn ? C.bad : C.ok),
                          const SizedBox(width: 8),
                          Text(
                            _hint ? (isAr(context) ? 'استمر بالضغط…' : 'Keep holding…') : tr(context, st.clockedIn ? 'Hold to clock out' : 'Hold to clock in'),
                            style: Ty.ui(context, 15, w: FontWeight.w600),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _LiveChip extends StatefulWidget {
  final bool on;
  const _LiveChip({required this.on});
  @override
  State<_LiveChip> createState() => _LiveChipState();
}

class _LiveChipState extends State<_LiveChip> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(
          width: 14,
          height: 14,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Stack(alignment: Alignment.center, children: [
              if (widget.on)
                Container(
                  width: 6 + _c.value * 8,
                  height: 6 + _c.value * 8,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF34D399).withOpacity(1 - _c.value), width: 1.4)),
                ),
              Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.on ? const Color(0xFF34D399) : Colors.white38)),
            ]),
          ),
        ),
        const SizedBox(width: 6),
        Text(tr(context, widget.on ? 'Clocked in' : 'Not clocked in'), style: Ty.ui(context, 12.5, w: FontWeight.w600, color: Colors.white70)),
      ]);
}

class _ShiftBar extends StatelessWidget {
  final double share;
  final String inAt;
  const _ShiftBar({required this.share, required this.inAt});
  @override
  Widget build(BuildContext context) => Column(children: [
        LayoutBuilder(builder: (context, box) {
          const n = 36;
          return Row(
            children: List.generate(n, (i) {
              final t = i / (n - 1);
              final on = t <= share;
              final brk = t > .44 && t < .5;
              return Expanded(
                child: Center(
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300 + i * 12),
                    width: 3,
                    height: i % 6 == 0 ? 18 : 13,
                    decoration: BoxDecoration(
                      color: brk ? const Color(0xFFE8A317).withOpacity(on ? 1 : .35) : (on ? const Color(0xFF9FE3CF) : Colors.white.withOpacity(.14)),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
        const SizedBox(height: 8),
        Row(children: [
          Text(inAt, style: Ty.ui(context, 11.5, color: Colors.white54)),
          const Spacer(),
          Text('${tr(context, 'Break')} 13:00', style: Ty.ui(context, 11.5, color: const Color(0xFFE8A317))),
          const Spacer(),
          Text(Fmt.time(context, 18, 0), style: Ty.ui(context, 11.5, color: Colors.white54)),
        ]),
      ]);
}

class _DotGrid extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = Colors.white.withOpacity(.05);
    for (double y = 10; y < s.height; y += 14) {
      for (double x = 10; x < s.width; x += 14) {
        canvas.drawCircle(Offset(x, y), .9, p);
      }
    }
    final g = Paint()
      ..shader = const RadialGradient(colors: [Color(0x332F9E8F), Color(0x002F9E8F)]).createShader(Rect.fromCircle(center: Offset(s.width * .9, 0), radius: s.width * .7));
    canvas.drawRect(Offset.zero & s, g);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ------------------------------------------------------------------ quick actions

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.fingerprint, 'Punch correction', ReqKind.punch, C.amber),
      (Icons.beach_access_outlined, 'Leave', ReqKind.leave, C.blue),
      (Icons.description_outlined, 'Letter', ReqKind.letter, C.violet),
      (Icons.schedule_outlined, 'Excuse', ReqKind.excuse, C.orange),
      (Icons.devices_other_outlined, 'Asset', ReqKind.asset, C.teal),
      (Icons.logout_rounded, 'Resignation', ReqKind.resignation, C.badFill),
    ];
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          if (i == items.length) {
            return Press(
              onTap: () => showNewRequest(context),
              child: Container(
                width: 86,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: C.lineStrong, width: 1.2), color: C.fill2),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.add_rounded, size: 26, color: C.ink),
                  const SizedBox(height: 8),
                  Text(tr(context, 'New request'), textAlign: TextAlign.center, style: Ty.ui(context, 12, w: FontWeight.w600)),
                ]),
              ),
            );
          }
          final it = items[i];
          return Press(
            onTap: () => showNewRequest(context, kind: it.$3),
            child: Container(
              width: 86,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: C.lineCard)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconChip(it.$1, color: it.$4, bg: it.$4.withOpacity(.1), size: 42, radius: 14),
                const SizedBox(height: 8),
                Text(tr(context, it.$2), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12, w: FontWeight.w500, h: 1.15)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------------ leave balance

class LeaveBalanceCard extends StatelessWidget {
  final bool compact;
  const LeaveBalanceCard({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) => CreamCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const IconChip(Icons.beach_access_outlined, color: C.blue, bg: C.infoBg, size: 42),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(context, 'Annual leave'), style: Ty.ui(context, 15, w: FontWeight.w600)),
              Text('2026', style: Ty.ui(context, 12.5, color: C.ink4)),
            ])),
            Text('10.4', style: Ty.num(34)),
            const SizedBox(width: 4),
            Padding(padding: const EdgeInsets.only(top: 10), child: Text(tr(context, 'days'), style: Ty.ui(context, 12.5, color: C.ink4))),
          ]),
          const SizedBox(height: 16),
          const SegBar([9.42, 10.4, 10.38], [C.orange, C.teal, Color(0xFFCFDCFB)]),
          const SizedBox(height: 14),
          Wrap(spacing: 16, runSpacing: 8, children: [
            Legend(C.orange, '9.42', tr(context, 'Availed')),
            Legend(C.teal, '10.4', tr(context, 'Available')),
            Legend(const Color(0xFFCFDCFB), '10.38', tr(context, 'Accruing')),
          ]),
          if (!compact) ...[
            const SizedBox(height: 12),
            Container(height: 1, color: C.lineRow),
            const SizedBox(height: 10),
            Row(children: [
              Text(tr(context, 'Entitled'), style: Ty.ui(context, 13, color: C.ink4)),
              const Spacer(),
              Text('30.2 ${tr(context, 'days')}', style: Ty.ui(context, 13, w: FontWeight.w600)),
            ]),
          ],
        ]),
      );
}

// ------------------------------------------------------------------ approvals carousel

class _ApprovalCarousel extends StatefulWidget {
  const _ApprovalCarousel();
  @override
  State<_ApprovalCarousel> createState() => _ApprovalCarouselState();
}

class _ApprovalCarouselState extends State<_ApprovalCarousel> {
  final _pc = PageController(viewportFraction: .9);
  double _page = 0;
  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final list = st.approvals;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: list.isEmpty
          ? Padding(
              key: const ValueKey('empty'),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CreamCard(child: EmptyState(tr(context, 'All caught up'), tr(context, 'Nothing is waiting for your approval'))),
            )
          : Column(key: const ValueKey('list'), children: [
              SizedBox(
                height: 196,
                child: PageView.builder(
                  controller: _pc,
                  physics: const BouncingScrollPhysics(),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final r = list[i];
                    final d = (i - _page).abs().clamp(0.0, 1.0);
                    return Transform.scale(
                      scale: 1 - d * .05,
                      child: Opacity(opacity: 1 - d * .35, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: ApprovalCard(r))),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (int i = 0; i < list.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: (_page.round() == i) ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(color: (_page.round() == i) ? C.ink : C.lineStrong, borderRadius: BorderRadius.circular(3)),
                  ),
              ]),
            ]),
    );
  }
}

class ApprovalCard extends StatelessWidget {
  final Req r;
  final bool compact;
  const ApprovalCard(this.r, {super.key, this.compact = false});

  static void decide(BuildContext context, Req r, bool accept) {
    HapticFeedback.mediumImpact();
    final st = App.read(context);
    final idx = st.decide(r, accept);
    toast(context, '${tr(context, accept ? 'Accepted' : 'Declined')} · ${r.by.name.of(context)}',
        icon: accept ? Icons.check_circle_rounded : Icons.cancel_rounded, action: tr(context, 'Undo'), onAction: () => st.undo(r, idx));
  }

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.all(16),
      onTap: () => openRequest(context, r, approver: true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Avatar(r.by, size: 46),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(context, 'Request by'), style: Ty.ui(context, 12, color: C.ink4)),
            Text('${r.by.name.of(context)} · ${r.by.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 15, w: FontWeight.w600)),
          ])),
          Text(_ago(context, r.at), style: Ty.ui(context, 12, color: C.ink5)),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          Tag(kindLabel(r.kind).of(context), icon: kindIcon(r.kind), fg: kindColor(r.kind), bg: kindColor(r.kind).withOpacity(.08)),
          Tag(r.sub.of(context), fg: C.info, bg: C.infoBg, border: C.infoLine),
        ]),
        const Spacer(),
        Row(children: [
          Expanded(child: DarkButton(tr(context, 'Accept'), icon: Icons.check_rounded, height: 44, color: C.ok, onTap: () => decide(context, r, true))),
          const SizedBox(width: 10),
          Expanded(child: LightButton(tr(context, 'Decline'), icon: Icons.close_rounded, height: 44, fg: C.bad, border: const Color(0xFFF2C9C4), onTap: () => decide(context, r, false))),
        ]),
      ]),
    );
  }
}

String _ago(BuildContext c, DateTime t) {
  final d = DateTime(2026, 12, 3, 12).difference(t);
  if (d.inHours < 24) return isAr(c) ? 'قبل ${math.max(1, d.inHours)} س' : '${math.max(1, d.inHours)}h ago';
  return isAr(c) ? 'قبل ${d.inDays} يوم' : '${d.inDays}d ago';
}

String ago(BuildContext c, DateTime t) => _ago(c, t);

// ------------------------------------------------------------------ announcements

class _AnnouncementCard extends StatelessWidget {
  final Announcement a;
  const _AnnouncementCard(this.a);
  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final liked = st.liked.contains(a.id), read = st.read.contains(a.id);
    return CreamCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconChip(Icons.campaign_outlined, color: a.critical ? C.bad : C.info, bg: a.critical ? C.badBg : C.infoBg, size: 38),
          const SizedBox(width: 10),
          Tag(tr(context, a.critical ? 'Critical' : 'Important'), fg: a.critical ? C.bad : C.info, bg: a.critical ? C.badBg : C.infoBg),
          const Spacer(),
          AnimatedOpacity(
            opacity: read ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: Row(children: [
              const Icon(Icons.done_all_rounded, size: 16, color: C.ok),
              const SizedBox(width: 4),
              Text(tr(context, 'Read'), style: Ty.ui(context, 12, color: C.ok, w: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Text(a.title.of(context), style: Ty.ui(context, 16, w: FontWeight.w600, h: 1.3)),
        const SizedBox(height: 6),
        Text(a.body.of(context), style: Ty.ui(context, 13.5, color: C.ink4, h: 1.45)),
        const SizedBox(height: 8),
        Text('${tr(context, 'Published')} ${Fmt.dayMon(context, a.at)}', style: Ty.ui(context, 12, color: C.ink5)),
        const SizedBox(height: 14),
        Row(children: [
          Press(
            onTap: () => st.like(a),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: liked ? C.okBg : Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: liked ? const Color(0xFFBFE3D2) : C.lineControl)),
              child: Row(children: [
                AnimatedScale(
                  scale: liked ? 1.15 : 1,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.elasticOut,
                  child: Icon(liked ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined, size: 18, color: liked ? C.ok : C.ink2),
                ),
                const SizedBox(width: 6),
                Text('${a.likes}', style: Ty.num(15, color: liked ? C.ok : C.ink2)),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Press(
              onTap: read ? null : () => st.markRead(a),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: read ? C.fill2 : Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: C.lineControl)),
                child: Text(tr(context, read ? 'Read' : 'Mark as read'), style: Ty.ui(context, 13.5, w: FontWeight.w600, color: read ? C.ink5 : C.ink)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
