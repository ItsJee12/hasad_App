import 'package:shared_preferences/shared_preferences.dart';

/// خدمة تخزين محلية لحالة إتمام شاشات التعريف بالتطبيق (Onboarding).
class OnboardingStorage {
  OnboardingStorage._();

  static const String _completedKey = 'onboarding_completed';

  /// التحقق مما إذا كان المستخدم قد أتمّ أو تخطّى شاشات التعريف سابقاً.
  static Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey) ?? false;
  }

  /// حفظ حالة إتمام شاشات التعريف حتى لا تظهر في المرات القادمة.
  static Future<void> markCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
  }
}
