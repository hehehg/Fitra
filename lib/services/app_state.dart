import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../models.dart';
import 'cloud_sync.dart';

class AppState extends ChangeNotifier {
  Profile profile = Profile();
  final Map<String, DayLog> days = {};
  final Map<String, String> sunnahLast = {};
  DateTime updated = DateTime.fromMillisecondsSinceEpoch(0);
  final CloudSync cloud = CloudSync();
  String syncMsg = '';
  bool syncing = false;

  SharedPreferences? _sp;
  Timer? _saveT;
  Timer? _cloudT;
  StreamSubscription<StepCount>? _stepSub;
  bool stepsLive = false;

  Targets get t => targetsFor(profile);

  // ---------- الأيام ----------
  DayLog log([DateTime? d]) =>
      days.putIfAbsent(dayKey(d ?? DateTime.now()), () => DayLog());

  DayLog logOf(DateTime d) => days[dayKey(d)] ?? DayLog();

  DateTime daysAgo(int n) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: n));
  }

  // ---------- التقدم ----------
  double workoutScore(DayLog l) {
    final x = t;
    final parts = [
      l.pushups / x.pushups,
      l.squats / x.squats,
      l.situps / x.situps,
      l.plank / x.plank,
    ].map((e) => cd(e, 0.0, 1.0));
    return parts.fold(0.0, (a, b) => a + b) / 4;
  }

  double foodScore(DayLog l) {
    if (l.food.isEmpty) return 0;
    final diff = (l.kcal - t.kcal).abs() / t.kcal;
    return cd(1 - diff, 0.0, 1.0);
  }

  double scoreOf(DayLog l) {
    final x = t;
    final water = cd(l.waterMl / x.water, 0.0, 1.0);
    final steps = cd(l.totalSteps / x.steps, 0.0, 1.0);
    return (water + steps + workoutScore(l) + foodScore(l)) / 4;
  }

  int get streak {
    var n = 0;
    for (var i = 0; i < 365; i++) {
      final l = logOf(daysAgo(i));
      if (scoreOf(l) >= 0.5) {
        n++;
      } else if (i != 0) {
        break;
      }
    }
    return n;
  }

  // ---------- السنن ----------
  int? sinceDone(String id) {
    final s = sunnahLast[id];
    if (s == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(parseDay(s)).inDays;
  }

  bool isDue(SunnahItem i) {
    final d = sinceDone(i.id);
    return d == null || d >= i.every;
  }

  List<SunnahItem> get dueSunnah => sunnahItems.where(isDue).toList();

  double get sunnahScore {
    final ok = sunnahItems.where((i) => !isDue(i)).length;
    return ok / sunnahItems.length;
  }

  void markSunnah(String id) {
    sunnahLast[id] = dayKey(DateTime.now());
    touch();
  }

  void unmarkSunnah(String id) {
    sunnahLast.remove(id);
    touch();
  }

  // ---------- الإضافات ----------
  void addWater(int ml) {
    final l = log();
    l.waterMl = ci(l.waterMl + ml, 0, 20000);
    touch();
  }

  void addSteps(int n) {
    final l = log();
    l.steps = ci(l.steps + n, 0, 200000);
    touch();
  }

  void addEx(String k, int n) {
    final l = log();
    int c(int v) => ci(v + n, 0, 5000);
    switch (k) {
      case 'push':
        l.pushups = c(l.pushups);
        break;
      case 'squat':
        l.squats = c(l.squats);
        break;
      case 'sit':
        l.situps = c(l.situps);
        break;
      case 'plank':
        l.plank = c(l.plank);
        break;
    }
    touch();
  }

  void addFood(FoodEntry e) {
    log().food.add(e);
    touch();
  }

  void removeFood(FoodEntry e) {
    log().food.remove(e);
    touch();
  }

  void changed() => touch();

  // ---------- الحفظ ----------
  Map<String, dynamic> toJson() => {
        'v': 1,
        'ts': updated.millisecondsSinceEpoch,
        'profile': profile.toJson(),
        'days': {
          for (final e in days.entries)
            if (!e.value.isEmpty) e.key: e.value.toJson()
        },
        'sunnah': sunnahLast,
      };

  void applyJson(Map<String, dynamic> j) {
    profile = Profile.fromJson(Map<String, dynamic>.from(j['profile'] ?? {}));
    days.clear();
    final d = j['days'];
    if (d is Map) {
      d.forEach((k, v) {
        days[k.toString()] = DayLog.fromJson(Map<String, dynamic>.from(v as Map));
      });
    }
    sunnahLast.clear();
    final s = j['sunnah'];
    if (s is Map) {
      s.forEach((k, v) => sunnahLast[k.toString()] = v.toString());
    }
    updated = DateTime.fromMillisecondsSinceEpoch((j['ts'] ?? 0).toInt());
  }

  Future<void> load() async {
    _sp = await SharedPreferences.getInstance();
    final s = _sp!.getString('fitra_v1');
    if (s != null) {
      try {
        applyJson(jsonDecode(s) as Map<String, dynamic>);
      } catch (_) {}
    }
    await cloud.loadAuth(_sp!);
    _initSteps();
    if (cloud.signedIn) syncNow(silent: true);
  }

  void touch() {
    updated = DateTime.now();
    notifyListeners();
    _saveT?.cancel();
    _saveT = Timer(const Duration(milliseconds: 600), () async {
      await _sp?.setString('fitra_v1', jsonEncode(toJson()));
    });
    if (cloud.signedIn) {
      _cloudT?.cancel();
      _cloudT = Timer(const Duration(seconds: 20), () => cloud.upload(toJson()));
    }
  }

  Future<void> resetAll() async {
    days.clear();
    sunnahLast.clear();
    profile = Profile();
    updated = DateTime.now();
    await _sp?.setString('fitra_v1', jsonEncode(toJson()));
    notifyListeners();
  }

  // ---------- السحابة ----------
  Future<String?> login(String mail, String pass, {required bool register}) async {
    syncing = true;
    notifyListeners();
    final err = await cloud.auth(_sp!, mail.trim(), pass, register: register);
    if (err == null) await syncNow(silent: true);
    syncing = false;
    notifyListeners();
    return err;
  }

  Future<void> logout() async {
    await cloud.signOut(_sp!);
    syncMsg = '';
    notifyListeners();
  }

  /// يقارن آخر تعديل: الأحدث يكسب.
  Future<void> syncNow({bool silent = false}) async {
    if (!cloud.signedIn) return;
    syncing = true;
    if (!silent) notifyListeners();
    final remote = await cloud.download();
    final rts = remote == null ? 0 : (remote['ts'] ?? 0).toInt() as int;
    if (remote != null && rts > updated.millisecondsSinceEpoch) {
      applyJson(remote);
      await _sp?.setString('fitra_v1', jsonEncode(toJson()));
      syncMsg = 'تم استرجاع بياناتك من السحابة';
    } else {
      final ok = await cloud.upload(toJson());
      syncMsg = ok ? 'تم حفظ نسخة في السحابة' : 'تعذّرت المزامنة (هنحاول تاني)';
    }
    syncing = false;
    notifyListeners();
  }

  // ---------- عدّاد الخطوات ----------
  String _pedDay = '';
  int _pedBase = 0;
  int _pedLast = 0;

  Future<void> _initSteps() async {
    if (kIsWeb) return;
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    try {
      _pedDay = _sp?.getString('ped_day') ?? '';
      _pedBase = _sp?.getInt('ped_base') ?? 0;
      _pedLast = _sp?.getInt('ped_last') ?? 0;
      if (Platform.isAndroid) {
        final st = await Permission.activityRecognition.request();
        if (!st.isGranted) return;
      }
      _stepSub = Pedometer.stepCountStream.listen(
        _onStep,
        onError: (_) {},
        cancelOnError: false,
      );
      stepsLive = true;
    } catch (_) {
      stepsLive = false;
    }
  }

  void _onStep(StepCount e) {
    final today = dayKey(DateTime.now());
    final raw = e.steps;
    if (_pedDay != today) {
      _pedDay = today;
      _pedBase = raw;
    } else if (raw < _pedLast) {
      _pedBase = 0; // إعادة تشغيل الجهاز
    }
    _pedLast = raw;
    _sp?.setString('ped_day', _pedDay);
    _sp?.setInt('ped_base', _pedBase);
    _sp?.setInt('ped_last', _pedLast);
    final v = raw - _pedBase;
    final l = log();
    if (v >= 0 && v != l.autoSteps) {
      l.autoSteps = v;
      touch();
    }
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    _saveT?.cancel();
    _cloudT?.cancel();
    super.dispose();
  }
}
