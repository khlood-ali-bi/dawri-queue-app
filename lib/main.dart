// ============================================================
// تطبيق «دوري»: ينادي المريض برسالة عندما يأتي دوره.
// صفحتان: QueuePage الدور الحالي والمنتظرون، و AddPage إضافة مريض.
// البيانات تُحفظ في الجوال، فتبقى بعد إغلاق التطبيق.
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'patient.dart';

const blue = Color(0xFF0F2C69);
const sun = Color(0xFFFFC933);

void main() => runApp(const DawriApp());

class DawriApp extends StatelessWidget {
  const DawriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دوري',
      debugShowCheckedModeBanner: false,
      // هذه الأسطر تخلي التطبيق عربي، من اليمين لليسار
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
          fontFamily: 'Alexandria',
          colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue)),
      home: const QueuePage(),
    );
  }
}

// ---------- الصفحة الأولى: الدور ----------
class QueuePage extends StatefulWidget {
  const QueuePage({super.key});

  @override
  State<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends State<QueuePage> {
  List<Patient> waiting = []; // المنتظرون
  Patient? current; // اللي عليه الدور الآن
  int last = 0; // آخر رقم أعطيناه

  @override
  void initState() {
    super.initState();
    load();
  }

  // ----- الحفظ والقراءة (الدرس 14) -----
  // jsonEncode يحول القائمة إلى نص، لأن الذاكرة الصغيرة تحفظ النصوص والأرقام.
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last', last);
    await prefs.setString('waiting', jsonEncode(waiting));
    await prefs.setString('current', jsonEncode(current));
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      last = prefs.getInt('last') ?? 0;
      // أول مرة لا يوجد شيء محفوظ، فنستخدم قائمة فارغة [].
      final list = jsonDecode(prefs.getString('waiting') ?? '[]') as List;
      waiting = list.map((j) => Patient.fromJson(j)).toList();
      final c = jsonDecode(prefs.getString('current') ?? 'null');
      current = c == null ? null : Patient.fromJson(c);
    });
  }

  // ----- إضافة مريض (الدرس 16) -----
  void addPatient(String name, String phone) {
    setState(() {
      last++;
      waiting.add(Patient(last, name, phone));
    });
    save();
  }

  // ----- نادِ التالي (الدرس 17) -----
  void callNext() {
    if (waiting.isEmpty) return;
    setState(() {
      // الطابور: أول من سجل هو أول من ينادى.
      current = waiting.removeAt(0);
    });
    save();
    sendMessage(current!);
  }

  Future<void> sendMessage(Patient p) async {
    var ok = false;
    try {
      // يفتح تطبيق الرسائل والنص جاهز، وصاحب العيادة هو من يضغط إرسال.
      ok = await launchUrl(smsLink(p));
    } catch (e) {
      ok = false;
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('ما فتح تطبيق الرسائل. نادِ المريض بصوتك.')));
    }
  }

  // ----- ما حضر: يرجع بعد أول شخصين -----
  void absent() {
    if (current == null) return;
    setState(() {
      // إذا كان المنتظرون أقل من اثنين يرجع إلى آخر الطابور.
      waiting.insert(waiting.length < 2 ? waiting.length : 2, current!);
      current = null;
    });
    save();
  }

  // ----- المريض خلص -----
  void finish() {
    setState(() => current = null);
    save();
  }

  // ----- يوم جديد -----
  Future<void> reset() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نبدأ يوم جديد؟'),
        content: const Text('تنحذف كل الأسماء وأرقام الجوالات.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('نعم')),
        ],
      ),
    );
    if (yes != true) return;
    setState(() {
      waiting.clear();
      current = null;
      last = 0;
    });
    save();
  }

  // ----- نفتح صفحة الإضافة، وننتظر الاسم والجوال (الدرس 13) -----
  Future<void> openAdd() async {
    final result = await Navigator.push<(String, String)>(
      context,
      MaterialPageRoute(
          builder: (context) =>
              AddPage(used: {...waiting.map((p) => p.phone), if (current != null) current!.phone})),
    );
    if (result == null) return;
    addPatient(result.$1, result.$2);
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('رقم ${result.$1} هو $last')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        toolbarHeight: 70,
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('دوري',
              style: TextStyle(color: sun, fontWeight: FontWeight.bold, fontSize: 26, height: 1.4)),
          Text('تصميم وبرمجة: خلود علي',
              style: TextStyle(fontSize: 12, height: 1.5, color: Colors.white70)),
        ]),
        actions: [
          IconButton(tooltip: 'يوم جديد', onPressed: reset, icon: const Icon(Icons.refresh))
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: openAdd, icon: const Icon(Icons.person_add), label: const Text('مريض جديد')),
      body: Column(children: [
        // من عليه الدور الآن
        Container(
          width: double.infinity,
          color: blue,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(children: [
            const Text('الآن دور', style: TextStyle(color: Colors.white70, fontSize: 18)),
            Text(current == null ? '–' : '${current!.number}',
                style: const TextStyle(
                    color: sun, fontSize: 84, height: 1.15, fontWeight: FontWeight.bold)),
            Text(current?.name ?? 'لا يوجد أحد',
                style: const TextStyle(color: Colors.white, fontSize: 22)),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: sun,
                  foregroundColor: blue,
                  disabledBackgroundColor: Colors.white24,
                  disabledForegroundColor: Colors.white70,
                  minimumSize: const Size.fromHeight(54),
                  textStyle: const TextStyle(
                      fontFamily: 'Alexandria', fontSize: 20, fontWeight: FontWeight.bold)),
              // null تعطل الزر عندما لا يوجد أحد.
              onPressed: waiting.isEmpty ? null : callNext,
              child: const Text('نادِ التالي'),
            ),
            if (current != null)
              Wrap(alignment: WrapAlignment.center, children: [
                for (final (label, action) in [
                  ('خلص', finish),
                  ('ما حضر', absent),
                  ('أعد الرسالة', () => sendMessage(current!))
                ])
                  TextButton(
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      onPressed: action,
                      child: Text(label, style: const TextStyle(fontSize: 16))),
              ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('المنتظرون: ${waiting.length}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        ),
        Expanded(
          child: waiting.isEmpty
              ? const Center(
                  child: Text('اضغط «مريض جديد» لإضافة أول مريض', style: TextStyle(fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: waiting.length,
                  itemBuilder: (context, i) {
                    final p = waiting[i];
                    return ListTile(
                      leading: Text('${p.number}',
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold, color: blue)),
                      title: Text(p.name),
                      trailing: IconButton(
                        tooltip: 'حذف ${p.name}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          setState(() => waiting.removeAt(i));
                          save();
                        },
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

// ---------- الصفحة الثانية: مريض جديد ----------
class AddPage extends StatefulWidget {
  final Set<String> used; // أرقام مسجلة من قبل
  const AddPage({super.key, required this.used});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  String? nameError, phoneError;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  void submit() {
    final n = name.text.trim();
    final p = cleanPhone(phone.text);
    setState(() {
      nameError = n.isEmpty ? 'اكتب الاسم الأول' : null;
      // شرطان: الرقم صحيح، وغير مسجل من قبل.
      phoneError = p == null
          ? 'الرقم 9 أرقام، ويبدأ بـ 7'
          : widget.used.contains(p)
              ? 'هذا الجوال معه رقم'
              : null;
    });
    // نغلق الصفحة ونرجع الاسم والجوال معًا إلى الصفحة الأولى.
    if (nameError == null && phoneError == null) Navigator.pop(context, (n, p!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مريض جديد')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        TextField(
            controller: name,
            maxLength: 20,
            decoration: InputDecoration(
                labelText: 'الاسم الأول',
                errorText: nameError,
                border: const OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
                labelText: 'رقم الجوال',
                errorText: phoneError,
                border: const OutlineInputBorder())),
        const SizedBox(height: 20),
        FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: submit,
            child: const Text('أعطه رقم', style: TextStyle(fontSize: 18))),
      ]),
    );
  }
}
