import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_remix/flutter_remix.dart';

class MainBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const MainBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      currentIndex: currentIndex,
      onTap: onTap,
      selectedLabelStyle: const TextStyle(
        fontFamily: 'cairo',
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'cairo',
        fontWeight: FontWeight.bold,
      ),
      selectedItemColor: const Color.fromARGB(228, 255, 141, 34),
      unselectedItemColor: const Color.fromARGB(255, 100, 100, 100),
      type: BottomNavigationBarType.fixed,
      iconSize: 22,
      selectedFontSize: 12,
      unselectedFontSize: 11,
      items: [
        // الأندكس 0: حسابي (صفحة البروفايل الحقيقية الحين جاهزة لتربطها هنا)
        const BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.person),
          activeIcon: Icon(CupertinoIcons.person_fill),
          label: "حسابي",
        ),

        // الأندكس 1: تم تعديلها من المفضلات إلى أقساطي 💸
        const BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.creditcard),
          activeIcon: Icon(CupertinoIcons.creditcard_fill),
          label: "أقساطي",
        ),

        // الأندكس 2: السلة بالديزاين المميز حقك
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.deepOrange,
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.cart_fill, color: Colors.white),
          ),
          label: "السلة",
        ),

        // الأندكس 3: الفئات
        const BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.square_grid_2x2),
          activeIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
          label: "الفئات",
        ),

        // الأندكس 4: الرئيسية
        const BottomNavigationBarItem(
          icon: Icon(FlutterRemix.home_smile_2_line, size: 25),
          label: "الرئيسية",
        ),
      ],
    );
  }
}
