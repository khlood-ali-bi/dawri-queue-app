// ============================================================
// المريض، وفحص رقم الجوال، ورابط الرسالة.
// هذا الملف منطق فقط بلا واجهة، لذلك يسهل اختباره في test/dawri_test.dart.
// ============================================================

// قالب المريض (الدرس 16)
class Patient {
  final int number;
  final String name;
  final String phone;
  Patient(this.number, this.name, this.phone);

  // نحوله لبيانات عشان نقدر نحفظه، ثم نرجعه مريض
  Map<String, dynamic> toJson() => {'number': number, 'name': name, 'phone': phone};
  factory Patient.fromJson(Map<String, dynamic> j) => Patient(j['number'], j['name'], j['phone']);
}

// يتأكد من رقم الجوال اليمني، ويقبل الأرقام العربية. يرجع null لو الرقم غلط
String? cleanPhone(String text) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  var p = text.split('').map((c) => arabic.contains(c) ? '${arabic.indexOf(c)}' : c).join();
  p = p
      .replaceAll(RegExp(r'\D'), '')
      .replaceFirst(RegExp(r'^(00)?967'), '')
      .replaceFirst(RegExp(r'^0'), '');
  return RegExp(r'^7[01378]\d{7}$').hasMatch(p) ? p : null;
}

// رابط يفتح تطبيق الرسائل، والرسالة جاهزة
Uri smsLink(Patient p) {
  final text = Uri.encodeComponent('الآن دورك، رقم ${p.number}');
  return Uri.parse('sms:${p.phone}?body=$text');
}
