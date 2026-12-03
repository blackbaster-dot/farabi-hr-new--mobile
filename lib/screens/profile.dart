import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../i18n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart' show LeaveBalanceCard;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final st = App.of(context);
    final hr = [
      (Icons.badge_outlined, 'General information'),
      (Icons.apartment_outlined, 'Staffing'),
      (Icons.payments_outlined, 'Salary & financial'),
      (Icons.history_edu_outlined, 'Contract'),
      (Icons.fingerprint, 'Attendance & punch logs'),
      (Icons.folder_open_outlined, 'Documents'),
      (Icons.beach_access_outlined, 'My leaves'),
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 130),
        children: [
          PageTitle(tr(context, 'Profile')),
          Reveal(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), border: Border.all(color: C.lineCard), boxShadow: C.soft),
                child: Stack(children: [
                  PositionedDirectional(top: -60, end: -60, child: CustomPaint(size: const Size(220, 220), painter: _Arcs())),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Stack(clipBehavior: Clip.none, children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: C.ink.withOpacity(.16), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -6)]),
                            child: ClipRRect(borderRadius: BorderRadius.circular(27), child: Avatar(me, size: 84)),
                          ),
                          PositionedDirectional(
                            bottom: -4,
                            end: -4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.verified_rounded, color: C.teal, size: 22),
                            ),
                          ),
                        ]),
                        const Spacer(),
                        Tag(tr(context, 'Active'), fg: C.ok, bg: C.okBg, icon: Icons.circle),
                      ]),
                      const SizedBox(height: 16),
                      Text(me.name.of(context), style: Ty.head(context, 30)),
                      const SizedBox(height: 4),
                      Text(isAr(context) ? 'مصمم منتجات · مصمم واجهات' : 'Product Designer · UX/UI Designer', style: Ty.ui(context, 14, color: C.ink3)),
                      const SizedBox(height: 12),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        Tag(tr(context, 'Fulltime'), icon: Icons.schedule_rounded, bg: Colors.white, border: C.lineControl),
                        Tag(tr(context, 'Onsite'), icon: Icons.business_center_outlined, bg: Colors.white, border: C.lineControl),
                        Tag('#2048', icon: Icons.tag_rounded, bg: Colors.white, border: C.lineControl),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          Reveal(
            index: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: CreamCard(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: IntrinsicHeight(
                  child: Row(children: [
                    _miniStat(context, Icons.apartment_outlined, me.dept.of(context), tr(context, 'Department')),
                    Container(width: 1, color: C.lineDivider),
                    _miniStat(context, Icons.location_on_outlined, me.city.of(context), tr(context, 'Branch')),
                    Container(width: 1, color: C.lineDivider),
                    _miniStat(context, Icons.event_outlined, '2025', tr(context, 'Joined')),
                  ]),
                ),
              ),
            ),
          ),
          Reveal(index: 2, child: SectionHead(tr(context, 'HR information'))),
          Reveal(
            index: 3,
            child: _Group(children: [
              for (final it in hr)
                _Row(icon: it.$1, label: tr(context, it.$2), onTap: () => _openInfo(context, it.$2, it.$1)),
            ]),
          ),
          Reveal(index: 4, child: SectionHead(tr(context, 'Settings'))),
          Reveal(
            index: 5,
            child: _Group(children: [
              _Row(
                icon: Icons.translate_rounded,
                label: tr(context, 'Language'),
                trailing: SizedBox(
                  width: 150,
                  child: Segmented(labels: const ['English', 'عربي'], index: isAr(context) ? 1 : 0, dark: true, onChanged: (i) => st.setLocale(i == 1 ? 'ar' : 'en')),
                ),
              ),
              _Row(
                icon: Icons.notifications_none_rounded,
                label: tr(context, 'Notifications'),
                trailing: Switch.adaptive(value: st.notifications, activeColor: C.ok, onChanged: (v) {
                  HapticFeedback.selectionClick();
                  st.setNotifications(v);
                }),
              ),
              _Row(icon: Icons.lock_outline_rounded, label: tr(context, 'Change password'), onTap: () => _password(context)),
              _Row(
                icon: Icons.logout_rounded,
                label: tr(context, 'Log out'),
                danger: true,
                onTap: () async {
                  final ok = await confirmDialog(context, title: tr(context, 'Log out of Farabi HR?'), body: tr(context, 'You can sign back in any time.'), yes: tr(context, 'Log out'), danger: true);
                  if (ok && context.mounted) toast(context, tr(context, 'Signed out (demo)'), icon: Icons.logout_rounded);
                },
              ),
            ]),
          ),
          const SizedBox(height: 18),
          Center(child: Text('Farabi HR · 2.0 Cream', style: Ty.ui(context, 12, color: C.ink5))),
        ],
      ),
    );
  }

  Widget _miniStat(BuildContext c, IconData i, String v, String k) => Expanded(
        child: Column(children: [
          Icon(i, size: 20, color: C.bad),
          const SizedBox(height: 6),
          Text(v, style: Ty.ui(c, 15, w: FontWeight.w600)),
          Text(k, style: Ty.ui(c, 12, color: C.ink4)),
        ]),
      );

  void _password(BuildContext context) {
    showCreamSheet(context, builder: (ctx) {
      Widget field(String h) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              obscureText: true,
              style: Ty.ui(ctx, 15),
              decoration: InputDecoration(
                hintText: h,
                hintStyle: Ty.ui(ctx, 15, color: C.ink5),
                prefixIcon: const Icon(Icons.lock_outline_rounded, color: C.ink4),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.lineControl)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.ink, width: 1.4)),
              ),
            ),
          );
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(ctx, 'Change password'), style: Ty.head(ctx, 28)),
          const SizedBox(height: 4),
          Text(tr(ctx, 'At least 8 characters with a number'), style: Ty.ui(ctx, 13.5, color: C.ink4)),
          const SizedBox(height: 16),
          field(tr(ctx, 'Current password')),
          field(tr(ctx, 'New password')),
          const SizedBox(height: 6),
          DarkButton(tr(ctx, 'Update password'), expand: true, height: 52, onTap: () {
            Navigator.pop(ctx);
            toast(context, tr(context, 'Password updated'), icon: Icons.lock_rounded);
          }),
        ]),
      );
    });
  }

  void _openInfo(BuildContext context, String key, IconData icon) {
    Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => _InfoPage(keyName: key, icon: icon),
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(opacity: c, child: SlideTransition(position: Tween(begin: const Offset(.08, 0), end: Offset.zero).animate(c), child: child));
      },
    ));
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: C.lineCard), boxShadow: C.soft),
          child: Column(children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1) Container(height: 1, margin: const EdgeInsetsDirectional.only(start: 60, end: 16), color: C.lineRow),
            ],
          ]),
        ),
      );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  const _Row({required this.icon, required this.label, this.onTap, this.trailing, this.danger = false});
  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        IconChip(icon, size: 36, radius: 12, color: danger ? C.bad : C.ink2, bg: danger ? C.badBg : C.fill),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: Ty.ui(context, 15, w: FontWeight.w500, color: danger ? C.bad : C.ink))),
        trailing ?? Chev(color: danger ? C.bad : C.ink5),
      ]),
    );
    return onTap == null ? body : Press(onTap: onTap, scale: .985, child: body);
  }
}

class _Arcs extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final cols = [const Color(0xFFFBEDEA), const Color(0xFFF8F1EC), const Color(0xFFF4F2EE)];
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(c, s.width / 2 - i * 28, Paint()..color = cols[i]);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _InfoPage extends StatelessWidget {
  final String keyName;
  final IconData icon;
  const _InfoPage({required this.keyName, required this.icon});

  List<(String, String)> _rows(BuildContext c) {
    final ar = isAr(c);
    switch (keyName) {
      case 'General information':
        return [
          (ar ? 'الاسم الكامل' : 'Full name', me.name.of(c)),
          (ar ? 'تاريخ الميلاد' : 'Date of birth', ar ? '14 يونيو 1992' : '14 Jun 1992'),
          (ar ? 'الجنسية' : 'Nationality', ar ? 'باكستاني' : 'Pakistani'),
          (ar ? 'الحالة الاجتماعية' : 'Marital status', ar ? 'متزوج' : 'Married'),
          (ar ? 'البريد الإلكتروني' : 'Email', 'ozeer.92@yahoo.com'),
          (ar ? 'الهاتف' : 'Phone', me.phone),
        ];
      case 'Staffing':
        return [
          (ar ? 'القسم' : 'Department', me.dept.of(c)),
          (ar ? 'المسمى الوظيفي' : 'Job title', me.role.of(c)),
          (ar ? 'المدير المباشر' : 'Line manager', p(956).name.of(c)),
          (ar ? 'الفرع' : 'Branch', me.city.of(c)),
          (ar ? 'نوع الدوام' : 'Work type', tr(c, 'Fulltime')),
        ];
      case 'Salary & financial':
        return [
          (ar ? 'الراتب الأساسي' : 'Basic salary', 'SAR 14,500'),
          (ar ? 'بدل السكن' : 'Housing allowance', 'SAR 3,625'),
          (ar ? 'بدل النقل' : 'Transport allowance', 'SAR 1,450'),
          (ar ? 'البنك' : 'Bank', ar ? 'مصرف الراجحي' : 'Al Rajhi Bank'),
          ('IBAN', 'SA03 8000 •••• •••• 6519'),
        ];
      case 'Contract':
        return [
          (ar ? 'نوع العقد' : 'Contract type', ar ? 'محدد المدة' : 'Fixed term'),
          (ar ? 'تاريخ البداية' : 'Start date', ar ? '2 فبراير 2025' : '2 Feb 2025'),
          (ar ? 'تاريخ الانتهاء' : 'End date', ar ? '1 فبراير 2027' : '1 Feb 2027'),
          (ar ? 'فترة التجربة' : 'Probation', ar ? 'مكتملة' : 'Completed'),
        ];
      case 'Documents':
        return [
          (ar ? 'الإقامة' : 'Iqama', ar ? 'سارية حتى 9 فبراير 2028' : 'Valid until 9 Feb 2028'),
          (ar ? 'جواز السفر' : 'Passport', ar ? 'ساري حتى 2031' : 'Valid until 2031'),
          (ar ? 'بطاقة التأمين' : 'Insurance card', ar ? 'تُجدد في ديسمبر' : 'Renews in December'),
        ];
      default:
        return [
          (ar ? 'هذا الشهر' : 'This month', ar ? '21 من 24 يوم حضور' : '21 of 24 days present'),
          (ar ? 'متوسط الدخول' : 'Average check-in', '08:54'),
          (ar ? 'متوسط الساعات' : 'Average hours', '8h 41m'),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.canvas,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Row(children: [
              RoundIcon(Directionality.of(context) == TextDirection.rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              IconChip(icon, size: 42),
              const SizedBox(width: 12),
              Expanded(child: Text(tr(context, keyName), style: Ty.head(context, 26))),
            ]),
            const SizedBox(height: 18),
            if (keyName == 'My leaves') ...[
              const Reveal(child: LeaveBalanceCard()),
              const SizedBox(height: 12),
            ],
            Reveal(
              index: 1,
              child: CreamCard(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Column(children: [
                  for (final r in _rows(context))
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(border: r == _rows(context).first ? null : const Border(top: BorderSide(color: C.lineRow))),
                      child: Row(children: [
                        Text(r.$1, style: Ty.ui(context, 13.5, color: C.ink4)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(r.$2, textAlign: TextAlign.end, style: Ty.ui(context, 14, w: FontWeight.w600))),
                      ]),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
