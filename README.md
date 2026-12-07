# جمهورنا ⚽

تطبيق كورة مصري (Flutter): الرئيسية، الماتشات، الجدول (ترتيب/هدافين/أسيست)، الجماهير (ترتيب + تحدي الأسبوع + بطاقة المشجع)، الأخبار، الإعدادات.

## التشغيل

1. ثبّت Flutter (النسخة 3.27 أو أحدث).
2. جوه فولدر المشروع شغّل أمر واحد يولّد فولدرات أندرويد وiOS (مش هيمسح ملفاتك):

   ```
   flutter create --project-name gomhoorna --org com.yourname .
   ```
3. أضف صلاحية الإنترنت في `android/app/src/main/AndroidManifest.xml` (قبل وسم `<application`)، من غيرها نسخة الـ release مش هتجيب داتا:

   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
4. ```
   flutter pub get
   dart run flutter_launcher_icons
   ```
   التاني بيحط لوجو جمهورنا كأيقونة للتطبيق.
5. هات مفتاح من [api-sports.io](https://api-football.com) وشغّل:

   ```
   flutter run --dart-define=API_FOOTBALL_KEY=مفتاحك
   ```

لحد هنا التطبيق شغال، والجماهير بتتخزن محلي على الموبايل. الخطوات الجاية بتخلّيها أونلاين.

## ربط Firebase (الجماهير أونلاين)

1. في [Firebase Console](https://console.firebase.google.com) اعمل مشروع جديد.
2. **Authentication ← Sign-in method ← Anonymous** فعّلها.
3. **Firestore Database** اعمل قاعدة بيانات (Production mode).
4. افتح تاب **Rules** وانسخ جواه محتوى ملف `firestore.rules` اللي في المشروع، واضغط Publish.
5. ثبّت الأداة وربط المشروع (بتكتب ملف `lib/firebase_options.dart` فوق المؤقت):

   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
6. شغّل التطبيق تاني. من **الإعدادات** هتلاقي سطر "الجماهير: أونلاين ☁️". لو لسه مكتوب "محلي" يبقى Firebase مش متظبط صح.

الهيكل في Firestore: `users/{uid}` (اسمك وفريقك وتشجيعاتك)، و`teams/{اسم الفريق}` (إجمالي وأصوات الأسبوع)، و`fixtures/{id}` (عدّادات التوقعات).

القواعد الحالية مناسبة للتجربة. أي حد معاه نسخة التطبيق يقدر يبعت تشجيعة بدون ما يضغط الزرار فعلاً، فلو التطبيق كبر انقل الزيادة لـ Cloud Function.

## لازم تعرفه

- **الداتا**: الباقة المجانية في API-Football بتدي مواسم قديمة بس. عشان الماتشات والجداول الحالية محتاج باقة مدفوعة. تقدر تبدّل المصدر من `lib/api.dart` بس.
- **أرقام البطولات** (`leagues` في `lib/api.dart`): الدوري المصري 233 وكأس مصر 714 على حسب معلوماتي. اتأكد منها من لوحة التحكم عندهم.
- **أسماء الفرق بالعربي**: في `lib/team_names.dart`. الاسم لازم يطابق اللي الـ API بيرجعه، وأي فريق مش موجود بيظهر بالإنجليزي. زوّد عليه براحتك. أسماء اللاعبين بتفضل بالإنجليزي.
- **الأخبار**: من Google News RSS ومش محتاجة مفتاح.
- **اللوجو**: `assets/logo.png` (1024×1024). غيّره بصورتك وشغّل أمر الأيقونات تاني.
- **الاسم**: `appName` في `lib/widgets.dart`، وغيّر `android:label` في AndroidManifest وCFBundleDisplayName في iOS.
