import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dawri/main.dart';
import 'package:dawri/patient.dart';

Future<void> add(WidgetTester t, String n, String p) async {
  await t.tap(find.text('مريض جديد'));
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField).at(0), n);
  await t.enterText(find.byType(TextField).at(1), p);
  await t.tap(find.text('أعطه رقم'));
  await t.pumpAndSettle();
}

void main() {
  test('رقم الجوال والرسالة', () {
    expect(cleanPhone('٧٧٠٠٠٠٠٠١'), '770000001');
    expect(cleanPhone('+967 770000001'), '770000001');
    expect(cleanPhone('12345'), null);
    final u = smsLink(Patient(4, 'أمل', '770000001')).toString();
    expect(u.startsWith('sms:770000001?body='), true);
    expect(Uri.decodeComponent(u.split('body=')[1]), 'الآن دورك، رقم 4');
  });
  testWidgets('إضافة ونداء وحفظ', (t) async {
    t.view.physicalSize = const Size(1080, 2280);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(const DawriApp());
    await t.pumpAndSettle();
    await add(t, 'أحمد', '770000001');
    await add(t, 'هدى', '770000002');
    await add(t, 'سالم', '770000003');
    expect(find.text('المنتظرون: 3'), findsOneWidget);
    await add(t, 'مكرر', '770000001');
    expect(find.text('هذا الجوال معه رقم'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.text('نادِ التالي'));
    await t.pumpAndSettle();
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('المنتظرون: 2'), findsOneWidget);
    await t.tap(find.text('ما حضر'));
    await t.pumpAndSettle();
    expect(find.text('المنتظرون: 3'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(const DawriApp()); // كأننا قفلنا التطبيق وفتحناه
    await t.pumpAndSettle();
    expect(find.text('المنتظرون: 3'), findsOneWidget);
    await t.tap(find.byTooltip('يوم جديد'));
    await t.pumpAndSettle();
    await t.tap(find.text('نعم'));
    await t.pumpAndSettle();
    expect(find.text('المنتظرون: 0'), findsOneWidget);
  });
}
