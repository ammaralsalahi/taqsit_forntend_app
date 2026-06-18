// lib/features/home/presentation/pages/installments_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installment/core/theme/app_colors.dart';
import 'package:installment/data/model/bank_model.dart';
import '../../../../data/repository/home_repository.dart';
import '../../bloc/home_bloc.dart';

class InstallmentsPage extends StatelessWidget {
  const InstallmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // 🌟 محاذاة عربية صحيحة بالملي
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFF8F9FA), // خلفية ناعمة متناسقة
          appBar: AppBar(
            title: const Text(
              "سجل الأقساط والمالية",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontFamily: 'cairo',
                fontSize: 18,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            bottom: const TabBar(
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blue,
              tabs: [
                Tab(
                  child: Text(
                    "الأقساط المتبقية",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'cairo',
                    ),
                  ),
                ),
                Tab(
                  child: Text(
                    "الأقساط المدفوعة",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'cairo',
                    ),
                  ),
                ),
              ],
            ),
          ),
          body: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              if (state is HomeLoading || state is HomeInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.blue),
                );
              }

              if (state is HomeLoaded) {
                final bankBalance = state.bankData.balance;
                final creditLimit = state.bankData.creditLimit;

                // تصفية ذكية ومرنة تدعم كل أنواع ردود لارافل (String, int, bool)
                final activeInstallments = state.bankData.installments.where((
                  i,
                ) {
                  final statusStr = i.status.toLowerCase();
                  return statusStr == 'unpaid' ||
                      statusStr == '0' ||
                      i.isPaid == false;
                }).toList();

                final paidInstallments = state.bankData.installments.where((i) {
                  final statusStr = i.status.toLowerCase();
                  return statusStr == 'paid' ||
                      statusStr == '1' ||
                      i.isPaid == true;
                }).toList();

                return Column(
                  children: [
                    // كرت المحفظة الأزرق الفخم (الـ Gradient)
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.blueAccent, Colors.blue],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "الرصيد المتاح في الحساب",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontFamily: 'cairo',
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    "${bankBalance.toStringAsFixed(2)} ريال",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'cairo',
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(
                                Icons.account_balance_wallet,
                                color: Colors.white,
                                size: 40,
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white30, height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "إجمالي الحد الائتماني:",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontFamily: 'cairo',
                                ),
                              ),
                              Text(
                                "${creditLimit.toStringAsFixed(2)} ريال",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'cairo',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // عرض القوائم الحقيقية المفلترة صراحة
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildInstallmentList(
                            context,
                            activeInstallments,
                            isActive: true,
                          ),
                          _buildInstallmentList(
                            context,
                            paidInstallments,
                            isActive: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              if (state is HomeError) {
                return Center(
                  child: Text(
                    "خطأ في جلب بيانات لارافل: ${state.message}",
                    style: const TextStyle(
                      fontFamily: 'cairo',
                      color: Colors.red,
                    ),
                  ),
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInstallmentList(
    BuildContext context,
    List<InstallmentItem> installments, {
    required bool isActive,
  }) {
    if (installments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              "لا توجد أقساط مسجلة حالياً",
              style: TextStyle(
                fontFamily: 'cairo',
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: installments.length,
      itemBuilder: (context, index) {
        final item = installments[index];
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 🌟 القسم الأيمن: صورة القسط + تفاصيل العملية والزر
              Expanded(
                child: Row(
                  children: [
                    // 🖼️ استخدام Image.network بشكل صريح لمنع خطأ AssetImage القديم غصب
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item.image != null && item.image!.startsWith('http')
                            ? item.image!
                            : 'http://172.16.29.54:8000/storage/${item.image ?? "default.jpg"}',
                        width: 55,
                        height: 55,
                        fit: BoxFit.cover,
                        // حماية حتمية ضد روابط الداتابيز المكسورة أو خطأ الـ 403
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 55,
                            height: 55,
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 24,
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            width: 55,
                            height: 55,
                            alignment: Alignment.center,
                            child: const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.blue,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12), // مسافة فاصلة
                    // تفاصيل العملية المالية والزر
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${item.amount.toStringAsFixed(2)} ريال",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                              fontFamily: 'cairo',
                            ),
                          ),
                          const SizedBox(height: 6),
                          isActive
                              ? ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepOrange,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    minimumSize: const Size(90, 32),
                                  ),
                                  onPressed: () async {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "جاري معالجة عملية السداد...",
                                          style: TextStyle(fontFamily: 'cairo'),
                                        ),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );

                                    try {
                                      bool isPaid = await HomeRepository()
                                          .payInstallment(item.id);

                                      if (isPaid && context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "🎉 تم سداد القسط بنجاح وتحديث حسابك البنكي",
                                              style: TextStyle(
                                                fontFamily: 'cairo',
                                              ),
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        context.read<HomeBloc>().add(
                                          FetchHomeData(),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            key: UniqueKey(),
                                            content: Text(
                                              e.toString().replaceAll(
                                                'Exception: ',
                                                '',
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'cairo',
                                              ),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: const Text(
                                    "سداد الآن",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'cairo',
                                    ),
                                  ),
                                )
                              : Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 14,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        "مدفوع",
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'cairo',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 🌟 القسم الأيسر: العنوان والتاريخ محاذاة لليسار
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    "قسط مستحق",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'cairo',
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        item.dueDate,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontFamily: 'cairo',
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.calendar_month,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
