class AppConstants {
  // الرابط الأساسي للـ API
  // استخدم 10.0.2.2 إذا كنت تستخدم محاكي أندرويد
  static const String baseUrl = 'http://172.16.28.104:8000/api';

  // روابط فرعية (Endpoints) - لتسهيل الوصول إليها
  static const String login = '/login';
  // static const String register = '/register';
  static const String bankDetails = '/bank-details';
  static const String payInstallment = '/pay-installment';
  static const String products = '/products';
 // static const String bankDetails = '/bank-details'; // تأكد إن هذا نفس الـ Route في لارافل
}