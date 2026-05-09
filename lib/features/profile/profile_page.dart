import 'package:flutter/material.dart';
import 'package:installment/core/theme/app_text_style.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text('ProfilePage', style: AppTextStyles.productTitle),
      ),
    );
  }
}
