import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});
  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final _q = TextEditingController();
  String sort = 'Name';

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  String _groupOf(BuildContext c, Person p) {
    switch (sort) {
      case 'Department':
        return p.dept.of(c);
      case 'City':
        return p.city.of(c);
      default:
        return p.name.of(c).characters.first.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.text.trim().toLowerCase();
    final list = people.where((p) {
      if (q.isEmpty) return true;
      return '${p.name.en} ${p.name.ar} ${p.role.en} ${p.role.ar} ${p.city.en} ${p.city.ar} ${p.dept.en}'.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) {
        final g = _groupOf(context, a).compareTo(_groupOf(context, b));
        return g != 0 ? g : a.name.of(context).compareTo(b.name.of(context));
      });
    final rows = <Widget>[];
    String? last;
    int idx = 0;
    for (final p in list) {
      final g = _groupOf(context, p);
      if (g != last) {
        last = g;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Row(children: [
            Text(g, style: Ty.ui(context, 13, w: FontWeight.w700, color: C.ink2)),
            const SizedBox(width: 10),
            Expanded(child: Container(height: 1, color: C.lineCard)),
          ]),
        ));
      }
      rows.add(Reveal(key: ValueKey('p${p.id}-$sort'), index: idx++ % 10, child: Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: _PersonTile(p))));
    }
    return SafeArea(
      bottom: false,
      child: Stack(children: [
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: PageTitle(tr(context, 'People'), sub: isAr(context) ? '1,472 موظفًا في 3 فروع' : '1,472 people across 3 branches')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  style: Ty.ui(context, 15),
                  decoration: InputDecoration(
                    hintText: tr(context, 'Search people'),
                    hintStyle: Ty.ui(context, 15, color: C.ink5),
                    prefixIcon: const Icon(Icons.search_rounded, color: C.ink4),
                    suffixIcon: _q.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, color: C.ink4),
                            onPressed: () => setState(() => _q.clear()),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: C.lineControl)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: C.ink, width: 1.4)),
                  ),
                ),
              ),
            ),
            if (q.isEmpty)
              SliverToBoxAdapter(
                child: Reveal(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: CreamCard(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(tr(context, 'Off today'), style: Ty.ui(context, 14.5, w: FontWeight.w600)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                            decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(8)),
                            child: Text('${offToday.length}', style: Ty.ui(context, 12, w: FontWeight.w600, color: C.ink3)),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 96,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: offToday.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 14),
                            itemBuilder: (context, i) {
                              final p = offToday[i];
                              final c = [C.blue, C.badFill, C.teal, C.violet, C.orange][i % 5];
                              final lbl = isAr(context) ? ['سنوية', 'مرضية', 'عن بُعد', 'تدريب', 'سنوية'][i % 5] : ['Annual', 'Sick', 'Remote', 'Training', 'Annual'][i % 5];
                              return Press(
                                onTap: () => showPerson(context, p),
                                child: SizedBox(
                                  width: 64,
                                  child: Column(children: [
                                    Container(
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c, width: 2)),
                                      child: Avatar(p, size: 50),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(p.name.of(context).split(' ').first, maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 12.5, w: FontWeight.w600)),
                                    Text(lbl, style: Ty.ui(context, 11, color: c, w: FontWeight.w600)),
                                  ]),
                                ),
                              );
                            },
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            if (list.isEmpty) SliverToBoxAdapter(child: EmptyState(tr(context, 'Nobody matches'), '', icon: Icons.person_search_outlined)),
            SliverList(delegate: SliverChildListDelegate(rows)),
            const SliverToBoxAdapter(child: SizedBox(height: 130)),
          ],
        ),
        PositionedDirectional(
          end: 18,
          bottom: 104,
          child: Press(
            onTap: () => _sortSheet(context),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(gradient: C.darkGradient, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: C.ink.withOpacity(.35), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -6)]),
              child: const Icon(Icons.sort_rounded, color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }

  void _sortSheet(BuildContext context) {
    showCreamSheet(context, builder: (ctx) {
      final opts = [('Name', Icons.sort_by_alpha_rounded), ('Department', Icons.apartment_outlined), ('City', Icons.location_city_outlined)];
      return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), children: [
        Text(tr(ctx, 'Sort by'), style: Ty.head(ctx, 28)),
        const SizedBox(height: 14),
        for (final o in opts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Press(
              onTap: () {
                setState(() => sort = o.$1);
                Navigator.pop(ctx);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: sort == o.$1 ? C.ink : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: sort == o.$1 ? C.ink : C.lineCard)),
                child: Row(children: [
                  Icon(o.$2, color: sort == o.$1 ? Colors.white : C.ink3),
                  const SizedBox(width: 12),
                  Expanded(child: Text(tr(ctx, o.$1), style: Ty.ui(ctx, 15, w: FontWeight.w600, color: sort == o.$1 ? Colors.white : C.ink))),
                  if (sort == o.$1) const Icon(Icons.check_rounded, color: Colors.white),
                ]),
              ),
            ),
          ),
      ]);
    });
  }
}

class _PersonTile extends StatelessWidget {
  final Person p;
  const _PersonTile(this.p);
  @override
  Widget build(BuildContext context) => CreamCard(
        padding: const EdgeInsets.all(14),
        onTap: () => showPerson(context, p),
        child: Row(children: [
          Avatar(p, size: 52),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name.of(context), style: Ty.ui(context, 15.5, w: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${p.role.of(context)} · ${p.city.of(context)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(context, 13, color: C.ink4)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Tag(tr(context, p.work), icon: Icons.schedule_rounded, bg: Colors.white, border: C.lineControl),
              Tag(tr(context, p.place), icon: Icons.business_center_outlined, bg: Colors.white, border: C.lineControl),
            ]),
          ])),
          const Chev(),
        ]),
      );
}

/// Employee profile sheet (Cream "employee sheet").
void showPerson(BuildContext context, Person p) {
  showCreamSheet(context, builder: (ctx) {
    final days = List.generate(22, (i) {
      final k = (p.seed * 31 + i * 17) % 23;
      return k == 4 ? 'l' : (k == 9 ? 'a' : 'p');
    });
    final present = days.where((d) => d == 'p').length;
    final leave = days.where((d) => d == 'l').length;
    final absent = days.where((d) => d == 'a').length;
    final yrs = (1 + (p.id * 37 % 90) / 10).toStringAsFixed(1);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: C.ink.withOpacity(.18), blurRadius: 18, offset: const Offset(0, 8), spreadRadius: -6)]),
            child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Avatar(p, size: 76)),
          ),
          const SizedBox(width: 16),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name.of(ctx), style: Ty.head(ctx, 26)),
            const SizedBox(height: 2),
            Text(p.role.of(ctx), style: Ty.ui(ctx, 13.5, color: C.ink3)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Tag(tr(ctx, 'Active'), fg: C.ok, bg: C.okBg),
              Tag(p.dept.of(ctx), bg: Colors.white, border: C.lineControl),
            ]),
          ])),
        ]),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _ActionBtn(Icons.call_outlined, tr(ctx, 'Call'), () => _copy(ctx, p.phone))),
          const SizedBox(width: 8),
          Expanded(child: _ActionBtn(Icons.mail_outline_rounded, tr(ctx, 'Email'), () => _copy(ctx, '${p.name.en.split(' ').first.toLowerCase()}@farabiclinics.com'))),
          const SizedBox(width: 8),
          Expanded(child: _ActionBtn(Icons.chat_bubble_outline_rounded, tr(ctx, 'Message'), () => _copy(ctx, p.phone))),
        ]),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.lineCard)),
          child: IntrinsicHeight(
            child: Row(children: [
              _stat(ctx, tr(ctx, 'Employee no.'), '${p.id}'),
              Container(width: 1, color: C.lineDivider),
              _stat(ctx, isAr(ctx) ? 'المدة' : 'With Farabi', isAr(ctx) ? '$yrs سنة' : '$yrs y'),
              Container(width: 1, color: C.lineDivider),
              _stat(ctx, tr(ctx, 'Attendance'), '${(present / 22 * 100).round()}%'),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: C.fill2, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.lineCard)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(tr(ctx, 'November attendance'), style: Ty.ui(ctx, 13, w: FontWeight.w600, color: C.ink2))),
              Text('22 ${tr(ctx, 'working days')}', style: Ty.ui(ctx, 12, color: C.ink5)),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              height: 30,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (int i = 0; i < days.length; i++)
                  Expanded(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 400 + i * 30),
                      curve: Curves.easeOutBack,
                      builder: (_, t, __) => Container(
                        height: (days[i] == 'p' ? 28 : 14) * t,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(color: days[i] == 'p' ? C.ok : (days[i] == 'l' ? C.amber : C.badFill), borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 14, children: [
              Legend(C.ok, '$present', tr(ctx, 'Present')),
              Legend(C.amber, '$leave', tr(ctx, 'On leave')),
              Legend(C.badFill, '$absent', tr(ctx, 'Absent')),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        _fact(ctx, Icons.apartment_outlined, tr(ctx, 'Department'), p.dept.of(ctx)),
        _fact(ctx, Icons.location_on_outlined, tr(ctx, 'City'), p.city.of(ctx)),
        _fact(ctx, Icons.call_outlined, isAr(ctx) ? 'الهاتف' : 'Phone', p.phone),
      ]),
    );
  });
}

void _copy(BuildContext c, String v) {
  Clipboard.setData(ClipboardData(text: v));
  HapticFeedback.lightImpact();
  toast(c, isAr(c) ? 'تم النسخ: $v' : 'Copied $v', icon: Icons.content_copy_rounded);
}

Widget _stat(BuildContext c, String k, String v) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k, maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(c, 11.5, color: C.ink4)),
          const SizedBox(height: 4),
          Text(v, style: Ty.num(22)),
        ]),
      ),
    );

Widget _fact(BuildContext c, IconData i, String k, String v) => Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.lineRow))),
      child: Row(children: [
        Icon(i, size: 18, color: C.ink4),
        const SizedBox(width: 10),
        Text(k, style: Ty.ui(c, 13.5, color: C.ink4)),
        const SizedBox(width: 12),
        Expanded(child: Text(v, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.ui(c, 13.5, w: FontWeight.w600))),
      ]),
    );

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionBtn(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: Container(
          height: 64,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: C.lineCard)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 20, color: C.ink),
            const SizedBox(height: 4),
            Text(label, style: Ty.ui(context, 12.5, w: FontWeight.w600)),
          ]),
        ),
      );
}
