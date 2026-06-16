import 'package:flutter/material.dart';
import '../../../../data/repository/home_repository.dart';

class ProductDetailsPage extends StatefulWidget {
  final dynamic product;
  const ProductDetailsPage({super.key, required this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final HomeRepository _repository = HomeRepository();
  int _selectedMonths = 3; // افتراضياً التقسيط على 3 أشهر
  bool _isLoading = false;

  void _handlePurchase() async {
    setState(() => _isLoading = true);
    try {
      bool success = await _repository.purchaseProductWithInstallment(
        productId: widget.product['id'],
        months: _selectedMonths,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تمت عملية الشراء وتوليد جدول الأقساط بنجاح!', style: TextStyle(fontFamily: 'cairo')),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // العودة للرئيسية بعد النجاح
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', ''), style: const TextStyle(fontFamily: 'cairo')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    double monthlyInstallment = (product['price'] / _selectedMonths);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(product['name'] ?? 'تفاصيل المنتج', style: const TextStyle(fontFamily: 'cairo', fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(product['image_url'] ?? 'https://via.placeholder.com/150'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(product['name'] ?? '', style: const TextStyle(fontFamily: 'cairo', fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('${product['price']} ريال', style: const TextStyle(fontFamily: 'cairo', fontSize: 18, color: Colors.deepOrange, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('خطة التقسيط المناسبة لك:', style: const TextStyle(fontFamily: 'cairo', fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              
              // أزرار اختيار مدة التقسيط
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [3, 6, 12].map((months) {
                  return ChoiceChip(
                    label: Text('$months أشهر', style: const TextStyle(fontFamily: 'cairo')),
                    selected: _selectedMonths == months,
                    selectedColor: Colors.deepOrange,
                    labelStyle: TextStyle(color: _selectedMonths == months ? Colors.white : Colors.black),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('القسط الشهري التقريبي:', style: const TextStyle(fontFamily: 'cairo', fontSize: 15)),
                      Text('${monthlyInstallment.toStringAsFixed(2)} ريال / شهر', style: const TextStyle(fontFamily: 'cairo', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              
              // زر تفعيل العملية في الباك إيند
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isLoading ? null : _handlePurchase,
                  child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('طلب شراء بالتقسيط الفوري', style: TextStyle(fontFamily: 'cairo', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}