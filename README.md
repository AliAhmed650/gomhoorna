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
   flutter run --dart-define=API_FOOTBALL_KEY=مفتاحك --dart-define=FOOTBALL_DATA_KEY=مفتاح_football_data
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
- **اللوجو**: `assets/logo.png` (أيقونة 1024×1024) و`assets/logo_banner.png` (اللوجو الأفقي في الهيدر). الاتنين مقصوصين من صورة الإعلان بدقة محدودة. لو عندك ملف اللوجو الأصلي بخلفية شفافة، بدّلهم وشغّل أمر الأيقونات تاني.
- **الاسم**: `appName` في `lib/widgets.dart`، وغيّر `android:label` في AndroidManifest وCFBundleDisplayName في iOS.


## football-data.org (الدوريات الأوروبية بالموسم الحالي مجانًا)
- سجّل على football-data.org واخد المفتاح المجاني (بيجيلك على الإيميل)، وحطه في `FOOTBALL_DATA_KEY`.
- الدوريات الأوروبية الخمسة + دوري الأبطال بتتجاب منه، والمصري والأفريقي لسه من API-Football.
- لو مفيش مفتاح، كل حاجة بترجع لـ API-Football.
- حدود: 10 طلبات في الدقيقة، النتايج متأخرة شوية، الأسيست بيظهر بس لأعلى 50 هداف.
- بعد التعديل شغّل `flutter pub get` (أضفنا flutter_svg لشعارات الفرق).

## نسخة الويب (للآيفون) + السيرفر الوسيط
1. **السيرفر الوسيط:** في `worker/`. على dash.cloudflare.com ← Workers & Pages ← Create ← Hello World ← Deploy، بعدين Edit code والصق `worker.js`. من Settings ← Variables and Secrets ضيف Secret اسمه `AF_KEY` (مفتاح API-Football) وSecret اسمه `FD_KEY` (مفتاح football-data). الرابط شكله `https://gomhoorna-proxy.xxx.workers.dev`.
2. **تجربة محلية:** `flutter run -d chrome --dart-define=PROXY_URL=الرابط --dart-define=SEASON=2024`
3. **النشر:** على GitHub: Settings ← Pages ← Source = GitHub Actions. وSettings ← Secrets and variables ← Actions ← Variables: ضيف `PROXY_URL`. بعد أي push على main الموقع بيتبني لوحده على `https://اسمك.github.io/gomhoorna/`.
4. **على الآيفون:** افتح الرابط في Safari ← مشاركة ← Add to Home Screen.
5. الـ APK برضه ممكن يستخدم `PROXY_URL` بدل المفاتيح فتتشال من جوه التطبيق.
