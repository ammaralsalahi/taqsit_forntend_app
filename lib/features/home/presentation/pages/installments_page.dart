// lib/features/home/presentation/pages/installments_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installment/core/theme/app_colors.dart';
import '../../../../data/repository/home_repository.dart';
import '../../bloc/home_bloc.dart';
import '../../data/model/installment_model.dart';

class InstallmentsPage extends StatelessWidget {
  const InstallmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text("سجل الأقساط والمالية", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(child: Text("الأقساط القادمة", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
              Tab(child: Text("الأقساط القديمة", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
        body: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading || state is HomeInitial) {
              return const Center(child: CircularProgressIndicator()); 
            }

            if (state is HomeLoaded) {
              final bankBalance = state.bankData.balance;
              final creditLimit = state.bankData.limit;
              
              final activeInstallments = state.bankData.installments.where((i) => i.status == 'active').toList();
              final paidInstallments = state.bankData.installments.where((i) => i.status == 'paid').toList();

              return Column(
                children: [
                  // كرت المحفظة الحقيقي
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Colors.blueAccent, Colors.blue]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("الرصيد المتاح (Bank Balance)", style: TextStyle(color: Colors.white70, fontSize: 14)),
                                const SizedBox(height: 5),
                                Text("$bankBalance ريال", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const Icon(Icons.account_balance_wallet, color: Colors.white, size: 40),
                          ],
                        ),
                        const Divider(color: Colors.white30, height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("$creditLimit ريال", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            const Text("إجمالي الحد الائتماني (Credit Limit):", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // عرض القوائم الحقيقية القادمة من السيرفر مع تمرير الـ BuildContext
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildInstallmentList(context, activeInstallments, isActive: true),
                        _buildInstallmentList(context, paidInstallments, isActive: false),
                      ],
                    ),
                  ),
                ],
              );
            }

            if (state is HomeError) {
              return Center(child: Text("خطأ في جلب بيانات لارافل: ${state.message}"));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildInstallmentList(BuildContext context, List<InstallmentModel> installments, {required bool isActive}) {
    if (installments.isEmpty) {
      return const Center(child: Text("لا توجد أقساط في هذا السجل"));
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
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${item.amount} ريال", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 5),
                  
                  // تعديل طريقة عرض الحالة: زر سداد للأقساط النشطة، وتاغ "مدفوع" للأقساط القديمة
                  isActive
                      ? ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            minimumSize: const Size(70, 30),
                          ),
                          onPressed: () async {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("جاري معالجة عملية السداد..."), duration: Duration(seconds: 1)),
                            );

                            try {
                              // استدعاء السداد من الـ Repository الذي أصلحناه
                              bool isPaid = await HomeRepository().payInstallment(item.id);
                              
                              if (isPaid && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("🎉 تم سداد القسط بنجاح وتحديث حسابك البنكي")),
                                );
                                
                                // إعادة إطلاق حدث جلب البيانات لتحديث الـ UI بالرصيد والبيانات الجديدة من لارافل
                                context.read<HomeBloc>().add(FetchHomeData()); 
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          child: const Text("سداد الآن", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "مدفوع",
                            style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(item.dueDate, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(width: 5),
                      const Icon(Icons.calendar_month, size: 16, color: Colors.grey),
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