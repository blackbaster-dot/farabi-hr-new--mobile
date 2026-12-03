import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart' show ApprovalCard, ago;
import 'new_request.dart';
import 'request_detail.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  int tab = 0;
  final Set<ReqKind> kinds = {};
  final Set<ReqStatus> statuses = {};

  List<Req> _filter(List<Req> l) => l.where((r) => (kinds.isEmpty || kinds.contains(r.kind)) && (statuses.isEmpty || statuses.contains(r.status))).toList();

  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final lists = [_filter(st.mine), _filter(st.team), _filter(st.approvals)];
    final list = lists[tab];
    return SafeArea(
      bottom: false,
      child: Stack(children: [
        Column(children: [
          PageTitle(tr(context, 'Requests'), sub: isAr(context) ? 'كل طلباتك وطلبات فريقك' : 'Everything you and your team asked for'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Segmented(
              labels: [tr(context, 'My requests'), tr(context, 'Team'), tr(context, 'Approvals')],
              counts: [st.mine.length, 87, st.approvals.length],
              index: tab,
              onChanged: (i) => setState(() => tab = i),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(children: [
              _FilterChip(label: tr(context, 'Request type'), count: kinds.length, onTap: () => _pickKinds(context)),
              const SizedBox(width: 8),
              _FilterChip(label: tr(context, 'Status'), count: statuses.length, onTap: () => _pickStatus(context)),
              const Spacer(),
              if (kinds.isNotEmpty || statuses.isNotEmpty)
                Press(
                  onTap: () => setState(() {
                    kinds.clear();
                    statuses.clear();
                  }),
                  child: Text(tr(context, 'Clear'), style: Ty.ui(context, 13, w: FontWeight.w600, color: C.ink3)),
                ),
            ]),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .03), end: Offset.zero).animate(a), child: c)),
              child: list.isEmpty
                  ? ListView(key: ValueKey('e$tab'), children: [
                      tab == 2
                          ? EmptyState(tr(context, 'All caught up'), tr(context, 'Nothing is waiting for your approval'))
                          : EmptyState(tr(context, 'No requests match these filters'), '', icon: Icons.filter_alt_off_outlined),
                    ])
                  : ListView.builder(
                      key: ValueKey('l$tab-${kinds.length}-${statuses.length}'),
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 180),
                      itemCount: list.length + (tab == 2 ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (tab == 2 && i == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10, top: 2),
                            child: Row(children: [
                              const Icon(Icons.swipe_rounded, size: 16, color: C.ink4),
                              const SizedBox(width: 6),
                              Expanded(child: Text(tr(context, 'Swipe right to accept, left to decline'), style: Ty.ui(context, 12.5, color: C.ink4))),
                            ]),
                          );
                        }
                        final r = list[tab == 2 ? i - 1 : i];
                        final child = tab == 0 ? _MineTile(r) : (tab == 1 ? _TeamTile(r) : _ApprovalTile(r));
                        return Reveal(key: ValueKey(r.ref), index: i, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: child));
                      },
                    ),
            ),
          ),
        ]),
        PositionedDirectional(
          end: 18,
          bottom: 104,
          child: Press(
            onTap: () => showNewRequest(context),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                gradient: C.darkGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: C.ink.withOpacity(.35), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -6)],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.add_rounded, color: Colors.white),
                const SizedBox(width: 6),
                Text(tr(context, 'New request'), style: Ty.ui(context, 14.5, w: FontWeight.w600, color: Colors.white)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Future<void> _pickKinds(BuildContext context) async {
    final sel = Set<ReqKind>.from(kinds);
    await showCreamSheet(context, builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
          return _OptionSheet(
            title: tr(ctx, 'Request type'),
            options: [for (final k in ReqKind.values) (kindLabel(k).of(ctx), kindIcon(k), kindColor(k), sel.contains(k), () => set(() => sel.contains(k) ? sel.remove(k) : sel.add(k)))],
            onApply: () {
              setState(() {
                kinds
                  ..clear()
                  ..addAll(sel);
              });
              Navigator.pop(ctx);
            },
            onClear: () => set(() => sel.clear()),
          );
        }));
  }

  Future<void> _pickStatus(BuildContext context) async {
    final sel = Set<ReqStatus>.from(statuses);
    final opts = [ReqStatus.pending, ReqStatus.approved, ReqStatus.rejected];
    await showCreamSheet(context, builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
          return _OptionSheet(
            title: tr(ctx, 'Status'),
            options: [
              for (final s in opts) (tr(ctx, statusKey(s)), Icons.circle, statusColors(s)[2], sel.contains(s), () => set(() => sel.contains(s) ? sel.remove(s) : sel.add(s)))
            ],
            onApply: () {
              setState(() {
                statuses
                  ..clear()
                  ..addAll(sel);
              });
              Navigator.pop(ctx);
            },
            onClear: () => set(() => sel.clear()),
          );
        }));
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.count, required this.onTap});
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: count > 0 ? C.ink : C.lineControl)),
          child: Row(children: [
            Text(label, style: Ty.ui(context, 13, w: FontWeight.w600)),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(8)),
                child: Text('$count', style: const TextStyle(fontFamily: 'Bricolage', color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: C.ink3),
          ]),
        ),
      );
}

class _OptionSheet extends StatelessWidget {
  final String title;
  final List<(String, IconData, Color, bool, VoidCallback)> options;
  final VoidCallback onApply;
  final VoidCallback onClear;
  const _OptionSheet({required this.title, required this.options, required this.onApply, required this.onClear});
  @override
  Widget build(BuildContext context) => ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
        Row(children: [
          Expanded(child: Text(title, style: Ty.head(context, 28))),
          Press(onTap: onClear, child: Text(tr(context, 'Clear'), style: Ty.ui(context, 13.5, w: FontWeight.w600, color: C.ink3))),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.lineCard)),
          child: Column(children: [
            for (final o in options)
              Press(
                onTap: o.$5,
                scale: .99,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(color: o.$4 ? C.fill2 : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(color: o.$4 ? C.ink : Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: o.$4 ? C.ink : C.lineStrong, width: 1.5)),
                      child: o.$4 ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 12),
                    Icon(o.$2, size: o.$2 == Icons.circle ? 9 : 18, color: o.$3),
                    const SizedBox(width: 10),
                    Expanded(child: Text(o.$1, style: Ty.ui(context, 14.5, w: FontWeight.w500))),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        DarkButton(tr(context, 'Apply'), expand: true, height: 52, onTap: onApply),
      ]);
}

// ---------------------------------------------------------------- tiles

class _MineTile extends StatelessWidget {
  final Req r;
  const _MineTile(this.r);
  @override
  Widget build(BuildContext context) => CreamCard(
        padding: const EdgeInsets.all(14),
        onTap: () => openRequest(context, r),
        child: Row(children: [
          IconChip(kindIcon(r.kind), color: kindColor(r.kind), bg: kindColor(r.kind).withOpacity(.1), size: 52, radius: 17),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(kindLabel(r.kind).of(context), style: Ty.ui(context, 15.5, w: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${Fmt.dayMon(context, r.at)} ${r.at.year} · ${Fmt.time(context, r.at.hour, r.at.minute)}', style: Ty.ui(context, 12.5, color: C.ink4)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [StatusPill(r.status, small: true), Tag(r.sub.of(context), fg: C.info, bg: C.infoBg, border: C.infoLine)]),
          ])),
          const Chev(),
        ]),
      );
}

class _TeamTile extends StatelessWidget {
  final Req r;
  const _TeamTile(this.r);
  @override
  Widget build(BuildContext context) => CreamCard(
        padding: const EdgeInsets.all(14),
        onTap: () => openRequest(context, r),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(r.by, size: 50),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(context, 'Request by'), style: Ty.ui(context, 12, color: C.ink4)),
              Text('${r.by.name.of(context)} · ${r.by.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 15, w: FontWeight.w600)),
            ])),
            Text(ago(context, r.at), style: Ty.ui(context, 12, color: C.ink5)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(kindLabel(r.kind).of(context), icon: kindIcon(r.kind), fg: kindColor(r.kind), bg: kindColor(r.kind).withOpacity(.08)),
            Tag(r.sub.of(context), fg: C.info, bg: C.infoBg, border: C.infoLine),
            StatusPill(r.status),
          ]),
          const SizedBox(height: 12),
          Container(height: 1, color: C.lineRow),
          const SizedBox(height: 10),
          Row(children: [
            Text(tr(context, 'Other approvers'), style: Ty.ui(context, 12, color: C.ink4, w: FontWeight.w500)),
            const SizedBox(width: 10),
            AvatarStack(r.approvers, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(r.approvers.map((x) => x.name.of(context).split(' ').first).join(', '),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12.5, w: FontWeight.w600, color: C.ink2)),
            ),
          ]),
        ]),
      );
}

class _ApprovalTile extends StatelessWidget {
  final Req r;
  const _ApprovalTile(this.r);
  @override
  Widget build(BuildContext context) {
    Widget bg(bool accept) => Container(
          decoration: BoxDecoration(color: accept ? C.ok : C.bad, borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          alignment: accept ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(accept ? Icons.check_rounded : Icons.close_rounded, color: Colors.white),
            const SizedBox(width: 6),
            Text(tr(context, accept ? 'Accept' : 'Decline'), style: Ty.ui(context, 14, w: FontWeight.w600, color: Colors.white)),
          ]),
        );
    return Dismissible(
      key: ValueKey('dis-${r.ref}'),
      background: bg(true),
      secondaryBackground: bg(false),
      onUpdate: (d) {
        if (d.reached && !d.previousReached) HapticFeedback.mediumImpact();
      },
      confirmDismiss: (dir) async => true,
      onDismissed: (dir) => ApprovalCard.decide(context, r, dir == DismissDirection.startToEnd),
      child: CreamCard(
        padding: const EdgeInsets.all(14),
        onTap: () => openRequest(context, r, approver: true),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(r.by, size: 50),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(context, 'Request by'), style: Ty.ui(context, 12, color: C.ink4)),
              Text('${r.by.name.of(context)} · ${r.by.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 15, w: FontWeight.w600)),
            ])),
            Text(ago(context, r.at), style: Ty.ui(context, 12, color: C.ink5)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(kindLabel(r.kind).of(context), icon: kindIcon(r.kind), fg: kindColor(r.kind), bg: kindColor(r.kind).withOpacity(.08)),
            Tag(r.sub.of(context), fg: C.info, bg: C.infoBg, border: C.infoLine),
            StatusPill(r.status),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: DarkButton(tr(context, 'Accept'), icon: Icons.check_rounded, height: 42, color: C.ok, onTap: () => ApprovalCard.decide(context, r, true))),
            const SizedBox(width: 10),
            Expanded(child: LightButton(tr(context, 'Decline'), icon: Icons.close_rounded, height: 42, fg: C.bad, border: const Color(0xFFF2C9C4), onTap: () => ApprovalCard.decide(context, r, false))),
          ]),
        ]),
      ),
    );
  }
}
