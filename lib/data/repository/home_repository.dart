// lib/data/repository/home_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../model/bank_model.dart';

class HomeRepository {
  
  /// 1. دالة جلب بيانات الحساب والسكور والليميت والأقساط
  Future<BankModel> getBankDetails() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.bankDetails}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // إرسال التوكن لـ Laravel Sanctum
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return BankModel.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'فشل في جلب بيانات الحساب البنكي');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر الاتصال بالسيرفر، تأكد من تشغيل الباك إيند');
    }
  }

  /// 2. الدالة الثانية لجلب بيانات الداشبورد المالية
  Future<BankModel> getHomeAndBankData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/user/financial-dashboard'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return BankModel.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? "فشل في جلب البيانات من السيرفر");
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("خطأ في الاتصال بالشبكة: $e");
    }
  }

  /// 3. دالة سداد القسط وإرسال الـ ID إلى لارافل
  Future<bool> payInstallment(int installmentId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/user/pay-installment'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'installment_id': installmentId}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return true; // تم السداد بنجاح وتحديث قاعدة البيانات
      } else {
        throw Exception(data['message'] ?? 'فشل في عملية السداد');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر الاتصال بالسيرفر أثناء السداد: $e');
    }
  }

  /// 4. دالة جلب المنتجات من لارافل (الجديدة) 🛒
  Future<List<dynamic>> getProducts() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/products'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', // نرسله احتياطاً لو الباك إيند يطلبه
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data['data']; // ترجع لستة المنتجات
      } else {
        throw Exception(data['message'] ?? 'فشل في تحميل المنتجات');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('خطأ في الاتصال بالشبكة أثناء جلب المنتجات: $e');
    }
  }

  /// 5. دالة إرسال طلب شراء منتج بالتقسيط (الجديدة) 💸
  Future<bool> purchaseProductWithInstallment({required int productId, required int months}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/user/purchase-installment'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'product_id': productId,
          'months': months, // عدد الأشهر (3، 6، 12 إلخ)
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return true; // تمت العملية وتولدت الأقساط في السيرفر بنجاح
      } else {
        throw Exception(data['message'] ?? 'فشل في إتمام عملية التقسيط، تحقق من الحد الائتماني');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر الاتصال بالسيرفر أثناء طلب التقسيط: $e');
    }
  }
  /// 6. دالة جلب بيانات البروفايل الحقيقية من لارافل
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/user/profile'), // رابط البروفايل في لارافل
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data['data']; // يرجع مصفوفة تحتوي على (name, phone, bank_balance)
      } else {
        throw Exception(data['message'] ?? 'فشل في جلب بيانات الملف الشخصي');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('خطأ في الاتصال بالسيرفر أثناء جلب البروفايل: $e');
    }
  }
}