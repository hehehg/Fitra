int ci(int v, int a, int b) => v < a ? a : (v > b ? b : v);
double cd(double v, double a, double b) => v < a ? a : (v > b ? b : v);

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

class Profile {
  String name;
  double weight;
  double height;
  int age;
  int activity; // 0..3
  int goal; // 0 تنزيل، 1 ثبات، 2 زيادة
  int level; // 0..2
  int cupMl;
  int wake;
  int sleep;
  int skin; // 0..4
  int theme; // 0 نظام، 1 فاتح، 2 داكن
  bool onboarded;

  Profile({
    this.name = '',
    this.weight = 70,
    this.height = 170,
    this.age = 25,
    this.activity = 1,
    this.goal = 1,
    this.level = 0,
    this.cupMl = 250,
    this.wake = 6,
    this.sleep = 23,
    this.skin = 3,
    this.theme = 0,
    this.onboarded = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'weight': weight,
        'height': height,
        'age': age,
        'activity': activity,
        'goal': goal,
        'level': level,
        'cupMl': cupMl,
        'wake': wake,
        'sleep': sleep,
        'skin': skin,
        'theme': theme,
        'onboarded': onboarded,
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: (j['name'] ?? '').toString(),
        weight: (j['weight'] ?? 70).toDouble(),
        height: (j['height'] ?? 170).toDouble(),
        age: (j['age'] ?? 25).toInt(),
        activity: (j['activity'] ?? 1).toInt(),
        goal: (j['goal'] ?? 1).toInt(),
        level: (j['level'] ?? 0).toInt(),
        cupMl: (j['cupMl'] ?? 250).toInt(),
        wake: (j['wake'] ?? 6).toInt(),
        sleep: (j['sleep'] ?? 23).toInt(),
        skin: (j['skin'] ?? 3).toInt(),
        theme: (j['theme'] ?? 0).toInt(),
        onboarded: j['onboarded'] == true,
      );
}

class FoodEntry {
  String name;
  String group;
  int meal;
  double servings;
  double kcal, p, c, f; // لكل حصة

  FoodEntry({
    required this.name,
    required this.group,
    required this.meal,
    required this.servings,
    required this.kcal,
    required this.p,
    required this.c,
    required this.f,
  });

  double get tk => kcal * servings;
  double get tp => p * servings;
  double get tc => c * servings;
  double get tf => f * servings;

  Map<String, dynamic> toJson() => {
        'n': name,
        'g': group,
        'm': meal,
        's': servings,
        'k': kcal,
        'p': p,
        'c': c,
        'f': f,
      };

  factory FoodEntry.fromJson(Map<String, dynamic> j) => FoodEntry(
        name: (j['n'] ?? '').toString(),
        group: (j['g'] ?? 'other').toString(),
        meal: (j['m'] ?? 0).toInt(),
        servings: (j['s'] ?? 1).toDouble(),
        kcal: (j['k'] ?? 0).toDouble(),
        p: (j['p'] ?? 0).toDouble(),
        c: (j['c'] ?? 0).toDouble(),
        f: (j['f'] ?? 0).toDouble(),
      );
}

class DayLog {
  int waterMl = 0;
  int steps = 0; // يدوي
  int autoSteps = 0; // من الحساس
  int pushups = 0;
  int squats = 0;
  int situps = 0;
  int plank = 0; // ثواني
  List<FoodEntry> food = [];

  DayLog();

  int get totalSteps => steps + autoSteps;
  double get kcal => food.fold(0.0, (a, e) => a + e.tk);
  double get protein => food.fold(0.0, (a, e) => a + e.tp);
  double get carbs => food.fold(0.0, (a, e) => a + e.tc);
  double get fat => food.fold(0.0, (a, e) => a + e.tf);

  bool get isEmpty =>
      waterMl == 0 &&
      steps == 0 &&
      autoSteps == 0 &&
      pushups == 0 &&
      squats == 0 &&
      situps == 0 &&
      plank == 0 &&
      food.isEmpty;

  Map<String, dynamic> toJson() => {
        'w': waterMl,
        's': steps,
        'a': autoSteps,
        'pu': pushups,
        'sq': squats,
        'si': situps,
        'pl': plank,
        'f': food.map((e) => e.toJson()).toList(),
      };

  factory DayLog.fromJson(Map<String, dynamic> j) {
    final d = DayLog();
    d.waterMl = (j['w'] ?? 0).toInt();
    d.steps = (j['s'] ?? 0).toInt();
    d.autoSteps = (j['a'] ?? 0).toInt();
    d.pushups = (j['pu'] ?? 0).toInt();
    d.squats = (j['sq'] ?? 0).toInt();
    d.situps = (j['si'] ?? 0).toInt();
    d.plank = (j['pl'] ?? 0).toInt();
    final list = j['f'];
    if (list is List) {
      d.food = list
          .map((e) => FoodEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return d;
  }
}

class Targets {
  final double kcal, protein, carbs, fat;
  final int water, steps, pushups, squats, situps, plank;
  const Targets({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.water,
    required this.steps,
    required this.pushups,
    required this.squats,
    required this.situps,
    required this.plank,
  });
}

const levelNames = ['مبتدئ', 'متوسط', 'محترف'];
const goalNames = ['تنزيل وزن', 'ثبات ولياقة', 'زيادة وتضخيم'];
const activityNames = ['قليل الحركة', 'نشاط خفيف', 'نشاط متوسط', 'نشاط عالي'];
const skinNames = ['دهنية', 'جافة', 'مختلطة', 'عادية', 'حساسة'];

Targets targetsFor(Profile p) {
  final bmr = 10 * p.weight + 6.25 * p.height - 5 * p.age + 5;
  const factors = [1.2, 1.375, 1.55, 1.725];
  const adj = [-500.0, 0.0, 400.0];
  const protPerKg = [2.0, 1.6, 1.8];
  double kcal = bmr * factors[ci(p.activity, 0, 3)] + adj[ci(p.goal, 0, 2)];
  if (kcal < 1500) kcal = 1500;
  kcal = (kcal / 10).round() * 10.0;
  final prot = (p.weight * protPerKg[ci(p.goal, 0, 2)]).roundToDouble();
  final fat = (kcal * 0.27 / 9).roundToDouble();
  var carbs = ((kcal - prot * 4 - fat * 9) / 4).roundToDouble();
  if (carbs < 50) carbs = 50;
  var water = ((p.weight * 35) / 50).round() * 50;
  if (water < 1800) water = 1800;
  if (water > 4500) water = 4500;
  const steps = [5000, 8000, 10000];
  const push = [15, 40, 80];
  const squat = [25, 60, 100];
  const sit = [20, 40, 70];
  const plank = [30, 75, 150];
  final l = ci(p.level, 0, 2);
  return Targets(
    kcal: kcal,
    protein: prot,
    carbs: carbs,
    fat: fat,
    water: water,
    steps: steps[l],
    pushups: push[l],
    squats: squat[l],
    situps: sit[l],
    plank: plank[l],
  );
}
