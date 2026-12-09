import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// مزامنة اختيارية مع Firebase (Auth + Firestore) عبر REST — تعمل على كل المنصات
/// بما فيها ويندوز. لو المفاتيح مش موجودة التطبيق يشتغل أوفلاين بالكامل.
class CloudSync {
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static bool get configured => projectId.isNotEmpty && apiKey.isNotEmpty;

  String? email;
  String? uid;
  String? _refresh;
  String? _idToken;
  DateTime _exp = DateTime.fromMillisecondsSinceEpoch(0);

  bool get signedIn => uid != null && _refresh != null;

  Future<void> loadAuth(SharedPreferences sp) async {
    final s = sp.getString('fitra_auth');
    if (s == null) return;
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      email = j['email'] as String?;
      uid = j['uid'] as String?;
      _refresh = j['refresh'] as String?;
    } catch (_) {}
  }

  Future<void> _saveAuth(SharedPreferences sp) async {
    if (!signedIn) {
      await sp.remove('fitra_auth');
      return;
    }
    await sp.setString(
        'fitra_auth', jsonEncode({'email': email, 'uid': uid, 'refresh': _refresh}));
  }

  String _err(String code) {
    if (code.contains('EMAIL_EXISTS')) return 'البريد ده مسجّل قبل كده، جرّب تسجيل الدخول';
    if (code.contains('INVALID_LOGIN_CREDENTIALS') ||
        code.contains('INVALID_PASSWORD') ||
        code.contains('EMAIL_NOT_FOUND')) {
      return 'البريد أو كلمة المرور غلط';
    }
    if (code.contains('WEAK_PASSWORD')) return 'كلمة المرور ضعيفة (6 حروف على الأقل)';
    if (code.contains('INVALID_EMAIL')) return 'البريد الإلكتروني غير صحيح';
    if (code.contains('OPERATION_NOT_ALLOWED')) {
      return 'فعّل Email/Password من Firebase Authentication';
    }
    return 'حصلت مشكلة: $code';
  }

  /// يرجّع null لو نجح، أو رسالة الخطأ.
  Future<String?> auth(SharedPreferences sp, String mail, String pass,
      {required bool register}) async {
    if (!configured) return 'المزامنة غير مفعّلة في هذه النسخة';
    try {
      final ep = register ? 'signUp' : 'signInWithPassword';
      final r = await http
          .post(
            Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:$ep?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': mail, 'password': pass, 'returnSecureToken': true}),
          )
          .timeout(const Duration(seconds: 20));
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      if (r.statusCode != 200) {
        return _err(((j['error'] ?? {})['message'] ?? 'UNKNOWN').toString());
      }
      email = mail;
      uid = j['localId'] as String;
      _refresh = j['refreshToken'] as String;
      _idToken = j['idToken'] as String;
      _exp = DateTime.now().add(Duration(seconds: int.parse(j['expiresIn'].toString()) - 60));
      await _saveAuth(sp);
      return null;
    } catch (_) {
      return 'مفيش اتصال بالإنترنت';
    }
  }

  Future<void> signOut(SharedPreferences sp) async {
    email = null;
    uid = null;
    _refresh = null;
    _idToken = null;
    await _saveAuth(sp);
  }

  Future<String?> _token() async {
    if (!signedIn) return null;
    if (_idToken != null && DateTime.now().isBefore(_exp)) return _idToken;
    final r = await http
        .post(
          Uri.parse('https://securetoken.googleapis.com/v1/token?key=$apiKey'),
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: 'grant_type=refresh_token&refresh_token=$_refresh',
        )
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    _idToken = j['id_token'] as String;
    _refresh = j['refresh_token'] as String;
    _exp = DateTime.now().add(Duration(seconds: int.parse(j['expires_in'].toString()) - 60));
    return _idToken;
  }

  Uri get _doc => Uri.parse(
      'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/users/$uid');

  Future<bool> upload(Map<String, dynamic> data) async {
    try {
      final t = await _token();
      if (t == null) return false;
      final url = Uri.parse('${_doc.toString()}?updateMask.fieldPaths=data&updateMask.fieldPaths=ts');
      final r = await http
          .patch(
            url,
            headers: {'Authorization': 'Bearer $t', 'Content-Type': 'application/json'},
            body: jsonEncode({
              'fields': {
                'data': {'stringValue': jsonEncode(data)},
                'ts': {'integerValue': '${data['ts'] ?? 0}'},
              }
            }),
          )
          .timeout(const Duration(seconds: 25));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// يرجّع نسخة السحابة أو null لو مفيش/فشل.
  Future<Map<String, dynamic>?> download() async {
    try {
      final t = await _token();
      if (t == null) return null;
      final r = await http
          .get(_doc, headers: {'Authorization': 'Bearer $t'})
          .timeout(const Duration(seconds: 25));
      if (r.statusCode != 200) return null;
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      final s = j['fields']?['data']?['stringValue'];
      if (s is! String) return null;
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
