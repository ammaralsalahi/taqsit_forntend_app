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
      selectedLabelStyle: TextStyle(
        fontFamily: 'cairo',
        fontWeight: FontWeight.bold,
      ),

      unselectedLabelStyle: TextStyle(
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
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.person),
          label: "حسابي",
        ),
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.heart),
          label: "المفضلات",
        ),

        BottomNavigationBarItem(
          icon: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.deepOrange,
              shape: BoxShape.circle,
            ),
            child: Icon(CupertinoIcons.cart_fill, color: Colors.white),
          ),
          label: "السلة",
        ),

        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.square_grid_2x2),
          label: "الفئات",
        ),
        BottomNavigationBarItem(
          icon: Icon(FlutterRemix.home_smile_2_line, size: 25),
          label: "الرئيسية",
        ),
      ],
    );
  }
}
