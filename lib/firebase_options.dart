// ملف مؤقت. لما تشغّل `flutterfire configure` هيتكتب فوقه بإعدادات مشروعك.
// لحد وقتها التطبيق بيشتغل في الوضع المحلي (من غير Firebase).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Firebase مش متظبط. شغّل: flutterfire configure');
}
