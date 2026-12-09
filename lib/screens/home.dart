import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'settings.dart';

class HomePage extends StatelessWidget {
  final void Function(int) go;
  const HomePage({super.key, required this.go});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = s.t;
    final l = s.log();
    final now = DateTime.now();
    final score = s.scoreOf(l);
    final name = s.profile.name.trim();
    final due = s.dueSunnah;
    final tip = dailyTips[(now.difference(DateTime(now.year)).inDays) % dailyTips.length];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: name.isEmpty ? 'السلام عليكم' : 'السلام عليكم يا $name',
          subtitle:
              '${weekdays[now.weekday - 1]} ${now.day} ${months[now.month - 1]} ${now.year}',
          colors: gHome,
          icon: Icons.mosque_rounded,
          trailing: IconButton(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SettingsPage())),
            icon: const Icon(Icons.settings_rounded, color: Colors.white),
          ),
          bottom: Row(
            children: [
              Ring(
                value: score,
                colors: gGold,
                size: 92,
                stroke: 10,
                child: Text('${(score * 100).round()}%',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إنجاز اليوم',
                        style: TextStyle(
                            color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.local_fire_department_rounded,
                            color: Color(0xFFFFD54F), size: 18),
                        const SizedBox(width: 6),
                        Text('${s.streak} يوم متتالي',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _mini(context, 'الماء', gWater, l.waterMl / t.water, Icons.water_drop_rounded, 4),
                    _mini(context, 'الخطوات', gFit, l.totalSteps / t.steps, Icons.directions_walk_rounded, 2),
                    _mini(context, 'السعرات', gFood, t.kcal == 0 ? 0 : l.kcal / t.kcal, Icons.restaurant_rounded, 3),
                    _mini(context, 'السنن', gSunnah, s.sunnahScore, Icons.spa_rounded, 1),
                  ],
                ),
              ),
              const SectionTitle('إجراءات سريعة', icon: Icons.bolt_rounded),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  GButton('+ كوب ماء', icon: Icons.water_drop_rounded, colors: gWater, small: true,
                      onTap: () {
                    s.addWater(s.profile.cupMl);
                    toast(context, 'تمام، اتسجّل ${s.profile.cupMl} مل');
                  }),
                  GButton('+1000 خطوة', icon: Icons.directions_walk_rounded, colors: gFit, small: true,
                      onTap: () => s.addSteps(1000)),
                  GButton('+10 ضغط', icon: Icons.fitness_center_rounded, colors: gFit, small: true,
                      onTap: () => s.addEx('push', 10)),
                  GButton('سجّل وجبة', icon: Icons.restaurant_rounded, colors: gFood, small: true,
                      onTap: () => go(3)),
                ],
              ),
              const SizedBox(height: 18),
              const SectionTitle('محتاج تعمله', icon: Icons.checklist_rounded),
              if (due.isEmpty)
                const Panel(child: Text('ما شاء الله! كل سنن الفطرة في مواعيدها ✨'))
              else
                Panel(
                  child: Column(
                    children: [
                      for (final i in due.take(5))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(i.icon, color: const Color(0xFF00C48C)),
                              const SizedBox(width: 10),
                              Expanded(child: Text(i.title, style: const TextStyle(fontWeight: FontWeight.w700))),
                              GButton('تم', small: true, colors: gSunnah, onTap: () => s.markSunnah(i.id)),
                            ],
                          ),
                        ),
                      if (due.length > 5)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(onPressed: () => go(1), child: Text('و ${due.length - 5} أخرى…')),
                        ),
                    ],
                  ),
                ),
              const SectionTitle('آخر 7 أيام', icon: Icons.bar_chart_rounded),
              Panel(
                child: MiniBars(
                  values: [for (var i = 6; i >= 0; i--) s.scoreOf(s.logOf(s.daysAgo(i))) * 100],
                  labels: [for (var i = 6; i >= 0; i--) weekdaysShort[s.daysAgo(i).weekday - 1]],
                  maxV: 100,
                  colors: gHome,
                ),
              ),
              Panel(
                gradient: grad(gCare),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(tip,
                          style: const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.6)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mini(BuildContext c, String label, List<Color> g, double v, IconData ic, int tab) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => go(tab),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Ring(value: v, colors: g, size: 64, stroke: 7, child: Icon(ic, size: 22, color: g.last)),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            Text('${(cd(v, 0.0, 1.0) * 100).round()}%',
                style: TextStyle(fontSize: 11, color: mutedText(c))),
          ],
        ),
      ),
    );
  }
}
