// import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:installment/core/theme/app_colors.dart';
import 'package:installment/core/theme/app_text_style.dart';
// import 'package:installment/core/widegets/bottom_NavigationBar.dart';
import 'package:installment/core/widegets/home_banner_slider.dart';
// import 'package:installment/core/widegets/main_app_bar.dart';
import 'package:installment/core/widegets/product_items.dart';
import 'package:installment/core/widegets/search_field.dart';
import 'package:installment/core/widegets/title_poducts.dart';
import 'package:installment/features/home/data/discount_products_list.dart';
import 'package:installment/features/home/data/featured_products_list.dart';
import 'package:installment/features/home/data/stories_list.dart';
import 'package:installment/features/widget/sliverAppBar.dart';
import '../../data/banner_list.dart';
import 'package:skeletonizer/skeletonizer.dart';
// import 'package:cupertino_icons/cupertino_icons.dart';
// import '../../data/discount_products_list.dart';
// import 'package:carousel_slider/carousel_slider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 4), () {
      setState(() {
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // bottomNavigationBar: MainBottomNavBar(
      //   currentIndex: currentIndex, // المتغير الموجود عندك في الـ State
      //   onTap: (index) {
      //     // 2. تحديث الحالة عند الضغط على أي أيقونة
      //     setState(() {
      //       currentIndex = index;
      //     });

      //     // هنا يمكنك إضافة منطق التنقل بين الصفحات بناءً على الـ index
      //   },
      // ),
      // drawer: const Drawer(),
      //////////////////////////////////////>>>>appbar
      // appBar: MainAppBar(
      //   centerTitles: true,
      //   iconcolor: Colors.white,
      //   title: "ShopGo",
      // ),
      body: CustomScrollView(
        slivers: [
          // 1. أضف الـ SliverAppBar هنا
          Skeletonizer.sliver(
            enabled: isLoading,
            child: SliverAppBarDashboard(
              userName: "saleh abdualkhaleq ",
              creditLimit: 500000,
              nextInstallment: 45000,
              dueDate: "2026/05/01",
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                ////////////////////////////////////////[text]
                ProductTitleWithSquare(
                  title: 'الإعلانات',
                  isLoading: isLoading,
                ),

                /////////////////////////////////////////////Banner
                Skeletonizer(
                  enabled: isLoading,
                  child: HomeBannerSlider(banners: banners),
                ),
                const SizedBox(height: 15),

                /////////////////////////////////////////////stories
                SizedBox(
                  height: 90,
                  child: Skeletonizer(
                    enabled: isLoading,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: storiesList.length,
                      itemBuilder: (context, index) {
                        final story = storiesList[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => story.page),
                            );
                          },
                          child: Container(
                            width: 80,
                            margin: const EdgeInsets.symmetric(horizontal: 7),
                            child: Column(
                              children: [
                                Container(
                                  height: 58,
                                  width: 58,
                                  decoration: BoxDecoration(
                                    color: AppColors.disabled,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color.fromARGB(
                                          36,
                                          0,
                                          0,
                                          0,
                                        ),
                                        spreadRadius: 1,
                                        blurRadius: 3,
                                        offset: Offset(3, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: isLoading
                                        ? const SizedBox()
                                        : SvgPicture.asset(
                                            story.image,
                                            width: 26,
                                            color: const Color.fromARGB(
                                              255,
                                              27,
                                              27,
                                              27,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  story.title,
                                  style: AppTextStyles.productPrice,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                ////////////////////////////////////////////////>>>>Seacrh
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Skeletonizer(
                    enabled: isLoading,
                    child: const SearchField(), // الـ Widget الجديد
                  ),
                ),

                ///////////////////////////////////////////////////Text
                ProductTitleWithSquare(
                  title: 'عروض ملابس',
                  isLoading: isLoading,
                ),
                const SizedBox(height: 10),

                ////////////////////////////////////////////////////////////////Products
                SizedBox(
                  height: 220,
                  child: Skeletonizer(
                    enabled: isLoading,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: featuredProducts.length,
                      itemBuilder: (context, index) {
                        final product = featuredProducts[index];
                        return ProductItems(product: product);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                //////////////////////////////////////////////////////text
                ProductTitleWithSquare(
                  title: 'هواتف حديثة',
                  isLoading: isLoading,
                ),

                ////////////////////////////////////////////////////////////////Products
                SizedBox(
                  height: 220,
                  child: Skeletonizer(
                    enabled: isLoading,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: productsphone.length,
                      itemBuilder: (context, index) {
                        final product = productsphone[index];
                        return ProductItems(product: product);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                //////////////////////////////////////////////////////text
                ProductTitleWithSquare(
                  title: 'عروض ساعات',
                  isLoading: isLoading,
                ),

                ////////////////////////////////////////////////////////////////Products
                SizedBox(
                  height: 220,
                  child: Skeletonizer(
                    enabled: isLoading,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: discountProducts.length,
                      itemBuilder: (context, index) {
                        final product = discountProducts[index];
                        return ProductItems(product: product);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                //////////////////////////////////////////////////////text
                ProductTitleWithSquare(
                  title: 'افضل العروض',
                  isLoading: isLoading,
                ),

                Skeletonizer(
                  enabled: isLoading,
                  child: HomeBannerSlider(banners: banners),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
