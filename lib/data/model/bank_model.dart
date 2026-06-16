import '../../features/home/data/model/installment_model.dart';

class BankModel {
  final double limit;
  final double balance;
  final List<InstallmentModel> installments; 
  final List<dynamic> products; // 👈 1. أضفنا حقل المنتجات هنا ديناميكياً

  BankModel({
    required this.limit,
    required this.balance,
    this.installments = const [],
    this.products = const [], // 👈 2. جعلناها اختيارية مصفوفة فارغة عشان ما تضرب في أي مكان ثاني
  });

  factory BankModel.fromJson(Map<String, dynamic> json) {
    // جلب مصفوفة الأقساط وتحويلها بأمان
    var list = json['installments'] as List? ?? [];
    List<InstallmentModel> installmentList = list
        .map((i) => InstallmentModel.fromJson(i as Map<String, dynamic>))
        .toList();

    // 👈 3. جلب مصفوفة المنتجات القادمة من الباك إيند بأمان
    var productList = json['products'] as List? ?? [];

    return BankModel(
      // تحويل القيم إلى double بأمان منعاً لخطأ الـ type 'int' is not a subtype of type 'double'
      limit: double.tryParse(json['credit_limit']?.toString() ?? '0') ?? 0.0,
      balance: double.tryParse(json['bank_balance']?.toString() ?? '0') ?? 0.0,
      installments: installmentList, 
      products: productList, // 👈 4. تمرير المنتجات للـ Constructor
    );
  }
}