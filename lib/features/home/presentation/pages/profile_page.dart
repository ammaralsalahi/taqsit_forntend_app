// lib/features/home/presentation/pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../data/repository/home_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final HomeRepository _repository = HomeRepository();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // تنسيق المحاذاة للغة العربية بالكامل
      child: Scaffold(
        backgroundColor: const Color(
          0xFFF8F9FA,
        ), // خلفية هادئة واحترافية متناسقة
        appBar: AppBar(
          title: const Text(
            'الملف الشخصي والمالي',
            style: TextStyle(
              fontFamily: 'cairo',
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _repository.getUserProfile(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.deepOrange),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'خطأ: ${snapshot.error.toString().replaceAll('Exception: ', '')}',
                    style: const TextStyle(
                      fontFamily: 'cairo',
                      color: Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            } else if (!snapshot.hasData) {
              return const Center(
                child: Text(
                  'لا توجد بيانات للمستخدم حالياً',
                  style: TextStyle(fontFamily: 'cairo'),
                ),
              );
            }

            final userData = snapshot.data!;
            String name = userData['name'] ?? 'عمار ياسر الصلاحي';
            String phone = userData['phone'] ?? 'لا يوجد رقم هاتف';
            double balance =
                double.tryParse(
                  userData['bank_balance']?.toString() ?? '0.0',
                ) ??
                0.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // 🌟 كرت الحساب المحدث بالتصميم الأزرق الـ Gradient المتناسق مع باقي التطبيق غصب
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.blueAccent, Colors.blue],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: CircleAvatar(
                            radius: 38,
                            backgroundColor: Colors.white,
                            child: Text(
                              name.isNotEmpty ? name[0] : 'U',
                              style: const TextStyle(
                                fontFamily: 'cairo',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          name,
                          style: const TextStyle(
                            fontFamily: 'cairo',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phone,
                          style: TextStyle(
                            fontFamily: 'cairo',
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // كرت تفاصيل الحساب المالي والبيانات الشخصية
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          _buildProfileItem(
                            icon: Icons.person_outline,
                            title: 'اسم الحساب المسجل',
                            value: name,
                          ),
                          const Divider(height: 32, color: Color(0xFFF1F3F5)),
                          _buildProfileItem(
                            icon: Icons.phone_android_outlined,
                            title: 'رقم الهاتف المعتمد',
                            value: phone,
                          ),
                          const Divider(height: 32, color: Color(0xFFF1F3F5)),

                          // حقل الرصيد متناسق مع كروت المالية
                          _buildProfileItem(
                            icon: Icons.account_balance_wallet_outlined,
                            title: 'الرصيد المتاح حالياً',
                            value: '${balance.toStringAsFixed(2)} ريال',
                            valueColor: Colors.green[700],
                            isBoldValue: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 🌟 زر تسجيل الخروج بتصميم ناعم ومتناسق مع تيم التطبيق البرتقالي والأحمر
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Colors.deepOrange,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: Colors.deepOrange.withOpacity(0.02),
                      ),
                      onPressed: () async {
                        // تنظيف الكاش والتوكن بالكامل عند تسجيل الخروج
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        await prefs.clear();
                        if (context.mounted) {
                          Navigator.of(context).pushReplacementNamed(
                            '/login',
                          ); // عدل المسار لاسم صفحة الـ Login عندك
                        }
                      },
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.deepOrange,
                        size: 20,
                      ),
                      label: const Text(
                        'تسجيل الخروج من التطبيق',
                        style: TextStyle(
                          fontFamily: 'cairo',
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
    bool isBoldValue = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.blueGrey[600], size: 22),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'cairo',
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'cairo',
                fontSize: 15,
                fontWeight: isBoldValue ? FontWeight.bold : FontWeight.w600,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
