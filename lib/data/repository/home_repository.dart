// lib/data/repository/home_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:installment/features/home/data/model/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../model/bank_model.dart';

class HomeRepository {
  /// 1. دالة جلب بيانات الحساب والبنك (محدثة لحفظ الـ user_id تلقائياً في الكاش غصب)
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
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final bankModel = BankModel.fromJson(data);

        // 🌟 حركة إنقاذ ذكية: حفظ الـ user_id فوراً في الكاش لتغذية دالة الشراء تلقائياً بمجرد فتح الصفحة
        await prefs.setInt('user_id', bankModel.userId);

        return bankModel;
      } else {
        throw Exception(data['message'] ?? 'فشل في جلب بيانات الحساب البنكي');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر الاتصال بالسيرفر، تأكد من تشغيل الباك إيند');
    }
  }

  /// 2. دالة مكررة تم توجيهها لنفس المسار الصحيح لضمان عدم كسر الـ Bloc
  Future<BankModel> getHomeAndBankData() async {
    return await getBankDetails();
  }

  /// 3. دالة سداد القسط وتعديل الرابط ليطابق لارافل عبر الثوابت
  Future<bool> payInstallment(int installmentId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.payInstallment}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'installment_id': installmentId}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception(data['message'] ?? 'فشل في عملية السداد');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر الاتصال بالسيرفر أثناء السداد: $e');
    }
  }

  /// 4. دالة جلب المنتجات المحدثة مع إصلاح روابط الصور 🛒
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.products}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<dynamic> rawProducts = [];

        if (data is List) {
          rawProducts = data;
        } else if (data is Map && data.containsKey('products')) {
          rawProducts = data['products'];
        } else if (data is Map && data.containsKey('data')) {
          rawProducts = data['data'];
        } else {
          throw Exception('هيكلية بيانات المنتجات غير مدعومة');
        }

        return rawProducts.map((jsonItem) {
          Map<String, dynamic> item = Map<String, dynamic>.from(jsonItem);

          if (item['image_url'] != null) {
            String originalUrl = item['image_url'].toString();
            if (originalUrl.contains('127.0.0.1') ||
                originalUrl.contains('localhost')) {
              item['image_url'] = originalUrl
                  .replaceAll('127.0.0.1', '10.0.2.2')
                  .replaceAll('localhost', '10.0.2.2');
            }
          }

          return ProductModel.fromJson(item);
        }).toList();
      } else {
        throw Exception(data['message'] ?? 'فشل في تحميل المنتجات');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('خطأ في الاتصال بالشبكة أثناء جلب المنتجات: $e');
    }
  }

  /// 5. دالة الشراء بعد تأمين قراءة الـ user_id بكافة الأشكال الممكنة 🛠️
  Future<bool> purchaseProductWithInstallment({
    required int productId,
    required int months,
    int? userId,
    double downPayment = 0.0,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        throw Exception('جلسة الدخول انتهت، يرجى تسجيل الدخول مجدداً');
      }

      // البحث عن الـ معرف بكافة الأشكال والمسميات المحتملة داخل الكاش لضمان عدم الفشل
      int finalUserId =
          userId ??
          prefs.getInt('user_id') ??
          int.tryParse(prefs.getString('user_id') ?? '') ??
          prefs.getInt('id') ??
          int.tryParse(prefs.getString('id') ?? '0') ??
          0;

      if (finalUserId == 0) {
        throw Exception(
          'لم يتم التعرف على معرّف المستخدم، يرجى إعادة تسجيل الدخول لتحديث بياناتك',
        );
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/purchase'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'product_id': productId,
          'user_id': finalUserId,
          'installment_plan': months,
          'down_payment': downPayment,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return true;
      } else {
        throw Exception(data['message'] ?? 'فشل في إتمام عملية التقسيط');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('تعذر الاتصال بالسيرفر أثناء طلب التقسيط: $e');
    }
  }

  /// 6. دالة جلب بيانات البروفايل المحدثة
  Future<Map<String, dynamic>> getUserProfile() async {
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
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final bankData = data['bank'] is Map ? data['bank'] : data;

        return {
          'name': data['user']?['name'] ?? 'عمار ياسر',
          'phone':
              data['user']?['phone_number'] ?? data['user']?['phone'] ?? '',
          'bank_balance':
              data['remaining_total'] ??
              bankData?['balance'] ??
              bankData?['bank_balance'] ??
              0,
        };
      } else {
        throw Exception(data['message'] ?? 'فشل في جلب بيانات الملف الشخصي');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('خطأ في الاتصال بالسيرفر أثناء جلب البروفايل: $e');
    }
  }
}
