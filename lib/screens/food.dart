import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

const _goalAdvice = [
  'للتنزيل: عجز حوالي 500 سعر يوميًا ينزّل نحو نصف كيلو أسبوعيًا. ركّز على البروتين والخضار والألياف، وقلّل السوائل المحلاة والمقليات، ولا تنزل عن 1500 سعر بدون متابعة طبيب.',
  'للثبات: وازن بين مجموعات الطعام وراقب وزنك كل أسبوعين. ثبّت عادة الفطور المتوازن والخضار مع كل وجبة رئيسية.',
  'للزيادة: فائض حوالي 400 سعر مع بروتين كافٍ وتمارين مقاومة. أضف مكسرات وزيت زيتون وتمر ولبن وبطاطا، وكُل 4-5 وجبات يوميًا بدل وجبات ضخمة.',
];

String _mealCheck(int meal, List<FoodEntry> es) {
  if (es.isEmpty) return '';
  final g = es.map((e) => e.group).toSet();
  final miss = <String>[];
  if (!g.contains('protein') && !g.contains('dairy') && meal != 3) miss.add('بروتين (بيض/فول/جبنة)');
  if ((meal == 0 || meal == 1) && !g.contains('grain')) miss.add('نشويات (عيش/أرز/شوفان)');
  if (meal != 3 && !g.contains('veg') && !g.contains('fruit')) miss.add('خضار أو فاكهة');
  if (miss.isEmpty) return 'وجبة متوازنة ✓';
  return 'ناقصك: ${miss.join('، ')}';
}

class FoodPage extends StatelessWidget {
  const FoodPage({super.key});

  Map<String, double> _groups(List<DayLog> logs) {
    final m = <String, double>{};
    for (final l in logs) {
      for (final e in l.food) {
        m[e.group] = (m[e.group] ?? 0) + e.servings;
      }
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final t = s.t;
    final l = s.log();
    final today = _groups([l]);
    final missing = <String>[
      for (final e in groupTarget.entries)
        if ((today[e.key] ?? 0) < e.value) e.key
    ];
    final weekLogs = [for (var i = 0; i < 7; i++) s.logOf(s.daysAgo(i))].where((d) => d.food.isNotEmpty).toList();
    final wg = _groups(weekLogs);
    final avgK = weekLogs.isEmpty ? 0.0 : weekLogs.fold(0.0, (a, d) => a + d.kcal) / weekLogs.length;
    final weekMissing = <String>[
      for (final e in groupTarget.entries)
        if (weekLogs.isNotEmpty && (wg[e.key] ?? 0) / weekLogs.length < e.value * 0.7) e.key
    ];
    final kLeft = t.kcal - l.kcal;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: 'أكلي',
          subtitle: 'ثلث لطعامك وثلث لشرابك وثلث لنفَسك',
          colors: gFood,
          icon: Icons.restaurant_rounded,
          bottom: Row(children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      s.profile.goal = i;
                      s.changed();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      decoration: BoxDecoration(
                        color: s.profile.goal == i ? Colors.white : Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(goalNames[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: s.profile.goal == i ? const Color(0xFFFF7E00) : Colors.white)),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(
                child: Column(children: [
                  Row(children: [
                    Ring(
                      value: l.kcal / t.kcal,
                      colors: gFood,
                      size: 110,
                      stroke: 12,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('${l.kcal.round()}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        Text('من ${t.kcal.round()}', style: TextStyle(fontSize: 12, color: mutedText(context))),
                      ]),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _macro(context, 'بروتين', l.protein, t.protein, const Color(0xFFFF6B6B)),
                        _macro(context, 'كربوهيدرات', l.carbs, t.carbs, const Color(0xFFFFB74D)),
                        _macro(context, 'دهون', l.fat, t.fat, const Color(0xFF64B5F6)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Text(
                    l.food.isEmpty
                        ? 'سجّل أول وجبة وهنحسبلك كل حاجة.'
                        : (kLeft > 0 ? 'فاضلك ${kLeft.round()} سعر لهدفك اليوم.' : 'تعدّيت هدفك بـ ${(-kLeft).round()} سعر.'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ]),
              ),
              for (var m = 0; m < 4; m++) _meal(context, s, m, l),
              const SectionTitle('ناقصك إيه النهارده؟', icon: Icons.insights_rounded),
              Panel(
                child: l.food.isEmpty
                    ? const Text('بعد ما تسجل أكلك هيظهر لك التحليل هنا.')
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (missing.isEmpty)
                          const Text('غطيت كل مجموعات الغذاء اليوم، بالهنا والشفا 👌', style: TextStyle(fontWeight: FontWeight.w700))
                        else ...[
                          for (final g in missing)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('${groupNames[g]}: ${(today[g] ?? 0).toStringAsFixed(0)} من ${groupTarget[g]} حصص',
                                    style: TextStyle(fontWeight: FontWeight.w800, color: groupColors[g])),
                                const SizedBox(height: 6),
                                Wrap(spacing: 6, runSpacing: 6, children: [
                                  for (final f in foods.where((x) => x.group == g).take(4))
                                    ActionChip(
                                      label: Text(f.name),
                                      onPressed: () => showAddFood(context, 3, preselect: f),
                                    ),
                                ]),
                              ]),
                            ),
                        ],
                        const Divider(),
                        Text(_goalAdvice[s.profile.goal], style: TextStyle(color: mutedText(context), height: 1.6)),
                      ]),
              ),
              const SectionTitle('تحليل الأسبوع', icon: Icons.calendar_view_week_rounded),
              Panel(
                child: weekLogs.isEmpty
                    ? const Text('سجّل أكلك لعدة أيام لتظهر لك الصورة الأسبوعية.')
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('سجّلت ${weekLogs.length} من 7 أيام • متوسط السعرات ${avgK.round()} (الهدف ${t.kcal.round()})',
                            style: const TextStyle(fontWeight: FontWeight.w800, height: 1.5)),
                        const SizedBox(height: 8),
                        Text(
                          avgK < t.kcal * 0.85
                              ? 'متوسطك أقل من هدفك، ${s.profile.goal == 2 ? 'وده يبطّئ الزيادة. زوّد وجبة أو سناك.' : s.profile.goal == 0 ? 'تمام للتنزيل لكن لا تقلّل أكثر من اللازم.' : 'زوّد شوية لتحافظ على طاقتك.'}'
                              : avgK > t.kcal * 1.15
                                  ? 'متوسطك أعلى من هدفك، ${s.profile.goal == 0 ? 'قلّل النشويات المكررة والحلويات.' : s.profile.goal == 2 ? 'ممتاز لو الزيادة مقصودة.' : 'قلّل الحصص أو زد حركتك.'}'
                                  : 'متوسطك قريب جدًا من هدفك، استمر 👏',
                          style: TextStyle(color: mutedText(context), height: 1.6),
                        ),
                        if (weekMissing.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('مجموعات قليلة في أسبوعك: ${weekMissing.map((g) => groupNames[g]).join('، ')}',
                              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFFF7E00))),
                        ],
                      ]),
              ),
              Text('الأرقام تقديرية للتوعية العامة وليست بديلًا عن أخصائي تغذية، خاصة لمرضى السكر والضغط والحوامل.',
                  style: TextStyle(color: mutedText(context), fontSize: 12.5, height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _macro(BuildContext c, String name, double v, double target, Color col) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(name, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
          Text('${v.round()}/${target.round()} جم', style: TextStyle(fontSize: 11.5, color: mutedText(c))),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: cd(v / target, 0.0, 1.0)),
            duration: const Duration(milliseconds: 700),
            builder: (c, x, _) => LinearProgressIndicator(value: x, minHeight: 8, color: col, backgroundColor: lineColor(c)),
          ),
        ),
      ]),
    );
  }

  Widget _meal(BuildContext context, AppState s, int m, DayLog l) {
    final es = l.food.where((e) => e.meal == m).toList();
    final kc = es.fold(0.0, (a, e) => a + e.tk);
    final check = _mealCheck(m, es);
    const icons = [Icons.free_breakfast_rounded, Icons.lunch_dining_rounded, Icons.dinner_dining_rounded, Icons.cookie_rounded];
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icons[m], color: const Color(0xFFFF9800)),
          const SizedBox(width: 8),
          Expanded(child: Text(mealNames[m], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          Text('${kc.round()} سعر', style: TextStyle(color: mutedText(context), fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          GButton('إضافة', icon: Icons.add_rounded, small: true, colors: gFood, onTap: () => showAddFood(context, m)),
        ]),
        for (final e in es)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: groupColors[e.group], shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text('${e.name}  ×${e.servings == e.servings.roundToDouble() ? e.servings.round() : e.servings}')),
              Text('${e.tk.round()}', style: TextStyle(color: mutedText(context))),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => s.removeFood(e),
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ]),
          ),
        if (check.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(check,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: check.contains('✓') ? const Color(0xFF1FBF75) : const Color(0xFFFF7E00))),
        ],
      ]),
    );
  }
}

void showAddFood(BuildContext context, int meal, {Food? preselect}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AddFoodSheet(meal: meal, preselect: preselect),
  );
}

class AddFoodSheet extends StatefulWidget {
  final int meal;
  final Food? preselect;
  const AddFoodSheet({super.key, required this.meal, this.preselect});
  @override
  State<AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends State<AddFoodSheet> {
  String q = '';
  String group = 'all';
  Food? sel;
  double servings = 1;
  late int meal;

  @override
  void initState() {
    super.initState();
    sel = widget.preselect;
    meal = widget.meal;
  }

  void _custom() {
    final n = TextEditingController();
    final k = TextEditingController();
    final p = TextEditingController();
    showDialog(
      context: context,
      builder: (dc) => AlertDialog(
        title: const Text('طعام مخصص'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: n, decoration: const InputDecoration(labelText: 'الاسم')),
          TextField(controller: k, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعرات للحصة')),
          TextField(controller: p, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'بروتين (جم) - اختياري')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dc), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              final kc = double.tryParse(k.text.trim()) ?? 0;
              if (n.text.trim().isEmpty || kc <= 0) return;
              context.read<AppState>().addFood(FoodEntry(
                    name: n.text.trim(),
                    group: 'other',
                    meal: meal,
                    servings: 1,
                    kcal: kc,
                    p: double.tryParse(p.text.trim()) ?? 0,
                    c: 0,
                    f: 0,
                  ));
              Navigator.pop(dc);
              Navigator.pop(context);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = foods.where((f) => (group == 'all' || f.group == group) && (q.isEmpty || f.name.contains(q))).toList();
    final h = MediaQuery.of(context).size.height * 0.85;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: h,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('إضافة إلى ${mealNames[meal]}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              TextButton.icon(onPressed: _custom, icon: const Icon(Icons.edit_rounded, size: 18), label: const Text('مخصص')),
            ]),
            Wrap(spacing: 6, children: [
              for (var i = 0; i < 4; i++)
                ChoiceChip(label: Text(mealNames[i]), selected: meal == i, onSelected: (_) => setState(() => meal = i)),
            ]),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: 'ابحث عن أكلة…',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                isDense: true,
              ),
              onChanged: (v) => setState(() => q = v.trim()),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(label: const Text('الكل'), selected: group == 'all', onSelected: (_) => setState(() => group = 'all')),
                ),
                for (final g in groupNames.entries)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(label: Text(g.value), selected: group == g.key, onSelected: (_) => setState(() => group = g.key)),
                  ),
              ]),
            ),
            if (sel != null) _selected(context),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final f = list[i];
                  return ListTile(
                    dense: true,
                    selected: sel?.id == f.id,
                    leading: Container(width: 10, height: 10, decoration: BoxDecoration(color: groupColors[f.group], shape: BoxShape.circle)),
                    title: Text('${f.name}${f.sunnah ? '  ⭐' : ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${f.serving} • ${f.kcal.round()} سعر'),
                    onTap: () => setState(() {
                      sel = f;
                      servings = 1;
                    }),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _selected(BuildContext context) {
    final f = sel!;
    final alts = [for (final id in f.alts) if (foodById(id) != null) foodById(id)!];
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: grad([gFood[0].withValues(alpha: 0.18), gFood[1].withValues(alpha: 0.12)]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${f.name} (${f.serving})', style: const TextStyle(fontWeight: FontWeight.w800)),
        Text('${(f.kcal * servings).round()} سعر • بروتين ${(f.p * servings).round()} • كربو ${(f.c * servings).round()} • دهون ${(f.f * servings).round()}',
            style: TextStyle(color: mutedText(context), fontSize: 12.5)),
        Row(children: [
          IconButton(onPressed: () => setState(() => servings = cd(servings - 0.5, 0.5, 20)), icon: const Icon(Icons.remove_circle_outline_rounded)),
          Text(servings == servings.roundToDouble() ? '${servings.round()}' : '$servings', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          IconButton(onPressed: () => setState(() => servings = cd(servings + 0.5, 0.5, 20)), icon: const Icon(Icons.add_circle_outline_rounded)),
          const Spacer(),
          GButton('أضف', icon: Icons.check_rounded, colors: gFood, small: true, onTap: () {
            context.read<AppState>().addFood(FoodEntry(
                  name: f.name,
                  group: f.group,
                  meal: meal,
                  servings: servings,
                  kcal: f.kcal,
                  p: f.p,
                  c: f.c,
                  f: f.f,
                ));
            Navigator.pop(context);
          }),
        ]),
        if (alts.isNotEmpty) ...[
          Text('بدائل ممكنة:', style: TextStyle(color: mutedText(context), fontSize: 12.5)),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final a in alts)
              ActionChip(
                avatar: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: Text('${a.name} (${a.kcal.round()})'),
                onPressed: () => setState(() {
                  sel = a;
                  servings = 1;
                }),
              ),
          ]),
        ],
      ]),
    );
  }
}
