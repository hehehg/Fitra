# فِطرة 🕌

رفيقك المسلم لـ: سنن الفطرة • اللياقة • الأكل • الماء • العناية والأناقة.
يعمل على أندرويد وآيفون وويندوز، أوفلاين بالكامل، ومزامنة سحابية اختيارية عبر Firebase (Firestore مجاني).

## التحميل
افتح تبويب **Releases** في الريبو: كل تعديل (Commit) يبني نسخة جديدة تلقائيًا:
- `Fitra-Android.apk` — أندرويد
- `Fitra-Windows.zip` — ويندوز (فك الضغط وشغّل `fitra_app.exe`)
- `Fitra-iOS-unsigned.ipa` — آيفون (غير موقّع؛ يتثبّت عبر AltStore أو Sideloadly)

## تفعيل المزامنة (اختياري)
1. أنشئ مشروعًا في Firebase (الخطة المجانية Spark).
2. من Authentication فعّل **Email/Password**.
3. من Firestore Database أنشئ قاعدة بيانات، ثم في Rules الصق:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```
4. في GitHub: Settings ← Secrets and variables ← Actions ← New repository secret، وأضف:
   - `FIREBASE_PROJECT_ID` (معرّف المشروع)
   - `FIREBASE_API_KEY` (من Project settings ← Web API Key)
5. أي Commit جديد هيبني نسخة فيها المزامنة.
