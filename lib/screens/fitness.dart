import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class _Ex {
  final String key, name, unit;
  final IconData icon;
  final List<int> adds;
  const _Ex(this.key, this.name, this.unit, this.icon, this.adds);
}

const _exs = [
  _Ex('push', 'ضغط', 'عدة', Icons.fitness_center_rounded, [1, 5, 10]),
  _Ex('squat', 'سكوات', 'عدة', Icons.sports_gymnastics_rounded, [5, 10, 20]),
  _Ex('sit', 'عضلات بطن', 'عدة', Icons.self_improvement_rounded, [5, 10, 20]),
  _Ex('plank', 'بلانك', 'ثانية', Icons.timer_rounded, [15, 30, 60]),
];

const _programs = [
  ['3 جولات: 8 ضغط + 12 سكوات + 10 بطن', 'بلانك 3×20 ثانية', 'مشي 30 دقيقة يوميًا، راحة يوم أسبوعيًا'],
  ['4 جولات: 15 ضغط + 25 سكوات + 20 بطن', 'بلانك 3×45 ثانية', 'مشي سريع أو جري خفيف 3 أيام أسبوعيًا'],
  ['5 جولات: 25 ضغط (أو ضغط بتحدي) + 40 سكوات + 30 بطن', 'بلانك 4×60 ثانية', 'جري أو دراجة 4 أيام + أوزان 3 أيام'],
];

class FitnessPage extends StatelessWidget {
  const FitnessPage({super.key});

  int _val(DayLog l, String k) {
    switch (k) {
      case 'push':
        return l.pushups;
      case 'squat':
        return l.squats;
      case 'sit':
        return l.situps;
      default:
        return l.plank;
    }
  }

  int _target(Targets t, String k) {
    switch (k) {
      case 'push':
        return t.pushups;
      case 'squat':
        return t.squats;
      case 'sit':
        return t.situps;
      default:
        return t.plank;
    }
  }

  bool get _hasSensor => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = s.t;
    final l = s.log();
    final steps = l.totalSteps;
    final km = steps * 0.00075;
    final burned = (s.profile.weight * steps * 0.00045).round();
    final okDays = [for (var i = 0; i < 7; i++) s.workoutScore(s.logOf(s.daysAgo(i))) >= 1].where((e) => e).length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: 'لياقتي',
          subtitle: '«المؤمن القوي خير وأحب إلى الله»',
          colors: gFit,
          icon: Icons.fitness_center_rounded,
          bottom: Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () {
                        s.profile.level = i;
                        s.changed();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: s.profile.level == i ? Colors.white : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(levelNames[i],
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: s.profile.level == i ? const Color(0xFFFF5F6D) : Colors.white)),
                        ),
                      ),
                    ),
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
                child: Column(
                  children: [
                    Row(
                      children: [
                        Ring(
                          value: steps / t.steps,
                          colors: gFit,
                          size: 110,
                          stroke: 12,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('$steps', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                              Text('خطوة', style: TextStyle(fontSize: 12, color: mutedText(context))),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('هدفك: ${t.steps} خطوة', style: const TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Text(
                                steps >= t.steps
                                    ? 'خلّصت هدف الخطوات، ما شاء الله 👏'
                                    : 'فاضلك ${t.steps - steps} خطوة (حوالي ${((t.steps - steps) * 0.00075).toStringAsFixed(1)} كم)',
                                style: TextStyle(color: mutedText(context), height: 1.5),
                              ),
                              const SizedBox(height: 6),
                              Text('${km.toStringAsFixed(2)} كم • ~$burned سعر',
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFFF7A59))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final n in [500, 1000, 2000])
                        GButton('+$n', small: true, colors: gFit, onTap: () => s.addSteps(n)),
                      GButton('تصفير اليدوي', small: true, colors: const [Color(0xFF8E9AAF), Color(0xFF6B7A90)], onTap: () {
                        s.log().steps = 0;
                        s.changed();
                      }),
                    ]),
                    const SizedBox(height: 8),
                    Text(
                      _hasSensor
                          ? (s.stepsLive
                              ? 'العدّاد التلقائي شغّال، وتقدر تضيف خطوات يدويًا.'
                              : 'فعّل إذن «النشاط البدني» ليعدّ التطبيق خطواتك تلقائيًا.')
                          : 'على الكمبيوتر أضف خطواتك يدويًا.',
                      style: TextStyle(color: mutedText(context), fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SectionTitle('تمارين اليوم', icon: Icons.sports_gymnastics_rounded),
              for (final e in _exs) _exCard(context, s, e, _val(l, e.key), _target(t, e.key)),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.emoji_events_rounded, color: Color(0xFFF7B731)),
                      const SizedBox(width: 8),
                      Text('مستواك: ${levelNames[s.profile.level]}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 8),
                    Text('حققت أهداف التمارين $okDays من آخر 7 أيام.',
                        style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 4),
                    Text(
                      s.profile.level < 2
                          ? (okDays >= 5
                              ? 'ممتاز! جاهز للانتقال للمستوى «${levelNames[s.profile.level + 1]}» من الأعلى.'
                              : 'حقق الأهداف 5 أيام من 7 لتنتقل للمستوى التالي.')
                          : 'أنت في أعلى مستوى، حافظ على الثبات وزد الأحمال تدريجيًا.',
                      style: TextStyle(color: mutedText(context), height: 1.5),
                    ),
                  ],
                ),
              ),
              const SectionTitle('خطواتك آخر 7 أيام', icon: Icons.bar_chart_rounded),
              Panel(
                child: MiniBars(
                  values: [for (var i = 6; i >= 0; i--) s.logOf(s.daysAgo(i)).totalSteps.toDouble()],
                  labels: [for (var i = 6; i >= 0; i--) weekdaysShort[s.daysAgo(i).weekday - 1]],
                  maxV: [t.steps.toDouble(), ...[for (var i = 0; i < 7; i++) s.logOf(s.daysAgo(i)).totalSteps.toDouble()]]
                      .reduce((a, b) => a > b ? a : b),
                  colors: gFit,
                ),
              ),
              const SectionTitle('برنامج مقترح لمستواك', icon: Icons.list_alt_rounded),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final p in _programs[s.profile.level])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFFFF7A59)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(p, style: const TextStyle(height: 1.5))),
                        ]),
                      ),
                    const SizedBox(height: 8),
                    Text('سابق النبي ﷺ عائشة رضي الله عنها (رواه أبو داود). اجعل الرياضة متعة مع أهلك وأصحابك. وسخّن 5 دقائق قبل التمرين، ولو شعرت بألم حاد أو دوار توقف واستشر طبيبًا.',
                        style: TextStyle(color: mutedText(context), fontSize: 12.5, height: 1.6)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _exCard(BuildContext c, AppState s, _Ex e, int v, int target) {
    final left = target - v;
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              Ring(
                value: v / target,
                colors: gFit,
                size: 58,
                stroke: 7,
                child: Icon(e.icon, size: 22, color: const Color(0xFFFF7A59)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text('$v / $target ${e.key == 'plank' ? 'ثانية' : 'عدة'}',
                        style: TextStyle(color: mutedText(c))),
                    Text(left > 0 ? 'فاضلك $left' : 'تم الهدف ✓',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: left > 0 ? const Color(0xFFFF7A59) : const Color(0xFF1FBF75))),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => s.addEx(e.key, -e.adds.first),
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              for (final a in e.adds)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GButton('+$a', small: true, colors: gFit, onTap: () => s.addEx(e.key, a)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
