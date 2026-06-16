import 'package:flutter/material.dart';
import '../../../../data/repository/home_repository.dart';
import '../../../../core/theme/app_colors.dart';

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
        backgroundColor: const Color(0xFFF8F9FA), // خلفية هادئة واحترافية
        appBar: AppBar(
          title: const Text(
            'الملف الشخصي',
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
                    'خطأ: ${snapshot.error}',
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

            // قراءة البيانات الديناميكية القادمة من لارافل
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // صورة البروفايل الرمزية (Avatar) مع أول حرف من الاسم
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.deepOrange.withOpacity(0.1),
                    child: Text(
                      name.isNotEmpty ? name[0] : 'U',
                      style: const TextStyle(
                        fontFamily: 'cairo',
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // كرت عرض البيانات الشخصية والمالية من قاعدة البيانات
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // 1. حقل الاسم الكامل
                          _buildProfileItem(
                            icon: Icons.person_outline,
                            title: 'الاسم الكامل',
                            value: name,
                          ),
                          const Divider(height: 24),

                          // 2. حقل رقم الهاتف
                          _buildProfileItem(
                            icon: Icons.phone_android_outlined,
                            title: 'رقم الهاتف',
                            value: phone,
                          ),
                          const Divider(height: 24),

                          // 3. حقل الرصيد البنكي الحالي
                          _buildProfileItem(
                            icon: Icons.account_balance_wallet_outlined,
                            title: 'الرصيد البنكي الحالي',
                            value: '$balance ريال',
                            valueColor: Colors.green[700],
                            isBoldValue: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // زر تسجيل الخروج
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // هنا نضع كود مسح التوكن من الـ SharedPreferences والعودة لصفحة الـ Login
                      },
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text(
                        'تسجيل الخروج',
                        style: TextStyle(
                          fontFamily: 'cairo',
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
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

  // ودجت مخصصة لبناء عناصر القائمة بشكل متناسق ومحاذى تماماً
  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
    bool isBoldValue = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[600], size: 24),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'cairo',
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'cairo',
                fontSize: 15,
                fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
