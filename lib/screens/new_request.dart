import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';

Future<void> showNewRequest(BuildContext context, {ReqKind? kind}) =>
    showCreamSheet(context, full: true, builder: (ctx) => _NewRequestSheet(initial: kind));

class _NewRequestSheet extends StatefulWidget {
  final ReqKind? initial;
  const _NewRequestSheet({this.initial});
  @override
  State<_NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<_NewRequestSheet> {
  ReqKind? kind;
  String sub = 'Annual';
  DateTimeRange? range;
  final note = TextEditingController();
  bool attached = false;
  bool sending = false;

  static const _subs = {
    ReqKind.leave: ['Annual', 'Sick', 'Marriage', 'Hajj', 'Unpaid'],
    ReqKind.letter: ['Salary certificate', 'Car purchase', 'Embassy', 'Bank'],
    ReqKind.asset: ['Laptop', 'Camera', 'Phone', 'Monitor'],
    ReqKind.excuse: ['Partial day', 'Full day'],
    ReqKind.punch: ['Missed check-in', 'Missed check-out'],
    ReqKind.medical: ['Dental', 'Optical', 'General'],
    ReqKind.resignation: ['30 days notice', '60 days notice'],
  };
  static const _subAr = {
    'Annual': 'سنوية', 'Sick': 'مرضية', 'Marriage': 'زواج', 'Hajj': 'حج', 'Unpaid': 'بدون راتب',
    'Salary certificate': 'شهادة راتب', 'Car purchase': 'شراء سيارة', 'Embassy': 'سفارة', 'Bank': 'بنك',
    'Laptop': 'حاسوب محمول', 'Camera': 'كاميرا', 'Phone': 'هاتف', 'Monitor': 'شاشة',
    'Partial day': 'جزء من اليوم', 'Full day': 'يوم كامل', 'Missed check-in': 'نسيان بصمة الدخول', 'Missed check-out': 'نسيان بصمة الخروج',
    'Dental': 'أسنان', 'Optical': 'بصريات', 'General': 'عام', '30 days notice': 'إشعار 30 يومًا', '60 days notice': 'إشعار 60 يومًا',
  };

  @override
  void initState() {
    super.initState();
    kind = widget.initial;
    if (kind != null) sub = _subs[kind]!.first;
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  bool get needsDates => kind == ReqKind.leave || kind == ReqKind.excuse || kind == ReqKind.punch;

  Future<void> _pickDates() async {
    final now = DateTime(2026, 12, 3);
    final r = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: range,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: C.ink, onPrimary: Colors.white, secondaryContainer: C.fill)),
        child: child!,
      ),
    );
    if (r != null) setState(() => range = r);
  }

  Future<void> _submit() async {
    if (needsDates && range == null) {
      HapticFeedback.heavyImpact();
      toast(context, tr(context, 'Choose dates first'), icon: Icons.info_outline_rounded);
      return;
    }
    setState(() => sending = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final st = App.read(context);
    final prefix = {ReqKind.leave: 'LV', ReqKind.letter: 'LT', ReqKind.asset: 'AS', ReqKind.excuse: 'EX', ReqKind.punch: 'PC', ReqKind.medical: 'MD', ReqKind.resignation: 'RS'}[kind]!;
    final r = Req('$prefix-2026-${900 + st.mine.length}', kind!, L(sub, _subAr[sub] ?? sub), ReqStatus.pending, DateTime.now(), me,
        from: range?.start, to: range?.end, reason: L(note.text, note.text), approvers: [p(956), p(2026)]);
    st.addRequest(r);
    HapticFeedback.heavyImpact();
    Navigator.pop(context);
    toast(context, '${tr(context, 'Request sent')} · ${r.ref}');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(a), child: c)),
        child: kind == null ? _picker(context) : _form(context),
      ),
    );
  }

  Widget _picker(BuildContext context) {
    final items = [
      (ReqKind.leave, 'Leave', Icons.beach_access_outlined),
      (ReqKind.punch, 'Punch correction', Icons.fingerprint),
      (ReqKind.letter, 'Letter', Icons.description_outlined),
      (ReqKind.excuse, 'Excuse', Icons.schedule_outlined),
      (ReqKind.asset, 'Asset', Icons.devices_other_outlined),
      (ReqKind.medical, 'Medical & dental', Icons.medical_services_outlined),
      (ReqKind.resignation, 'Resignation', Icons.logout_rounded),
    ];
    return SingleChildScrollView(
      key: const ValueKey('picker'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr(context, 'New request'), style: Ty.ui(context, 13, color: C.ink4, w: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(tr(context, 'What do you need?'), style: Ty.head(context, 30)),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            for (int i = 0; i < items.length; i++)
              Reveal(
                index: i,
                dy: 10,
                child: Press(
                  onTap: () => setState(() {
                    kind = items[i].$1;
                    sub = _subs[kind]!.first;
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.lineCard)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      IconChip(items[i].$3, color: kindColor(items[i].$1), bg: kindColor(items[i].$1).withOpacity(.1), size: 38),
                      Text(tr(context, items[i].$2), style: Ty.ui(context, 14, w: FontWeight.w600)),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ]),
    );
  }

  Widget _form(BuildContext context) {
    final k = kind!;
    final days = range == null ? 0 : range!.end.difference(range!.start).inDays + 1;
    return SingleChildScrollView(
      key: ValueKey('form-$k'),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (widget.initial == null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: RoundIcon(Icons.arrow_back_rounded, size: 38, onTap: () => setState(() => kind = null)),
            ),
          IconChip(kindIcon(k), color: kindColor(k), bg: kindColor(k).withOpacity(.1), size: 38),
          const SizedBox(width: 10),
          Expanded(child: Text(kindLabel(k).of(context), style: Ty.head(context, 26))),
        ]),
        const SizedBox(height: 20),
        _label(context, k == ReqKind.leave ? tr(context, 'Leave type') : tr(context, 'Request type')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in _subs[k]!)
            Press(
              onTap: () => setState(() => sub = s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: sub == s ? C.ink : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: sub == s ? C.ink : C.lineControl),
                ),
                child: Center(child: Text(isAr(context) ? (_subAr[s] ?? s) : s, style: Ty.ui(context, 13.5, w: FontWeight.w500, color: sub == s ? Colors.white : C.ink2))),
              ),
            ),
        ]),
        if (needsDates) ...[
          const SizedBox(height: 18),
          _label(context, tr(context, 'Dates')),
          Press(
            onTap: _pickDates,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.lineControl)),
              child: range == null
                  ? Row(children: [
                      const Icon(Icons.calendar_month_outlined, color: C.ink3),
                      const SizedBox(width: 10),
                      Text(tr(context, 'Pick dates'), style: Ty.ui(context, 14.5, color: C.ink4)),
                      const Spacer(),
                      const Chev(),
                    ])
                  : Row(children: [
                      _dateCol(context, tr(context, 'From'), range!.start, CrossAxisAlignment.start),
                      Expanded(
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(10)),
                            child: Text('$days ${tr(context, 'days')}', style: Ty.ui(context, 12, w: FontWeight.w600)),
                          ),
                        ]),
                      ),
                      _dateCol(context, tr(context, 'To'), range!.end, CrossAxisAlignment.end),
                    ]),
            ),
          ),
          if (k == ReqKind.leave) ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.info_outline_rounded, size: 16, color: C.ink4),
              const SizedBox(width: 6),
              Text(isAr(context) ? 'متاح لك 10.4 يوم من الإجازة السنوية' : 'You have 10.4 annual leave days available', style: Ty.ui(context, 12.5, color: C.ink4)),
            ]),
          ],
        ],
        const SizedBox(height: 18),
        _label(context, tr(context, 'Reason')),
        TextField(
          controller: note,
          minLines: 3,
          maxLines: 5,
          style: Ty.ui(context, 14.5),
          decoration: InputDecoration(
            hintText: tr(context, 'Add a note for your manager'),
            hintStyle: Ty.ui(context, 14.5, color: C.ink5),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.lineControl)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.ink, width: 1.4)),
          ),
        ),
        const SizedBox(height: 12),
        Press(
          onTap: () => setState(() => attached = !attached),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: attached ? C.okBg : C.fill2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: attached ? const Color(0xFFBFE3D2) : C.lineStrong),
            ),
            child: Row(children: [
              Icon(attached ? Icons.picture_as_pdf_rounded : Icons.attach_file_rounded, color: attached ? C.ok : C.ink3),
              const SizedBox(width: 10),
              Expanded(child: Text(attached ? 'document_scan.pdf · 1.2 MB' : tr(context, 'Attach a document'), style: Ty.ui(context, 14, w: FontWeight.w500, color: attached ? C.ok : C.ink2))),
              if (attached) const Icon(Icons.check_circle_rounded, color: C.ok, size: 20),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Text(tr(context, 'Sent to'), style: Ty.ui(context, 12.5, color: C.ink4)),
          const SizedBox(width: 8),
          AvatarStack([p(956), p(2026)], size: 26),
          const SizedBox(width: 8),
          Expanded(child: Text('${p(956).name.of(context)}, ${p(2026).name.of(context)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12.5, w: FontWeight.w600))),
        ]),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: sending
              ? Container(
                  key: const ValueKey('s'),
                  height: 52,
                  decoration: BoxDecoration(gradient: C.darkGradient, borderRadius: BorderRadius.circular(14)),
                  child: const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))),
                )
              : DarkButton(tr(context, 'Submit request'), key: const ValueKey('b'), icon: Icons.send_rounded, expand: true, height: 52, onTap: _submit),
        ),
      ]),
    );
  }

  Widget _label(BuildContext c, String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: Ty.ui(c, 13, w: FontWeight.w600, color: C.ink2)));

  Widget _dateCol(BuildContext c, String l, DateTime d, CrossAxisAlignment a) => Column(crossAxisAlignment: a, children: [
        Text(l, style: Ty.ui(c, 12, color: C.ink4)),
        Text(Fmt.dayMon(c, d), style: Ty.num(24)),
        Text(Fmt.dayName(c, d), style: Ty.ui(c, 12, color: C.ink4)),
      ]);
}
