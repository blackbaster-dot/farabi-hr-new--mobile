import 'package:flutter/widgets.dart';
import 'theme.dart';

/// A string in both languages.
class L {
  final String en;
  final String ar;
  const L(this.en, this.ar);
  String of(BuildContext c) => isAr(c) ? ar : en;
}

const Map<String, String> _ar = {
  // shell
  'Home': 'الرئيسية',
  'Requests': 'الطلبات',
  'Attendance': 'الحضور',
  'People': 'الموظفون',
  'Profile': 'حسابي',
  // home
  'Good morning': 'صباح الخير',
  'Good afternoon': 'مساء الخير',
  'Good evening': 'مساء الخير',
  'Clocked in': 'مسجّل الحضور',
  'Not clocked in': 'لم تسجّل الحضور',
  'of your 9h shift': 'من ورديتك البالغة 9 ساعات',
  'Hold to clock out': 'اضغط مطوّلًا لتسجيل الانصراف',
  'Hold to clock in': 'اضغط مطوّلًا لتسجيل الحضور',
  'Clocked in at': 'سُجّل الحضور الساعة',
  'You clocked out': 'سجّلت الانصراف',
  'Shift': 'الوردية',
  'Break': 'استراحة',
  'Quick actions': 'إجراءات سريعة',
  'See all': 'عرض الكل',
  'Punch correction': 'تصحيح البصمة',
  'Leave': 'إجازة',
  'Letter': 'خطاب',
  'Resignation': 'استقالة',
  'Asset': 'عهدة',
  'Excuse': 'استئذان',
  'New request': 'طلب جديد',
  'Leave balance': 'رصيد الإجازات',
  'Annual leave': 'الإجازة السنوية',
  'Entitled': 'المستحق',
  'Availed': 'المستخدم',
  'Available': 'المتاح',
  'Accruing': 'قيد الاستحقاق',
  'days': 'يوم',
  'Waiting for you': 'بانتظار موافقتك',
  'Accept': 'قبول',
  'Decline': 'رفض',
  'Accepted': 'تمت الموافقة',
  'Declined': 'تم الرفض',
  'Undo': 'تراجع',
  'All caught up': 'لا يوجد ما ينتظرك',
  'Nothing is waiting for your approval': 'لا توجد طلبات بانتظار موافقتك',
  'Announcements': 'الإعلانات',
  'Critical': 'هام جدًا',
  'Important': 'مهم',
  'Like': 'إعجاب',
  'Liked': 'أعجبني',
  'Mark as read': 'تحديد كمقروء',
  'Read': 'مقروء',
  'Published': 'نُشر في',
  // requests
  'My requests': 'طلباتي',
  'Team': 'الفريق',
  'Approvals': 'الموافقات',
  'Request type': 'نوع الطلب',
  'Status': 'الحالة',
  'Pending': 'قيد الانتظار',
  'Approved': 'تمت الموافقة',
  'Rejected': 'مرفوض',
  'Draft': 'مسودة',
  'Waiting': 'بانتظار الدور',
  'Request by': 'مقدم الطلب',
  'Other approvers': 'موافقون آخرون',
  'Swipe right to accept, left to decline': 'اسحب يمينًا للقبول ويسارًا للرفض',
  'Apply': 'تطبيق',
  'Clear': 'مسح',
  'Leave request': 'طلب إجازة',
  'Letter request': 'طلب خطاب',
  'Asset request': 'طلب عهدة',
  'Excuse request': 'طلب استئذان',
  'Medical & dental': 'طبي وأسنان',
  'Punch correction request': 'طلب تصحيح بصمة',
  'Resignation request': 'طلب استقالة',
  'No requests match these filters': 'لا توجد طلبات تطابق عوامل التصفية',
  // request detail
  'Request details': 'تفاصيل الطلب',
  'Approvers': 'الموافقون',
  'From': 'من',
  'To': 'إلى',
  'Request ID': 'رقم الطلب',
  'Balance': 'الرصيد',
  'Requested': 'المطلوب',
  'Remaining': 'المتبقي',
  'Attachments': 'المرفقات',
  'Verified': 'موثّق',
  'Extra information': 'معلومات إضافية',
  'Reason': 'السبب',
  'Flight ticket': 'تذكرة الطيران',
  'Not needed': 'غير مطلوبة',
  'Exit re-entry visa': 'تأشيرة خروج وعودة',
  'Cancel request': 'إلغاء الطلب',
  'Cancel this request?': 'إلغاء هذا الطلب؟',
  'Your approvers will be told it was withdrawn.': 'سيتم إبلاغ الموافقين بسحب الطلب.',
  'Keep it': 'الإبقاء عليه',
  'Request cancelled': 'تم إلغاء الطلب',
  'Comments': 'التعليقات',
  'Write a comment': 'اكتب تعليقًا',
  'Remind': 'تذكير',
  'Reminder sent': 'تم إرسال التذكير',
  'Current step': 'الخطوة الحالية',
  // new request
  'What do you need?': 'ماذا تحتاج؟',
  'Leave type': 'نوع الإجازة',
  'Annual': 'سنوية',
  'Sick': 'مرضية',
  'Marriage': 'زواج',
  'Hajj': 'حج',
  'Unpaid': 'بدون راتب',
  'Dates': 'التواريخ',
  'Pick dates': 'اختر التواريخ',
  'Add a note for your manager': 'أضف ملاحظة لمديرك',
  'Attach a document': 'إرفاق مستند',
  'Submit request': 'إرسال الطلب',
  'Request sent': 'تم إرسال الطلب',
  'Choose dates first': 'اختر التواريخ أولًا',
  'Sent to': 'يُرسل إلى',
  // attendance
  'Present': 'حاضر',
  'Leaves': 'إجازات',
  'Absent': 'غائب',
  'Records': 'السجلات',
  'Punch logs': 'سجل البصمات',
  'First in': 'أول دخول',
  'Last out': 'آخر خروج',
  'Total': 'الإجمالي',
  'Missing punch': 'بصمة ناقصة',
  'Fix': 'تصحيح',
  'Check in': 'تسجيل دخول',
  'Break out': 'خروج للاستراحة',
  'Break in': 'عودة من الاستراحة',
  'Check out': 'تسجيل خروج',
  'Today': 'اليوم',
  'Yesterday': 'أمس',
  'working days': 'أيام عمل',
  'On leave': 'في إجازة',
  'Weekend': 'عطلة',
  // users
  'Search people': 'ابحث عن موظف',
  'Off today': 'غائبون اليوم',
  'Fulltime': 'دوام كامل',
  'Part-time': 'دوام جزئي',
  'Remote': 'عن بُعد',
  'Onsite': 'في الموقع',
  'Sort by': 'الترتيب حسب',
  'Name': 'الاسم',
  'Department': 'القسم',
  'City': 'المدينة',
  'Call': 'اتصال',
  'Email': 'بريد',
  'Message': 'رسالة',
  'Employee no.': 'الرقم الوظيفي',
  'Joined': 'تاريخ الانضمام',
  'Nobody matches': 'لا يوجد تطابق',
  'November attendance': 'حضور نوفمبر',
  // profile
  'Active': 'نشط',
  'Branch': 'الفرع',
  'HR information': 'معلومات الموارد البشرية',
  'General information': 'المعلومات العامة',
  'Staffing': 'التوظيف',
  'Salary & financial': 'الراتب والمالية',
  'Contract': 'العقد',
  'Attendance & punch logs': 'الحضور وسجل البصمات',
  'Documents': 'المستندات',
  'My leaves': 'إجازاتي',
  'Settings': 'الإعدادات',
  'Language': 'اللغة',
  'Notifications': 'الإشعارات',
  'Change password': 'تغيير كلمة المرور',
  'Log out': 'تسجيل الخروج',
  'Log out of Farabi HR?': 'تسجيل الخروج من الفارابي؟',
  'You can sign back in any time.': 'يمكنك تسجيل الدخول مجددًا في أي وقت.',
  'Cancel': 'إلغاء',
  'Signed out (demo)': 'تم تسجيل الخروج (تجريبي)',
  'Current password': 'كلمة المرور الحالية',
  'New password': 'كلمة المرور الجديدة',
  'Update password': 'تحديث كلمة المرور',
  'Password updated': 'تم تحديث كلمة المرور',
  'At least 8 characters with a number': '8 أحرف على الأقل مع رقم',
  'Close': 'إغلاق',
  'Preparing your workspace': 'نجهّز مساحة عملك',
};

String tr(BuildContext c, String key) => isAr(c) ? (_ar[key] ?? key) : key;

class Fmt {
  static const _mEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _mFullEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  static const _mAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
  static const _dEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _dFullEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _dAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _dShortAr = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];

  static String mon(BuildContext c, DateTime d) => isAr(c) ? _mAr[d.month - 1] : _mEn[d.month - 1];
  static String monthYear(BuildContext c, DateTime d) => '${isAr(c) ? _mAr[d.month - 1] : _mFullEn[d.month - 1]} ${d.year}';
  static String dayShort(BuildContext c, DateTime d) => isAr(c) ? _dShortAr[d.weekday - 1] : _dEn[d.weekday - 1].toUpperCase();
  static String dayName(BuildContext c, DateTime d) => isAr(c) ? _dAr[d.weekday - 1] : _dFullEn[d.weekday - 1];
  static String dayMon(BuildContext c, DateTime d) => '${d.day} ${mon(c, d)}';
  static String full(BuildContext c, DateTime d) => '${isAr(c) ? _dAr[d.weekday - 1] : _dEn[d.weekday - 1]}، ${d.day} ${mon(c, d)} ${d.year}'.replaceAll('، ', isAr(c) ? '، ' : ', ');
  static String time(BuildContext c, int h, int m) {
    final pm = h >= 12;
    final hh = h % 12 == 0 ? 12 : h % 12;
    final mm = m.toString().padLeft(2, '0');
    return '${hh.toString().padLeft(2, '0')}:$mm ${isAr(c) ? (pm ? 'م' : 'ص') : (pm ? 'PM' : 'AM')}';
  }

  static String dur(BuildContext c, Duration d) {
    final h = d.inHours, m = d.inMinutes % 60;
    return isAr(c) ? '${h}س ${m.toString().padLeft(2, '0')}د' : '${h}h ${m.toString().padLeft(2, '0')}m';
  }
}
