// import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:installment/core/widegets/bottom_NavigationBar.dart';
// import 'package:installment/features/cart/presentation/pages/cart_page.dart';
// import 'package:installment/features/categories/categories_page.dart';
// import 'package:installment/features/favorites/presentation/page/favorites_page.dart';
import 'package:installment/features/home/presentation/pages/home_page.dart';
import 'features/home/presentation/pages/installments_page.dart';
import 'features/home/presentation/pages/profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 4;

  final pages = [
    ProfilePage(),
    const InstallmentsPage(),
    // FavoritesPage(),
    // CartPage(),
    // CategoriesPage(),
    HomePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),

      bottomNavigationBar: MainBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
