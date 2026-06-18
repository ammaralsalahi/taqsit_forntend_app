import 'package:flutter/material.dart';
import '../../../../data/repository/home_repository.dart';
import '../../data/model/product_model.dart'; // 🌟 استيراد الموديل لضمان قراءة الحقول صراحة

class ProductDetailsPage extends StatefulWidget {
  final ProductModel? product; // 🌟 تعديل النوع من dynamic إلى ProductModel
  const ProductDetailsPage({super.key, required this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final HomeRepository _repository = HomeRepository();
  int _selectedMonths = 3; // افتراضياً التقسيط على 3 أشهر
  bool _isLoading = false;

  // 🚀 دالة تفعيل الشراء والربط مع الباك إيند
  void _handlePurchase() async {
    if (widget.product == null) return;

    setState(() => _isLoading = true);
    try {
      // تحويل الـ id إلى int لأن الـ Repository ولاراڤيل يتوقعون معرّف رقمي للمنتج
      final int intProductId = int.tryParse(widget.product!.id) ?? 0;

      // 🌟 تمرير downPayment متوافقاً مع الدالة الجديدة بالـ Repository
      bool success = await _repository.purchaseProductWithInstallment(
        productId: intProductId,
        months: _selectedMonths,
        downPayment: 0.0, // القيمة الافتراضية للدفعة المقدمة لمنع كسر الطلب
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تمت عملية الشراء وتوليد جدول الأقساط بنجاح!',
              style: TextStyle(fontFamily: 'cairo'),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Erالعودة للرئيسية وتحديث البيانات تلقائياً
      }
    } catch (e) {
      if (mounted) {
        // 🌟 هنا ستعرض رسالة الباك إيند الحقيقية بالملي (مثال: المبلغ المطلوب يتجاوز سقف الائتمان...)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll('Exception: ', ''),
              style: const TextStyle(fontFamily: 'cairo'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // إذا كان المنتج فارغاً لأي سبب أثناء تحضير الواجهة
    if (widget.product == null) {
      return const Scaffold(
        body: Center(child: Text('بيانات المنتج غير متوفرة')),
      );
    }

    final product = widget.product!;
    // حساب القسط الشهري بناءً على السعر الصحيح من الموديل
    double monthlyInstallment = (product.price / _selectedMonths);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            product.name,
            style: const TextStyle(
              fontFamily: 'cairo',
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عرض الصورة المحدثة والرابط المصلح بالكامل
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: product.image.isNotEmpty
                        ? NetworkImage(product.image)
                        : const AssetImage('assets/images/placeholder.png')
                              as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                product.name,
                style: const TextStyle(
                  fontFamily: 'cairo',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${product.price} ريال',
                style: const TextStyle(
                  fontFamily: 'cairo',
                  fontSize: 18,
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (product.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  product.description,
                  style: const TextStyle(
                    fontFamily: 'cairo',
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],

              const SizedBox(height: 16),
              const Text(
                'خطة التقسيط المناسبة لك:',
                style: TextStyle(
                  fontFamily: 'cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // أزرار اختيار مدة التقسيط
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [3, 6, 12].map((months) {
                  return ChoiceChip(
                    label: Text(
                      '$months أشهر',
                      style: const TextStyle(fontFamily: 'cairo'),
                    ),
                    selected: _selectedMonths == months,
                    selectedColor: Colors.deepOrange,
                    labelStyle: TextStyle(
                      color: _selectedMonths == months
                          ? Colors.white
                          : Colors.black,
                    ),
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedMonths = months);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),
              Card(
                color: Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    // 🛠️ تم تعديلها هنا إلى child بشكل صحيح ونظيف غصب!
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'القسط الشهري التقريبي:',
                        style: TextStyle(fontFamily: 'cairo', fontSize: 15),
                      ),
                      Text(
                        '${monthlyInstallment.toStringAsFixed(2)} ريال / شهر',
                        style: const TextStyle(
                          fontFamily: 'cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // زر تفعيل العملية والمربوط بالباك إيند غصب 🛒
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isLoading ? null : _handlePurchase,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'طلب شراء بالتقسيط الفوري',
                          style: TextStyle(
                            fontFamily: 'cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
