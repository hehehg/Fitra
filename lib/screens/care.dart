import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class CarePage extends StatefulWidget {
  const CarePage({super.key});
  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  int cat = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: 'العناية والأناقة',
          subtitle: 'إن الله جميل يحب الجمال',
          colors: gCare,
          icon: Icons.face_retouching_natural_rounded,
          bottom: SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: careCats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (c, i) => GestureDetector(
                onTap: () => setState(() => cat = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cat == i ? Colors.white : Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(careCats[i],
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: cat == i ? const Color(0xFFB45CFF) : Colors.white)),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey(cat),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _content(context, s),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _content(BuildContext context, AppState s) {
    switch (cat) {
      case 0:
        return [...teethTips.map(_card)];
      case 1:
        return [...hairTips.map(_card)];
      case 2:
        return [
          Panel(
            gradient: grad(gCare),
            child: const Text(
              'نهى النبي ﷺ عن القزع، وهو حلق بعض الرأس وترك بعضه — متفق عليه. وما سوى ذلك فالأصل الإباحة بشرط عدم التشبه بالنساء أو بشعارات غير المسلمين.',
              style: TextStyle(color: Colors.white, height: 1.7, fontWeight: FontWeight.w700),
            ),
          ),
          ...styleTips.map(_card),
        ];
      case 3:
        return [...beardTips.map(_card)];
      case 4:
        return [
          const SectionTitle('نوع بشرتك'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < skinNames.length; i++)
              ChoiceChip(
                label: Text(skinNames[i]),
                selected: s.profile.skin == i,
                onSelected: (_) {
                  s.profile.skin = i;
                  s.changed();
                },
              ),
          ]),
          const SizedBox(height: 14),
          ...(skinByType[s.profile.skin] ?? const <CareTip>[]).map(_card),
          const SectionTitle('لكل البشرات'),
          ...skinGeneral.map(_card),
          Text('للأمراض الجلدية المزمنة أو الحبوب الشديدة راجع طبيب جلدية.',
              style: TextStyle(color: mutedText(context), fontSize: 12.5)),
        ];
      case 5:
        return [...scentTips.map(_card)];
      default:
        return [...odorTips.map(_card)];
    }
  }

  Widget _card(CareTip t) {
    return Panel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(gradient: grad(gCare), borderRadius: BorderRadius.circular(14)),
            child: Icon(t.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5))),
                  if (t.badge > 0) Badge3(t.badge),
                ]),
                const SizedBox(height: 6),
                Text(t.body, style: TextStyle(height: 1.7, color: mutedText(context))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
