import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // ضروري لإدارة الحالات
import 'package:flutter_svg/svg.dart';
import 'package:installment/core/theme/app_colors.dart';
import 'package:installment/core/theme/app_text_style.dart';
import 'package:installment/core/widegets/home_banner_slider.dart';
import 'package:installment/core/widegets/product_items.dart';
import 'package:installment/core/widegets/search_field.dart';
import 'package:installment/core/widegets/title_poducts.dart';
import 'package:installment/data/repository/home_repository.dart';
import 'package:installment/features/home/data/discount_products_list.dart';
import 'package:installment/features/home/data/featured_products_list.dart';
import 'package:installment/features/home/data/stories_list.dart';
import 'package:installment/features/widget/sliverAppBar.dart';
import '../../bloc/home_bloc.dart';
import '../../data/banner_list.dart';
import 'package:skeletonizer/skeletonizer.dart';

// استيراد الـ الـ Bloc والـ Repository والـ Model لربط البيانات الحقيقية
// import '../../../data/repository/home_repository.dart';
// import '../bloc/home_bloc.dart'; 

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // 1. تغليف الصفحة بالـ Provider وتفعيل طلب البيانات فوراً
      body: BlocProvider(
        create: (context) => HomeBloc(homeRepository: HomeRepository())..add(FetchHomeData()),
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            // تحديد حالة التحميل بناءً على حالة الـ Bloc
            bool isLoading = state is HomeLoading || state is HomeInitial;

            // قيم افتراضية ومؤقتة تظهر أثناء التحميل (Skeletonizer)
            String currentUserName = "جاري التحميل...";
            double currentLimit = 500000; 
            double currentBalance = 0;

            // في حال نجاح الاتصال وجلب البيانات الحقيقية من لارافل
            if (state is HomeLoaded) {
              currentUserName = "عمار ياسر الصلاحي"; // أو الاسم القادم من الـ Auth
              currentLimit = state.bankData.limit;
              currentBalance = state.bankData.balance;
            }

            return CustomScrollView(
              slivers: [
                // 2. الـ SliverAppBar يقرأ الآن البيانات الحقيقية
                Skeletonizer.sliver(
                  enabled: isLoading,
                  child: SliverAppBarDashboard(
                    userName: currentUserName,
                    creditLimit: currentLimit,
                    nextInstallment: currentBalance, // تم ربطه بالرصيد الحالي من قاعدة البيانات
                    dueDate: "2026/07/01", 
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductTitleWithSquare(
                        title: 'الإعلانات',
                        isLoading: isLoading,
                      ),
                      Skeletonizer(
                        enabled: isLoading,
                        child: HomeBannerSlider(banners: banners),
                      ),
                      const SizedBox(height: 15),
                      
                      // ميزة الـ Stories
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
                                              color: const Color.fromARGB(36, 0, 0, 0),
                                              spreadRadius: 1,
                                              blurRadius: 3,
                                              offset: const Offset(3, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: isLoading
                                              ? const SizedBox()
                                              : SvgPicture.asset(
                                                  story.image,
                                                  width: 26,
                                                  color: const Color.fromARGB(255, 27, 27, 27),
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

                      // حقل البحث
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Skeletonizer(
                          enabled: isLoading,
                          child: const SearchField(),
                        ),
                      ),

                      // قائمة المنتجات: عروض الملابس
                      ProductTitleWithSquare(
                        title: 'عروض ملابس',
                        isLoading: isLoading,
                      ),
                      const SizedBox(height: 10),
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

                      // قائمة المنتجات: الهواتف الحديثة
                      ProductTitleWithSquare(
                        title: 'هواتف حديثة',
                        isLoading: isLoading,
                      ),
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

                      // قائمة المنتجات: عروض الساعات
                      ProductTitleWithSquare(
                        title: 'عروض ساعات',
                        isLoading: isLoading,
                      ),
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
            );
          },
        ),
      ),
    );
  }
}