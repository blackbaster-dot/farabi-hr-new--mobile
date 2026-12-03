import 'package:flutter/material.dart';
import 'i18n.dart';
import 'theme.dart';

enum ReqStatus { pending, approved, rejected, draft, waiting }

enum ReqKind { leave, letter, asset, excuse, medical, punch, resignation }

class Person {
  final int id;
  final L name;
  final L role;
  final L city;
  final L dept;
  final bool female;
  final int seed;
  final String work; // Fulltime / Part-time / Remote
  final String place; // Onsite / Remote
  final String phone;
  const Person(this.id, this.name, this.role, this.city, this.dept, this.female, this.seed,
      {this.work = 'Fulltime', this.place = 'Onsite', this.phone = '+966 55 000 0000'});
}

class Req {
  final String ref;
  final ReqKind kind;
  final L sub;
  ReqStatus status;
  final DateTime at;
  final Person by;
  final DateTime? from;
  final DateTime? to;
  final L reason;
  final List<Person> approvers;
  Req(this.ref, this.kind, this.sub, this.status, this.at, this.by,
      {this.from, this.to, this.reason = const L('', ''), this.approvers = const []});
}

class Comment {
  final Person by;
  final String text;
  final DateTime at;
  Comment(this.by, this.text, this.at);
}

class Announcement {
  final int id;
  final bool critical;
  final L title;
  final L body;
  final DateTime at;
  int likes;
  Announcement(this.id, this.critical, this.title, this.body, this.at, this.likes);
}

class Punch {
  final String kind; // Check in, Break out, Break in, Check out
  final L place;
  final int h, m;
  const Punch(this.kind, this.place, this.h, this.m);
}

class DayLog {
  final DateTime day;
  final int? inH, inM, outH, outM;
  final String state; // present, leave, absent, weekend, missing
  final List<Punch> punches;
  const DayLog(this.day, this.state, {this.inH, this.inM, this.outH, this.outM, this.punches = const []});
  Duration? get total => (inH == null || outH == null) ? null : Duration(minutes: (outH! * 60 + outM!) - (inH! * 60 + inM!));
}

// ---------------------------------------------------------------- people
const me = Person(2048, L('Ozeer Ahmed Saddiqi', 'عذير أحمد صديقي'), L('Product Designer', 'مصمم منتجات'), L('Riyadh', 'الرياض'),
    L('Design', 'التصميم'), false, 9, phone: '+966 55 542 1471');

const people = <Person>[
  Person(956, L('Daad Abdul Rehman', 'ضاد عبدالرحمن'), L('HR Manager', 'مدير الموارد البشرية'), L('Riyadh', 'الرياض'), L('HR', 'الموارد البشرية'), false, 4, phone: '+966 50 520 6577'),
  Person(2026, L('Halima Mobarak', 'حليمة مبارك'), L('IT Head Manager', 'مديرة تقنية المعلومات'), L('Jeddah', 'جدة'), L('IT', 'تقنية المعلومات'), true, 3, phone: '+966 56 239 1004'),
  Person(1044, L('Ali Mohamed Saied', 'علي محمد سعيد'), L('Accounts Manager', 'مدير الحسابات'), L('Riyadh', 'الرياض'), L('Accounts', 'الحسابات'), false, 10, phone: '+966 56 465 9910'),
  Person(1101, L('Ahmed Al-Fahmi', 'أحمد الفهمي'), L('Software Engineer', 'مهندس برمجيات'), L('Riyadh', 'الرياض'), L('IT', 'تقنية المعلومات'), false, 7, phone: '+966 55 123 8804'),
  Person(1102, L('Aisha Al-Harbi', 'عائشة الحربي'), L('HR Specialist', 'أخصائية موارد بشرية'), L('Jeddah', 'جدة'), L('HR', 'الموارد البشرية'), true, 6, work: 'Remote', phone: '+966 50 331 8276'),
  Person(1103, L('Amal Al-Shehri', 'أمل الشهري'), L('Marketing Executive', 'تنفيذية تسويق'), L('Riyadh', 'الرياض'), L('Marketing', 'التسويق'), true, 8, work: 'Part-time', phone: '+966 53 220 4718'),
  Person(1104, L('Abdullah Al-Mutairi', 'عبدالله المطيري'), L('HR Supervisor', 'مشرف موارد بشرية'), L('Dammam', 'الدمام'), L('HR', 'الموارد البشرية'), false, 2, phone: '+966 55 290 6473'),
  Person(1105, L('Badr Al-Qahtani', 'بدر القحطاني'), L('Biomedical Engineer', 'مهندس طبي حيوي'), L('Riyadh', 'الرياض'), L('Technical Services', 'الخدمات الفنية'), false, 12, work: 'Remote', phone: '+966 56 144 7029'),
  Person(1106, L('Bushra Al-Rashid', 'بشرى الراشد'), L('Software Engineer', 'مهندسة برمجيات'), L('Riyadh', 'الرياض'), L('IT', 'تقنية المعلومات'), true, 5, work: 'Part-time', phone: '+966 54 718 3320'),
  Person(1107, L('Faisal Al-Juhani', 'فيصل الجهني'), L('Payroll Officer', 'مسؤول رواتب'), L('Riyadh', 'الرياض'), L('Accounts', 'الحسابات'), false, 11, phone: '+966 55 883 0164'),
  Person(1108, L('Huda Al-Zahrani', 'هدى الزهراني'), L('Nurse', 'ممرضة'), L('Jeddah', 'جدة'), L('Patient Services', 'خدمات المرضى'), true, 1, phone: '+966 50 569 1832'),
  Person(1109, L('Khaled Alotaibi', 'خالد العتيبي'), L('HR Operations Specialist', 'أخصائي عمليات الموارد البشرية'), L('Riyadh', 'الرياض'), L('HR', 'الموارد البشرية'), false, 5, phone: '+966 56 632 0914'),
  Person(1110, L('Layla Khalil', 'ليلى خليل'), L('Recruiter', 'مسؤولة توظيف'), L('Dammam', 'الدمام'), L('HR', 'الموارد البشرية'), true, 9, work: 'Remote', phone: '+966 53 881 7265'),
  Person(1111, L('Mona Al-Ghamdi', 'منى الغامدي'), L('Senior Payroll Accountant', 'محاسبة رواتب أولى'), L('Riyadh', 'الرياض'), L('Accounts', 'الحسابات'), true, 2, phone: '+966 50 412 8933'),
  Person(1112, L('Noura Al-Zahrani', 'نورة الزهراني'), L('Patient Coordinator', 'منسقة مرضى'), L('Jeddah', 'جدة'), L('Patient Services', 'خدمات المرضى'), true, 4, phone: '+966 50 776 4210'),
  Person(1113, L('Omar Al-Harbi', 'عمر الحربي'), L('Facilities Supervisor', 'مشرف المرافق'), L('Dammam', 'الدمام'), L('Facilities', 'المرافق'), false, 8, phone: '+966 55 123 8804'),
  Person(1114, L('Reem Al-Mutawa', 'ريم المطوع'), L('Clinical Quality Officer', 'مسؤولة الجودة السريرية'), L('Riyadh', 'الرياض'), L('Clinical Quality', 'الجودة السريرية'), true, 6, phone: '+966 56 239 1004'),
  Person(1115, L('Saeed Al-Mutairi', 'سعيد المطيري'), L('Technical Services Consultant', 'مستشار الخدمات الفنية'), L('Riyadh', 'الرياض'), L('Technical Services', 'الخدمات الفنية'), false, 3, phone: '+966 55 542 1471'),
  Person(1116, L('Tariq Haddad', 'طارق حداد'), L('IT Support Engineer', 'مهندس دعم فني'), L('Jeddah', 'جدة'), L('IT', 'تقنية المعلومات'), false, 7, work: 'Part-time', phone: '+966 56 901 2547'),
  Person(1117, L('Yousef Saeed', 'يوسف سعيد'), L('General Accountant', 'محاسب عام'), L('Riyadh', 'الرياض'), L('Accounts', 'الحسابات'), false, 10, phone: '+966 55 883 0164'),
];

Person p(int id) => people.firstWhere((x) => x.id == id);

final offToday = <Person>[p(1102), p(1105), p(1108), p(1116), p(1110)];

// ---------------------------------------------------------------- requests
final _d = DateTime(2026, 12, 3);

List<Req> seedMine() => [
      Req('LV-2026-0851', ReqKind.leave, const L('Marriage', 'زواج'), ReqStatus.pending, _d.subtract(const Duration(days: 1, hours: 6)), me,
          from: DateTime(2026, 12, 24), to: DateTime(2027, 1, 3),
          reason: const L('Getting married on the 26th. Back on the 4th of January.', 'زواجي يوم 26. سأعود يوم 4 يناير.'),
          approvers: [p(956), p(2026), p(1044)]),
      Req('LT-2026-0412', ReqKind.letter, const L('Car purchase', 'شراء سيارة'), ReqStatus.pending, _d.subtract(const Duration(days: 2, hours: 3)), me,
          reason: const L('Salary letter for the bank, addressed to Al Rajhi Bank.', 'خطاب تعريف بالراتب موجّه إلى مصرف الراجحي.'), approvers: [p(956)]),
      Req('AS-2026-0133', ReqKind.asset, const L('Camera', 'كاميرا'), ReqStatus.approved, _d.subtract(const Duration(days: 6)), me,
          reason: const L('Mirrorless camera for the clinic photo shoot.', 'كاميرا للتصوير في العيادة.'), approvers: [p(956), p(2026)]),
      Req('LV-2026-0790', ReqKind.leave, const L('Sick', 'مرضية'), ReqStatus.rejected, _d.subtract(const Duration(days: 12)), me,
          from: DateTime(2026, 11, 20), to: DateTime(2026, 11, 21), reason: const L('Flu, doctor note attached.', 'إنفلونزا مع تقرير طبي.'), approvers: [p(956)]),
      Req('EX-2026-0302', ReqKind.excuse, const L('Partial day', 'جزء من اليوم'), ReqStatus.approved, _d.subtract(const Duration(days: 15)), me,
          reason: const L('School meeting, 2 to 4 PM.', 'اجتماع مدرسي من 2 إلى 4 مساءً.'), approvers: [p(956)]),
    ];

List<Req> seedApprovals() => [
      Req('LT-2026-0418', ReqKind.letter, const L('Car purchase', 'شراء سيارة'), ReqStatus.pending, _d.subtract(const Duration(hours: 3)), p(956),
          reason: const L('Salary certificate for a car loan.', 'شهادة راتب لقرض سيارة.'), approvers: [me, p(1044)]),
      Req('LV-2026-0860', ReqKind.leave, const L('Marriage', 'زواج'), ReqStatus.pending, _d.subtract(const Duration(hours: 9)), p(2026),
          from: DateTime(2026, 12, 14), to: DateTime(2026, 12, 21), reason: const L('Wedding week.', 'أسبوع الزفاف.'), approvers: [me, p(956)]),
      Req('LV-2026-0862', ReqKind.leave, const L('Sick', 'مرضية'), ReqStatus.pending, _d.subtract(const Duration(days: 1)), p(1044),
          from: DateTime(2026, 12, 2), to: DateTime(2026, 12, 3), reason: const L('Fever since Monday night.', 'حمى منذ ليلة الإثنين.'), approvers: [me]),
      Req('PC-2026-0211', ReqKind.punch, const L('Missed check-out', 'نسيان بصمة الخروج'), ReqStatus.pending, _d.subtract(const Duration(days: 1, hours: 4)), p(1104),
          reason: const L('Device at the west exit was offline.', 'جهاز البصمة عند المخرج الغربي كان متوقفًا.'), approvers: [me, p(956)]),
    ];

List<Req> seedTeam() => [
      Req('PC-2026-0207', ReqKind.punch, const L('Missed check-in', 'نسيان بصمة الدخول'), ReqStatus.pending, _d.subtract(const Duration(days: 1)), p(956),
          approvers: [p(1115), p(1109), p(2026)]),
      Req('AS-2026-0140', ReqKind.asset, const L('Camera', 'كاميرا'), ReqStatus.pending, _d.subtract(const Duration(days: 1, hours: 2)), p(2026),
          approvers: [p(1115), p(1109), p(1102)]),
      Req('MD-2026-0098', ReqKind.medical, const L('Dental', 'أسنان'), ReqStatus.approved, _d.subtract(const Duration(days: 2)), p(1044),
          approvers: [p(1115), p(1109), p(2026)]),
      Req('LV-2026-0855', ReqKind.leave, const L('Sick', 'مرضية'), ReqStatus.pending, _d.subtract(const Duration(days: 2, hours: 5)), p(1103),
          approvers: [p(1115), p(1109), p(1102)]),
      Req('LV-2026-0849', ReqKind.leave, const L('Annual', 'سنوية'), ReqStatus.approved, _d.subtract(const Duration(days: 3)), p(1106),
          approvers: [p(1115), p(1109)]),
    ];

final announcements = <Announcement>[
  Announcement(1, true, const L('Winter working hours start on 1 December', 'ساعات العمل الشتوية تبدأ في 1 ديسمبر'),
      const L('All branches move to 9:00 to 18:00. Clinics keep their evening shifts.', 'تنتقل جميع الفروع إلى الدوام من 9:00 حتى 18:00 مع بقاء الورديات المسائية للعيادات.'),
      DateTime(2026, 11, 28), 42),
  Announcement(2, false, const L('New employee wellness programme', 'برنامج جديد لصحة الموظفين'),
      const L('Free gym membership and quarterly health checks for every employee.', 'اشتراك مجاني في النادي الرياضي وفحوصات صحية كل ثلاثة أشهر لجميع الموظفين.'),
      DateTime(2026, 11, 24), 118),
  Announcement(3, false, const L('Medical insurance cards for 2027', 'بطاقات التأمين الطبي لعام 2027'),
      const L('New cards will be issued by 15 December at your branch HR desk.', 'ستصدر البطاقات الجديدة قبل 15 ديسمبر من مكتب الموارد البشرية في فرعك.'),
      DateTime(2026, 11, 20), 64),
];

// ---------------------------------------------------------------- attendance
const _office = L('Al-Faisaliah Tower, Al-Olaya, Riyadh', 'برج الفيصلية، العليا، الرياض');
const officeName = _office;

List<Punch> _punches(int ih, int im, int oh, int om) => [
      Punch('Check in', const L('Main entrance · Terminal 1', 'المدخل الرئيسي · البوابة 1'), ih, im),
      const Punch('Break out', L('Cafeteria · Level 2', 'الكافتيريا · الطابق 2'), 13, 2),
      const Punch('Break in', L('Cafeteria · Level 2', 'الكافتيريا · الطابق 2'), 13, 38),
      Punch('Check out', const L('West exit · Ground floor', 'المخرج الغربي · الطابق الأرضي'), oh, om),
    ];

DayLog logFor(DateTime d) {
  final wd = d.weekday;
  if (wd == DateTime.friday || wd == DateTime.saturday) return DayLog(d, 'weekend');
  final k = (d.day * 7 + d.month * 3) % 23;
  if (k == 3) return DayLog(d, 'leave');
  if (k == 11) return DayLog(d, 'absent');
  if (k == 7) return DayLog(d, 'missing', inH: 9, inM: 12, punches: [_punches(9, 12, 18, 0).first]);
  final ih = 8 + (k % 3 == 0 ? 0 : 1), im = (k * 13) % 50, oh = 17 + (k % 2), om = (k * 17) % 55;
  return DayLog(d, 'present', inH: ih, inM: im, outH: oh, outM: om, punches: _punches(ih, im, oh, om));
}

// ---------------------------------------------------------------- labels & colours
L kindLabel(ReqKind k) {
  switch (k) {
    case ReqKind.leave:
      return const L('Leave request', 'طلب إجازة');
    case ReqKind.letter:
      return const L('Letter request', 'طلب خطاب');
    case ReqKind.asset:
      return const L('Asset request', 'طلب عهدة');
    case ReqKind.excuse:
      return const L('Excuse request', 'طلب استئذان');
    case ReqKind.medical:
      return const L('Medical & dental', 'طبي وأسنان');
    case ReqKind.punch:
      return const L('Punch correction', 'تصحيح بصمة');
    case ReqKind.resignation:
      return const L('Resignation', 'استقالة');
  }
}

IconData kindIcon(ReqKind k) {
  switch (k) {
    case ReqKind.leave:
      return Icons.beach_access_outlined;
    case ReqKind.letter:
      return Icons.description_outlined;
    case ReqKind.asset:
      return Icons.devices_other_outlined;
    case ReqKind.excuse:
      return Icons.schedule_outlined;
    case ReqKind.medical:
      return Icons.medical_services_outlined;
    case ReqKind.punch:
      return Icons.fingerprint;
    case ReqKind.resignation:
      return Icons.logout_rounded;
  }
}

Color kindColor(ReqKind k) {
  switch (k) {
    case ReqKind.leave:
      return C.blue;
    case ReqKind.letter:
      return C.violet;
    case ReqKind.asset:
      return C.teal;
    case ReqKind.excuse:
      return C.orange;
    case ReqKind.medical:
      return C.okDot;
    case ReqKind.punch:
      return C.amber;
    case ReqKind.resignation:
      return C.badFill;
  }
}

String statusKey(ReqStatus s) {
  switch (s) {
    case ReqStatus.pending:
      return 'Pending';
    case ReqStatus.approved:
      return 'Approved';
    case ReqStatus.rejected:
      return 'Rejected';
    case ReqStatus.draft:
      return 'Draft';
    case ReqStatus.waiting:
      return 'Waiting';
  }
}

List<Color> statusColors(ReqStatus s) {
  // [background, foreground, dot]
  switch (s) {
    case ReqStatus.pending:
      return const [C.warnBg, C.warn, C.amber];
    case ReqStatus.approved:
      return const [C.okBg, C.ok, C.okDot];
    case ReqStatus.rejected:
      return const [C.badBg, C.bad, C.badFill];
    case ReqStatus.draft:
    case ReqStatus.waiting:
      return const [C.fill, C.ink3, C.ink5];
  }
}

// ---------------------------------------------------------------- app state
class AppState extends ChangeNotifier {
  Locale locale = const Locale('en');
  bool clockedIn = true;
  DateTime clockedAt = DateTime.now().subtract(const Duration(hours: 4, minutes: 32));
  Duration? lastShift;
  final mine = seedMine();
  final approvals = seedApprovals();
  final team = seedTeam();
  final Set<int> liked = {};
  final Set<int> read = {};
  bool notifications = true;
  final Map<String, List<Comment>> comments = {
    'LV-2026-0851': [
      Comment(p(1115), 'Congratulations! Please hand over the Q1 report before you go.', DateTime(2026, 12, 2, 17, 16)),
      Comment(p(2026), 'Approved on my side once Daad signs off.', DateTime(2026, 12, 2, 18, 2)),
    ],
  };

  void setLocale(String code) {
    locale = Locale(code);
    notifyListeners();
  }

  void toggleClock() {
    if (clockedIn) {
      lastShift = DateTime.now().difference(clockedAt);
      clockedIn = false;
    } else {
      clockedIn = true;
      clockedAt = DateTime.now();
    }
    notifyListeners();
  }

  int decide(Req r, bool accept) {
    final i = approvals.indexOf(r);
    if (i >= 0) approvals.removeAt(i);
    r.status = accept ? ReqStatus.approved : ReqStatus.rejected;
    notifyListeners();
    return i;
  }

  void undo(Req r, int index) {
    r.status = ReqStatus.pending;
    final at = index < 0 ? 0 : (index > approvals.length ? approvals.length : index);
    approvals.insert(at, r);
    notifyListeners();
  }

  void addRequest(Req r) {
    mine.insert(0, r);
    notifyListeners();
  }

  void cancel(Req r) {
    mine.remove(r);
    notifyListeners();
  }

  void like(Announcement a) {
    if (liked.remove(a.id)) {
      a.likes--;
    } else {
      liked.add(a.id);
      a.likes++;
    }
    notifyListeners();
  }

  void markRead(Announcement a) {
    read.add(a.id);
    notifyListeners();
  }

  void addComment(String ref, String text) {
    comments.putIfAbsent(ref, () => []).add(Comment(me, text, DateTime.now()));
    notifyListeners();
  }

  void setNotifications(bool v) {
    notifications = v;
    notifyListeners();
  }

  void touch() => notifyListeners();
}

class App extends InheritedNotifier<AppState> {
  const App({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<App>()!.notifier!;
  static AppState read(BuildContext c) => c.getInheritedWidgetOfExactType<App>()!.notifier!;
}
