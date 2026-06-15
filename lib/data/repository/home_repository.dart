// lib/data/repository/home_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../model/bank_model.dart';

class HomeRepository {
  
  /// 1. دالة جلب بيانات الحساب والسكور والليميت والأقساط (باستخدام الرابط المعتمد في الثوابت)
  Future<BankModel> getBankDetails() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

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
}