import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class SunnahPage extends StatefulWidget {
  const SunnahPage({super.key});
  @override
  State<SunnahPage> createState() => _SunnahPageState();
}

class _SunnahPageState extends State<SunnahPage> {
  final Set<String> open = {};

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final done = sunnahItems.where((i) => !s.isDue(i)).length;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: 'سنن الفطرة',
          subtitle: 'نظافتك عبادة وجمال',
          colors: gSunnah,
          icon: Icons.spa_rounded,
          bottom: Row(children: [
            Ring(
              value: done / sunnahItems.length,
              colors: gGold,
              size: 70,
              stroke: 8,
              child: Text('$done/${sunnahItems.length}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text('في موعدها حاليًا. اضغط «تم» بعد كل سنة ليحسب لك التطبيق الموعد القادم.',
                  style: TextStyle(color: Colors.white, height: 1.5)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(
                gradient: grad(gGold),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(fitraHadith,
                        style: TextStyle(color: Color(0xFF3B2A00), fontWeight: FontWeight.w800, height: 1.7)),
                    SizedBox(height: 8),
                    Text(fitraLimit, style: TextStyle(color: Color(0xFF3B2A00), height: 1.6, fontSize: 13)),
                  ],
                ),
              ),
              for (final i in sunnahItems) _tile(context, s, i),
              const SizedBox(height: 6),
              Text(
                'المعلومات الشرعية هنا مختصرة للتذكير، وللتفصيل أو عند الخلاف ارجع لأهل العلم الثقات.',
                style: TextStyle(color: mutedText(context), fontSize: 12.5, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, AppState s, SunnahItem i) {
    final since = s.sinceDone(i.id);
    final due = s.isDue(i);
    final isOpen = open.contains(i.id);
    String status;
    Color color;
    if (since == null) {
      status = 'لم تُسجَّل بعد';
      color = const Color(0xFFFFA726);
    } else if (!due) {
      final left = i.every - since;
      status = since == 0 ? 'تمت اليوم ✓' : (i.every == 1 ? 'تمت ✓' : 'الموعد بعد $left يوم');
      color = const Color(0xFF1FBF75);
    } else {
      final late = since - i.every;
      status = late <= 0 ? 'حان موعدها' : 'متأخرة $late يوم';
      color = const Color(0xFFFF5252);
    }
    return Panel(
      onTap: () => setState(() => isOpen ? open.remove(i.id) : open.add(i.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: grad(due ? gFit : gSunnah),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(i.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                    const SizedBox(height: 2),
                    Text(status, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12.5)),
                  ],
                ),
              ),
              if (due)
                GButton('تم', small: true, colors: gSunnah, onTap: () => s.markSunnah(i.id))
              else
                IconButton(
                  tooltip: 'تراجع',
                  onPressed: () => s.unmarkSunnah(i.id),
                  icon: const Icon(Icons.undo_rounded),
                ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: isOpen ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i.how, style: const TextStyle(height: 1.7)),
                  const SizedBox(height: 8),
                  Text(i.source,
                      style: TextStyle(color: mutedText(context), fontSize: 12.5, height: 1.6)),
                  const SizedBox(height: 6),
                  Text(i.every == 1 ? 'يوميًا' : 'كل ${i.every} يوم',
                      style: const TextStyle(color: Color(0xFF00C48C), fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
