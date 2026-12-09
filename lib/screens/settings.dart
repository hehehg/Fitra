import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../services/cloud_sync.dart';
import '../theme.dart';
import '../widgets.dart';

class ProfileForm extends StatelessWidget {
  const ProfileForm({super.key});

  Widget _slider(String label, String value, double v, double min, double max, ValueChanged<double> on) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ]),
      Slider(value: v, min: min, max: max, divisions: (max - min).round(), onChanged: on),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = s.profile;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextFormField(
        initialValue: p.name,
        decoration: InputDecoration(
          labelText: 'اسمك',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onChanged: (v) {
          p.name = v;
          s.changed();
        },
      ),
      const SizedBox(height: 12),
      _slider('الوزن', '${p.weight.round()} كجم', p.weight, 30, 200, (v) {
        p.weight = v.roundToDouble();
        s.changed();
      }),
      _slider('الطول', '${p.height.round()} سم', p.height, 120, 220, (v) {
        p.height = v.roundToDouble();
        s.changed();
      }),
      _slider('السن', '${p.age} سنة', p.age.toDouble(), 10, 90, (v) {
        p.age = v.round();
        s.changed();
      }),
      const SizedBox(height: 6),
      const Text('مستوى نشاطك', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: [
        for (var i = 0; i < activityNames.length; i++)
          ChoiceChip(
            label: Text(activityNames[i]),
            selected: p.activity == i,
            onSelected: (_) {
              p.activity = i;
              s.changed();
            },
          ),
      ]),
      const SizedBox(height: 10),
      const Text('هدفك', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: [
        for (var i = 0; i < goalNames.length; i++)
          ChoiceChip(
            label: Text(goalNames[i]),
            selected: p.goal == i,
            onSelected: (_) {
              p.goal = i;
              s.changed();
            },
          ),
      ]),
      const SizedBox(height: 10),
      const Text('مستوى اللياقة', style: TextStyle(fontWeight: FontWeight.w700)),
      Wrap(spacing: 8, children: [
        for (var i = 0; i < levelNames.length; i++)
          ChoiceChip(
            label: Text(levelNames[i]),
            selected: p.level == i,
            onSelected: (_) {
              p.level = i;
              s.changed();
            },
          ),
      ]),
      const SizedBox(height: 6),
      _slider('وقت الاستيقاظ', '${p.wake}:00', p.wake.toDouble(), 3, 12, (v) {
        p.wake = v.round();
        s.changed();
      }),
      _slider('وقت النوم', '${p.sleep % 24}:00', p.sleep.toDouble(), 20, 27, (v) {
        p.sleep = v.round();
        s.changed();
      }),
    ]);
  }
}

class Onboarding extends StatelessWidget {
  const Onboarding({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const PageHeader(
            title: 'فِطرة',
            subtitle: 'رفيقك لنظافتك وصحتك ولياقتك وأناقتك',
            colors: gHome,
            icon: Icons.mosque_rounded,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const Text('عرّفنا بنفسك عشان نضبط أهدافك:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              const ProfileForm(),
              const SizedBox(height: 16),
              GButton('ابدأ رحلتك', icon: Icons.arrow_back_rounded, onTap: () {
                s.profile.onboarded = true;
                s.changed();
              }),
            ]),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final mail = TextEditingController();
  final pass = TextEditingController();
  String err = '';

  Future<void> _auth(bool register) async {
    final s = context.read<AppState>();
    final e = await s.login(mail.text, pass.text, register: register);
    if (!mounted) return;
    setState(() => err = e ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Panel(child: ProfileForm()),
          const SectionTitle('المظهر', icon: Icons.dark_mode_rounded),
          Panel(
            child: Wrap(spacing: 8, children: [
              for (final e in {0: 'تلقائي', 1: 'فاتح', 2: 'داكن'}.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: s.profile.theme == e.key,
                  onSelected: (_) {
                    s.profile.theme = e.key;
                    s.changed();
                  },
                ),
            ]),
          ),
          const SectionTitle('المزامنة السحابية (اختياري)', icon: Icons.cloud_rounded),
          Panel(
            child: !CloudSync.configured
                ? Text(
                    'هذه النسخة تعمل أوفلاين بالكامل وبياناتك محفوظة على جهازك. لتفعيل المزامنة أضف مفاتيح Firebase (موضحة في ملف README).',
                    style: TextStyle(color: mutedText(context), height: 1.6),
                  )
                : s.cloud.signedIn
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('مسجّل بـ ${s.cloud.email}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        if (s.syncMsg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(s.syncMsg)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, children: [
                          GButton(s.syncing ? 'جارٍ المزامنة…' : 'زامن الآن',
                              icon: Icons.sync_rounded, small: true, onTap: s.syncing ? null : () => s.syncNow()),
                          GButton('خروج', icon: Icons.logout_rounded, small: true,
                              colors: const [Color(0xFF8E9AAF), Color(0xFF6B7A90)], onTap: () => s.logout()),
                        ]),
                      ])
                    : Column(children: [
                        TextField(controller: mail, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
                        TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
                        if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.redAccent))),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, children: [
                          GButton('دخول', small: true, onTap: s.syncing ? null : () => _auth(false)),
                          GButton('حساب جديد', small: true, colors: gSunnah, onTap: s.syncing ? null : () => _auth(true)),
                        ]),
                      ]),
          ),
          const SectionTitle('بياناتك', icon: Icons.delete_outline_rounded),
          Panel(
            child: GButton('مسح كل البيانات', icon: Icons.delete_outline_rounded, colors: gFit, small: true, onTap: () {
              showDialog(
                context: context,
                builder: (dc) => AlertDialog(
                  title: const Text('تأكيد المسح'),
                  content: const Text('هيتم مسح كل سجلاتك وإعداداتك من هذا الجهاز. متأكد؟'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dc), child: const Text('إلغاء')),
                    TextButton(
                      onPressed: () async {
                        await s.resetAll();
                        if (dc.mounted) Navigator.pop(dc);
                        if (mounted) Navigator.pop(context);
                      },
                      child: const Text('مسح'),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SectionTitle('عن فِطرة', icon: Icons.info_outline_rounded),
          Panel(
            child: Text(
              'فِطرة تطبيق للتوعية والمتابعة اليومية في: سنن الفطرة، اللياقة، التغذية، الماء، والعناية. المعلومات الصحية عامة وليست تشخيصًا أو علاجًا، وراجع الطبيب عند أي مشكلة. والمعلومات الشرعية مختصرة للتذكير، وعند الخلاف ارجع لأهل العلم الثقات.',
              style: TextStyle(color: mutedText(context), height: 1.7),
            ),
          ),
        ],
      ),
    );
  }
}
