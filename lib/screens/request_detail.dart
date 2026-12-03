import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart' show ApprovalCard;

void openRequest(BuildContext context, Req r, {bool approver = false}) {
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, __, ___) => RequestDetail(r: r, approver: approver),
    transitionsBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return FadeTransition(opacity: c, child: SlideTransition(position: Tween(begin: const Offset(0, .06), end: Offset.zero).animate(c), child: child));
    },
  ));
}

class RequestDetail extends StatefulWidget {
  final Req r;
  final bool approver;
  const RequestDetail({super.key, required this.r, this.approver = false});
  @override
  State<RequestDetail> createState() => _RequestDetailState();
}

class _RequestDetailState extends State<RequestDetail> {
  int tab = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final r = widget.r;
    final comments = st.comments[r.ref] ?? const <Comment>[];
    final mineAndOpen = r.by.id == me.id && r.status == ReqStatus.pending;
    final canDecide = widget.approver && r.status == ReqStatus.pending && st.approvals.contains(r);
    return Scaffold(
      backgroundColor: C.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(children: [
              RoundIcon(Directionality.of(context) == TextDirection.rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.ref, style: Ty.ui(context, 12.5, color: C.ink4, w: FontWeight.w500)),
                Text(kindLabel(r.kind).of(context), style: Ty.head(context, 26)),
              ])),
              StatusPill(r.status),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Segmented(
              labels: [tr(context, 'Request details'), tr(context, 'Approvers')],
              counts: [null, r.approvers.length],
              index: tab,
              onChanged: (i) => setState(() => tab = i),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .03), end: Offset.zero).animate(a), child: c)),
              child: tab == 0 ? _details(context, r) : _approvers(context, r, comments),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: (!mineAndOpen && !canDecide)
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(color: C.canvas, border: Border(top: BorderSide(color: C.lineCard))),
                child: canDecide
                    ? Row(children: [
                        Expanded(
                            child: DarkButton(tr(context, 'Accept'), icon: Icons.check_rounded, color: C.ok, onTap: () {
                          ApprovalCard.decide(context, r, true);
                          Navigator.pop(context);
                        })),
                        const SizedBox(width: 10),
                        Expanded(
                            child: LightButton(tr(context, 'Decline'), icon: Icons.close_rounded, fg: C.bad, border: const Color(0xFFF2C9C4), onTap: () {
                          ApprovalCard.decide(context, r, false);
                          Navigator.pop(context);
                        })),
                      ])
                    : Row(children: [
                        Expanded(child: LightButton(tr(context, 'Cancel request'), fg: C.ink, border: C.ink, onTap: () => _cancel(context, r))),
                        const SizedBox(width: 10),
                        Press(
                          onTap: () => _cancel(context, r),
                          child: Container(
                            width: 52,
                            height: 48,
                            decoration: BoxDecoration(color: C.badBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF2C9C4))),
                            child: const Icon(Icons.delete_outline_rounded, color: C.bad),
                          ),
                        ),
                      ]),
              ),
            ),
    );
  }

  Future<void> _cancel(BuildContext context, Req r) async {
    final ok = await confirmDialog(context,
        title: tr(context, 'Cancel this request?'), body: tr(context, 'Your approvers will be told it was withdrawn.'), yes: tr(context, 'Cancel request'), no: tr(context, 'Keep it'), danger: true);
    if (!ok || !mounted) return;
    HapticFeedback.mediumImpact();
    App.read(context).cancel(r);
    Navigator.pop(context);
    toast(context, '${tr(context, 'Request cancelled')} · ${r.ref}', icon: Icons.delete_outline_rounded);
  }

  // ---------------------------------------------------------------- details tab
  Widget _details(BuildContext context, Req r) {
    final hasDates = r.from != null && r.to != null;
    final days = hasDates ? r.to!.difference(r.from!).inDays + 1 : 0;
    return ListView(
      key: const ValueKey('d'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        Reveal(
          child: CreamCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconChip(kindIcon(r.kind), color: kindColor(r.kind), bg: kindColor(r.kind).withOpacity(.1), size: 50, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(kindLabel(r.kind).of(context), style: Ty.ui(context, 16, w: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${Fmt.dayMon(context, r.at)} ${r.at.year} · ${Fmt.time(context, r.at.hour, r.at.minute)}', style: Ty.ui(context, 13, color: C.ink4)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [StatusPill(r.status, small: true), Tag(r.sub.of(context), fg: C.info, bg: C.infoBg, border: C.infoLine)]),
                ])),
              ]),
              if (hasDates) ...[
                const SizedBox(height: 20),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  _dateBlock(context, tr(context, 'From'), r.from!, CrossAxisAlignment.start),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 22),
                      child: Row(children: [
                        const SizedBox(width: 8),
                        const Dot(C.ok, size: 8),
                        Expanded(child: CustomPaint(size: const Size(double.infinity, 2), painter: _Dashed())),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(10)),
                          child: Text('$days ${tr(context, 'days')}', style: Ty.ui(context, 12, w: FontWeight.w600)),
                        ),
                        Expanded(child: CustomPaint(size: const Size(double.infinity, 2), painter: _Dashed())),
                        const Dot(C.badFill, size: 8),
                        const SizedBox(width: 8),
                      ]),
                    ),
                  ),
                  _dateBlock(context, tr(context, 'To'), r.to!, CrossAxisAlignment.end),
                ]),
              ],
              const SizedBox(height: 16),
              Container(height: 1, color: C.lineRow),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _kv(context, tr(context, 'Request ID'), r.ref)),
                Container(width: 1, height: 34, color: C.lineRow),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr(context, 'Request by'), style: Ty.ui(context, 12, color: C.ink4)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Avatar(r.by, size: 24),
                      const SizedBox(width: 6),
                      Expanded(child: Text(r.by.name.of(context), maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 13.5, w: FontWeight.w600))),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ),
        ),
        if (r.kind == ReqKind.leave) ...[
          const SizedBox(height: 12),
          Reveal(
            index: 1,
            child: CreamCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const IconChip(Icons.beach_access_outlined, color: C.blue, bg: C.infoBg, size: 40),
                  const SizedBox(width: 12),
                  Expanded(child: Text(tr(context, 'Leave balance'), style: Ty.ui(context, 15, w: FontWeight.w600))),
                ]),
                const SizedBox(height: 14),
                SegBar([8, days.toDouble()], const [C.teal, C.orange]),
                const SizedBox(height: 12),
                Wrap(spacing: 16, runSpacing: 6, children: [
                  Legend(C.ink5, '18', tr(context, 'Balance')),
                  Legend(C.orange, '-$days', tr(context, 'Requested')),
                  Legend(C.teal, '${18 - days}', tr(context, 'Remaining')),
                ]),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Reveal(
          index: 2,
          child: CreamCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('${tr(context, 'Attachments')} (1)', style: Ty.ui(context, 15, w: FontWeight.w600))),
                Tag('1 ${tr(context, 'Verified')}', fg: C.ok, bg: C.okBg, icon: Icons.verified_rounded),
              ]),
              const SizedBox(height: 12),
              Press(
                onTap: () => toast(context, 'marriage_notarized.pdf', icon: Icons.picture_as_pdf_rounded),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: C.fill2, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.lineCard)),
                  child: Row(children: [
                    const IconChip(Icons.picture_as_pdf_rounded, color: C.bad, bg: C.badBg, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('marriage_notarized.pdf', style: Ty.ui(context, 14, w: FontWeight.w600)),
                      Text('1.8 MB', style: Ty.ui(context, 12.5, color: C.ink4)),
                    ])),
                    const Icon(Icons.download_rounded, color: C.ink3),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          index: 3,
          child: CreamCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(context, 'Extra information'), style: Ty.ui(context, 15, w: FontWeight.w600)),
              const SizedBox(height: 12),
              _kv(context, tr(context, 'Reason'), r.reason.of(context).isEmpty ? '—' : r.reason.of(context), big: false),
              const SizedBox(height: 12),
              Container(height: 1, color: C.lineRow),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _kv(context, tr(context, 'Flight ticket'), tr(context, 'Not needed'), big: false)),
                Expanded(child: _kv(context, tr(context, 'Exit re-entry visa'), tr(context, 'Not needed'), big: false)),
              ]),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _dateBlock(BuildContext c, String l, DateTime d, CrossAxisAlignment a) => Column(crossAxisAlignment: a, children: [
        Text(l, style: Ty.ui(c, 12, color: C.ink4)),
        const SizedBox(height: 2),
        Text(Fmt.dayMon(c, d), style: Ty.num(26)),
        Text('${Fmt.dayName(c, d)}, ${d.year}', style: Ty.ui(c, 12, color: C.ink4)),
      ]);

  Widget _kv(BuildContext c, String k, String v, {bool big = true}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: Ty.ui(c, 12, color: C.ink4)),
        const SizedBox(height: 4),
        Text(v, style: Ty.ui(c, big ? 14.5 : 14, w: big ? FontWeight.w600 : FontWeight.w500, h: 1.4)),
      ]);

  // ---------------------------------------------------------------- approvers tab
  Widget _approvers(BuildContext context, Req r, List<Comment> comments) {
    final decided = r.status != ReqStatus.pending;
    return ListView(
      key: const ValueKey('a'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        for (int i = 0; i < r.approvers.length; i++)
          Reveal(
            index: i,
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 28,
                  child: Column(children: [
                    const SizedBox(height: 26),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: decided ? statusColors(r.status)[2] : (i == 0 ? Colors.white : C.fill),
                        border: Border.all(color: decided ? statusColors(r.status)[2] : (i == 0 ? C.amber : C.lineStrong), width: 2),
                      ),
                      child: decided
                          ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                          : (i == 0 ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: C.amber, shape: BoxShape.circle))) : null),
                    ),
                    if (i < r.approvers.length - 1) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: C.lineCard)),
                  ]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CreamCard(
                      padding: const EdgeInsets.all(14),
                      border: (!decided && i == 0) ? const Color(0xFFF2DDB0) : null,
                      child: Row(children: [
                        Avatar(r.approvers[i], size: 46),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${r.approvers[i].name.of(context)} · ${r.approvers[i].id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 14.5, w: FontWeight.w600)),
                          Text('${r.approvers[i].role.of(context)} · ${r.approvers[i].dept.of(context)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12.5, color: C.ink4)),
                          const SizedBox(height: 8),
                          Row(children: [
                            StatusPill(decided ? r.status : (i == 0 ? ReqStatus.pending : ReqStatus.waiting), small: true),
                            if (!decided && i == 0) ...[const SizedBox(width: 6), Text(tr(context, 'Current step'), style: Ty.ui(context, 11.5, color: C.warn))],
                          ]),
                        ])),
                        if (!decided && i == 0 && r.by.id == me.id)
                          RoundIcon(Icons.notifications_active_outlined, size: 40, onTap: () {
                            HapticFeedback.mediumImpact();
                            toast(context, '${tr(context, 'Reminder sent')} · ${r.approvers[i].name.of(context)}', icon: Icons.notifications_active_rounded);
                          }),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        Reveal(
          index: r.approvers.length,
          child: CreamCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${tr(context, 'Comments')} (${comments.length})', style: Ty.ui(context, 15, w: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _comment,
                    style: Ty.ui(context, 14.5),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(context, r),
                    decoration: InputDecoration(
                      hintText: tr(context, 'Write a comment'),
                      hintStyle: Ty.ui(context, 14.5, color: C.ink5),
                      isDense: true,
                      filled: true,
                      fillColor: C.fill2,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.lineControl)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.ink, width: 1.4)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Press(
                  onTap: () => _send(context, r),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(gradient: C.darkGradient, borderRadius: BorderRadius.circular(14)),
                    child: Icon(Directionality.of(context) == TextDirection.rtl ? Icons.send_rounded : Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              for (final cm in comments.reversed)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Avatar(cm.by, size: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Flexible(child: Text(cm.by.name.of(context), maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 13.5, w: FontWeight.w600))),
                          const SizedBox(width: 6),
                          Text('${Fmt.dayMon(context, cm.at)} · ${Fmt.time(context, cm.at.hour, cm.at.minute)}', style: Ty.ui(context, 11.5, color: C.ink5)),
                        ]),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cm.by.id == me.id ? C.infoBg : C.fill2,
                            borderRadius: const BorderRadiusDirectional.only(topEnd: Radius.circular(14), bottomStart: Radius.circular(14), bottomEnd: Radius.circular(14), topStart: Radius.circular(4)),
                          ),
                          child: Text(cm.text, style: Ty.ui(context, 13.5, h: 1.45)),
                        ),
                      ]),
                    ),
                  ]),
                ),
            ]),
          ),
        ),
      ],
    );
  }

  void _send(BuildContext context, Req r) {
    final t = _comment.text.trim();
    if (t.isEmpty) return;
    HapticFeedback.lightImpact();
    App.read(context).addComment(r.ref, t);
    _comment.clear();
    FocusScope.of(context).unfocus();
  }
}

class _Dashed extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = C.lineStrong
      ..strokeWidth = 1.4;
    for (double x = 4; x < s.width - 4; x += 7) {
      canvas.drawLine(Offset(x, s.height / 2), Offset(x + 3.5, s.height / 2), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
