import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class WaterPage extends StatefulWidget {
  const WaterPage({super.key});
  @override
  State<WaterPage> createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> {
  int urine = -1;

  static const urineInfo = [
    ['شفاف جدًا', 'ماء كافٍ جدًا وربما زيادة. خفّف قليلًا ولا تفرط في الشرب مرة واحدة.', Color(0xFFE8F6FF)],
    ['أصفر فاتح', 'ممتاز، ترطيب جيد. حافظ على نفس المعدل.', Color(0xFFFFF59D)],
    ['أصفر غامق', 'بداية جفاف خفيف. اشرب كوبين خلال الساعة القادمة.', Color(0xFFFFD54F)],
    ['برتقالي', 'جفاف واضح. اشرب ماء على دفعات الآن، وقلل القهوة والشاي.', Color(0xFFFFA726)],
    ['بني/أحمر', 'لو مستمر رغم شرب الماء راجع الطبيب فورًا.', Color(0xFF8D4B2B)],
  ];

  static const tips = <List<String>>[
    ['اشرب على دفعات صغيرة', 'كوب صغير كل 30-45 دقيقة أفضل من لتر مرة واحدة. الكلى بتتخلص من الكمية الكبيرة بسرعة فتدخل الحمام كتير.'],
    ['لا تشرب كتير قبل النوم', 'خلّص أغلب مياهك قبل النوم بساعتين، وخذ رشفات صغيرة بعدها لو عطشان.'],
    ['قلّل المدرّات', 'القهوة والشاي والمشروبات الغازية تزيد التبوّل. عوّضها بكوب ماء مقابل كل كوب منها.'],
    ['مع الأكل', 'الأكل الغني بالماء (خيار، بطيخ، شوربة) يدخل في احتساب ترطيبك.'],
    ['في الحر والرياضة', 'زد 500-700 مل، واشرب قبل التمرين وأثناءه وبعده، وأضف مصدر أملاح عند التعرق الشديد.'],
    ['علامات الجفاف', 'عطش شديد، فم جاف، صداع، دوخة، بول غامق، قلة التبول. لو معاها خمول شديد أو قيء مستمر راجع الطبيب.'],
    ['للبشرة الدهنية', 'الماء الكافي يحافظ على توازن البشرة ويقلل جفاف السطح الذي يحفّز إنتاج زيت إضافي. استخدم مرطب خفيف أيضًا فالماء وحده لا يكفي.'],
    ['آداب الشرب', 'اشرب جالسًا، بالبسملة وبيدك اليمنى، على ثلاث دفعات خارج الإناء مع الحمد في النهاية. «كان يتنفس في الشراب ثلاثًا» — متفق عليه.'],
  ];

  String _fmt(int h) {
    final hh = h % 24;
    final suffix = hh >= 12 ? 'م' : 'ص';
    final h12 = hh % 12 == 0 ? 12 : hh % 12;
    return '$h12:00 $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = s.t;
    final l = s.log();
    final cup = s.profile.cupMl;
    final totalCups = (t.water / cup).ceil();
    final doneCups = (l.waterMl / cup).floor();
    final wake = s.profile.wake;
    var end = s.profile.sleep - 2;
    if (end <= wake) end = wake + 12;
    final span = (end - wake).toDouble();
    final hoursNow = DateTime.now().hour + DateTime.now().minute / 60;
    final timeOf = [for (var i = 0; i < totalCups; i++) wake + span * i / (totalCups > 1 ? totalCups - 1 : 1)];
    final nextIdx = doneCups < totalCups ? doneCups : -1;
    final remaining = ci(t.water - l.waterMl, 0, 100000);

    String nextMsg;
    if (nextIdx < 0) {
      nextMsg = 'خلّصت هدف الماء اليوم 🎉';
    } else {
      final due = timeOf[nextIdx];
      nextMsg = hoursNow >= due
          ? 'ميعاد كوبك دلوقتي، اشرب ${cup} مل.'
          : 'كوبك الجاي الساعة ${_fmt(due.round())}';
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: 'الماء',
          subtitle: 'وجعلنا من الماء كل شيء حي',
          colors: gWater,
          icon: Icons.water_drop_rounded,
          bottom: Row(children: [
            Ring(
              value: l.waterMl / t.water,
              colors: const [Colors.white, Color(0xFFB3E5FC)],
              size: 110,
              stroke: 12,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${l.waterMl}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const Text('مل', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('الهدف ${t.water} مل', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(remaining > 0 ? 'فاضلك $remaining مل (${(remaining / cup).ceil()} كوب)' : 'ما شاء الله، أنجزت هدفك',
                    style: const TextStyle(color: Colors.white, height: 1.5)),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(
                gradient: grad(gWater),
                child: Row(children: [
                  const Icon(Icons.notifications_active_rounded, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(child: Text(nextMsg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15.5))),
                ]),
              ),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      GButton('+ كوب ($cup مل)', icon: Icons.local_drink_rounded, colors: gWater, onTap: () => s.addWater(cup)),
                      GButton('+ رشفة 100', small: true, colors: gWater, onTap: () => s.addWater(100)),
                      GButton('+ زجاجة 500', small: true, colors: gWater, onTap: () => s.addWater(500)),
                      IconButton(onPressed: () => s.addWater(-cup), icon: const Icon(Icons.undo_rounded), tooltip: 'تراجع'),
                    ]),
                    const SizedBox(height: 12),
                    Text('حجم الكوب', style: TextStyle(color: mutedText(context), fontSize: 12.5)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 8, children: [
                      for (final ml in [150, 200, 250, 300, 500])
                        ChoiceChip(
                          label: Text('$ml'),
                          selected: cup == ml,
                          onSelected: (_) {
                            s.profile.cupMl = ml;
                            s.changed();
                          },
                        ),
                    ]),
                  ],
                ),
              ),
              const SectionTitle('جدول الشرب المقترح', icon: Icons.schedule_rounded),
              Panel(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < totalCups; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: i < doneCups ? grad(gWater) : null,
                          color: i < doneCups ? null : lineColor(context),
                          borderRadius: BorderRadius.circular(14),
                          border: i == nextIdx ? Border.all(color: const Color(0xFF2F6BFF), width: 2) : null,
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(i < doneCups ? Icons.check_rounded : Icons.water_drop_outlined,
                              size: 16, color: i < doneCups ? Colors.white : null),
                          const SizedBox(width: 6),
                          Text(_fmt(timeOf[i].round()),
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: i < doneCups ? Colors.white : null)),
                        ]),
                      ),
                  ],
                ),
              ),
              Text('الجدول موزّع من استيقاظك (${_fmt(wake)}) حتى قبل نومك بساعتين. تقدر تعدل مواعيدك من الإعدادات.',
                  style: TextStyle(color: mutedText(context), fontSize: 12.5, height: 1.5)),
              const SectionTitle('لون بولك اليوم؟', icon: Icons.science_rounded),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 10, children: [
                    for (var i = 0; i < urineInfo.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => urine = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: urineInfo[i][2] as Color,
                            shape: BoxShape.circle,
                            border: Border.all(color: urine == i ? const Color(0xFF2F6BFF) : lineColor(context), width: urine == i ? 3 : 1),
                          ),
                        ),
                      ),
                  ]),
                  if (urine >= 0) ...[
                    const SizedBox(height: 10),
                    Text(urineInfo[urine][0] as String, style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(urineInfo[urine][1] as String, style: const TextStyle(height: 1.6)),
                  ],
                ]),
              ),
              const SectionTitle('إزاي تشرب صح؟', icon: Icons.tips_and_updates_rounded),
              for (final tp in tips)
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tp[0], style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(tp[1], style: TextStyle(color: mutedText(context), height: 1.6)),
                  ]),
                ),
              Text('معلومات عامة للتوعية وليست بديلًا عن الطبيب، خاصة لمرضى الكلى والقلب.',
                  style: TextStyle(color: mutedText(context), fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }
}
