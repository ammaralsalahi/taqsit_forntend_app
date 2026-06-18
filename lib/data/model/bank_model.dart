// lib/data/model/bank_model.dart

class BankModel {
  final int id;
  final int userId;
  final double balance;
  final double creditLimit;
  final double remainingTotal;
  final List<InstallmentItem> installments; // 🌟 قائمة الأقساط الحقيقية

  BankModel({
    required this.id,
    required this.userId,
    required this.balance,
    required this.creditLimit,
    required this.remainingTotal,
    required this.installments,
  });

  factory BankModel.fromJson(Map<String, dynamic> json) {
    // جلب كائن البنك الداخلي إن وجد (لأن سيرفرك أحياناً يلف الحقول داخل كائن 'bank')
    final bankData = json['bank'] is Map ? json['bank'] : json;

    // استخراج قائمة الأقساط بشكل آمن تماماً حسب مسميات لاراڤيل
    List<dynamic> rawInstallments = [];
    if (json['installments'] is List) {
      rawInstallments = json['installments'];
    } else if (bankData['installments'] is List) {
      rawInstallments = bankData['installments'];
    } else if (json['data'] is Map && json['data']['installments'] is List) {
      rawInstallments = json['data']['installments'];
    }

    return BankModel(
      id: int.tryParse(bankData['id']?.toString() ?? '0') ?? 0,
      userId: int.tryParse(bankData['user_id']?.toString() ?? '0') ?? 0,
      balance: double.tryParse(bankData['balance']?.toString() ?? '0.0') ?? 0.0,
      creditLimit: double.tryParse(bankData['credit_limit']?.toString() ?? '0.0') ?? 0.0,
      // قراءة الـ remaining_total من الحقل المباشر أو البنك
      remainingTotal: double.tryParse(json['remaining_total']?.toString() ?? bankData['remaining_total']?.toString() ?? '0.0') ?? 0.0,
      
      // تحويل الأقساط إلى الموديل الفرعي لمنع ظهور واجهة فارغة
      installments: rawInstallments.map((item) => InstallmentItem.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}

// 🌟 الموديل الفرعي لكل قسط قادم من لاراڤيل بعد إضافة الصورة
class InstallmentItem {
  final int id;
  final int purchaseId;
  final double amount;
  final String dueDate;
  final String status; // 'paid' أو 'unpaid' أو 'pending'
  final String? image; // 🌟 الحقل الجديد لاستقبال الصورة من قاعدة البيانات غصب

  InstallmentItem({
    required this.id,
    required this.purchaseId,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.image, // 🌟 تمرير الحقل في الـ Constructor
  });

  factory InstallmentItem.fromJson(Map<String, dynamic> json) {
    return InstallmentItem(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      purchaseId: int.tryParse(json['purchase_id']?.toString() ?? json['product_id']?.toString() ?? '0') ?? 0,
      amount: double.tryParse(json['amount']?.toString() ?? json['installment_amount']?.toString() ?? '0.0') ?? 0.0,
      dueDate: json['due_date']?.toString() ?? json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'unpaid',
      // 🌟 فحص وقراءة حقل الصورة بشكل آمن (يدعم لو كان المفتاح اسمه image أو photo في الـ API)
      image: json['image']?.toString() ?? json['photo']?.toString(),
    );
  }

  // دالة مساعدة لمعرفة هل القسط مدفوع أم لا لعرض الأيقونة المناسبة في الواجهة
  bool get isPaid => status.toLowerCase() == 'paid' || status == '1';
}