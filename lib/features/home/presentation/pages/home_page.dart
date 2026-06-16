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
import 'package:installment/features/home/data/stories_list.dart';
import 'package:installment/features/widget/sliverAppBar.dart';
import '../../bloc/home_bloc.dart';
import '../../data/banner_list.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'product_details_page.dart'; // استيراد صفحة التفاصيل الجديدة لقفل دورة الشراء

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
      // 1. تغليف الصفحة بالـ Provider وتفعيل طلب البيانات فوراً من الباك إيند لارافل
      body: BlocProvider(
        create: (context) =>
            HomeBloc(homeRepository: HomeRepository())..add(FetchHomeData()),
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            // تحديد حالة التحميل بناءً على حالة الـ Bloc
            bool isLoading = state is HomeLoading || state is HomeInitial;

            // قيم افتراضية ومؤقتة تظهر أثناء التحميل لتغذية الـ Skeletonizer
            String currentUserName = "جاري التحميل...";
            double currentLimit = 500000;
            double currentBalance = 0;

            // قوائم المنتجات (ستمتلئ ديناميكياً من الباك إيند عند نجاح الـ Loaded)
            List<dynamic> dynamicFeaturedProducts = [];
            List<dynamic> dynamicPhonesProducts = [];
            List<dynamic> dynamicDiscountProducts = [];

            // في حال نجاح الاتصال وجلب البيانات الحقيقية من لارافل
            if (state is HomeLoaded) {
              currentUserName =
                  "عمار ياسر الصلاحي"; // يتم جلب الاسم بشكل ديناميكي من الـ Auth لاحقاً
              currentLimit = state.bankData.limit;
              currentBalance = state.bankData.balance;

              // 🌟 تقسيم المنتجات القادمة من لارافل ديناميكياً بناءً على حقل الفئة (Category) أو النوع
              // إذا كان السيرفر يرجع المنتجات في مصفوفة داخل الـ bankData أو كمتغير مستقل:
              final allProducts = state.bankData.products ?? [];

              if (allProducts.isNotEmpty) {
                // فلترة وعزل المنتجات بحسب نوعها القادم من قاعدة البيانات لملء الأقسام بشكل احترافي
                dynamicFeaturedProducts = allProducts
                    .where(
                      (p) =>
                          p['category'] == 'clothes' ||
                          p['category'] == 'ملابس',
                    )
                    .toList();
                dynamicPhonesProducts = allProducts
                    .where(
                      (p) =>
                          p['category'] == 'phones' || p['category'] == 'هواتف',
                    )
                    .toList();
                dynamicDiscountProducts = allProducts
                    .where(
                      (p) =>
                          p['category'] == 'watches' ||
                          p['category'] == 'ساعات',
                    )
                    .toList();

                // حماية: إذا كانت الفلاتر فارغة بسبب عدم تصنيف المنتجات في قاعدة البيانات، نقوم بتوزيع المنتجات بالتساوي
                if (dynamicFeaturedProducts.isEmpty)
                  dynamicFeaturedProducts = allProducts;
                if (dynamicPhonesProducts.isEmpty)
                  dynamicPhonesProducts = allProducts.reversed.toList();
                if (dynamicDiscountProducts.isEmpty)
                  dynamicDiscountProducts = allProducts;
              }
            }

            return Directionality(
              textDirection: TextDirection
                  .rtl, // دعم محاذاة اللغة العربية بالكامل للـ CustomScrollView
              child: CustomScrollView(
                slivers: [
                  // 2. الـ SliverAppBar يقرأ الآن البيانات المالية الحقيقية من السيرفر
                  Skeletonizer.sliver(
                    enabled: isLoading,
                    child: SliverAppBarDashboard(
                      userName: currentUserName,
                      creditLimit: currentLimit,
                      nextInstallment:
                          currentBalance, // ربط ديناميكي بالرصيد الحالي من قاعدة البيانات
                      dueDate: "2026/07/01",
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductTitleWithSquare(
                          title: 'الإعلانات والعروض المستمرة',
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
                                      MaterialPageRoute(
                                        builder: (_) => story.page,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 80,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                    ),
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

                        // حقل البحث الذكي
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Skeletonizer(
                            enabled: isLoading,
                            child: const SearchField(),
                          ),
                        ),

                        // القسم الأول: عروض الملابس الديناميكية القادمة من الباك إيند
                        ProductTitleWithSquare(
                          title: 'عروض ملابس بالتقسيط',
                          isLoading: isLoading,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 220,
                          child: Skeletonizer(
                            enabled: isLoading,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: isLoading
                                  ? 5
                                  : dynamicFeaturedProducts.length,
                              itemBuilder: (context, index) {
                                // عرض كروت فارغة مؤقتاً في حالة الـ Loading لإعطاء أنيميشن الـ Skeletonizer
                                final product = isLoading
                                    ? null
                                    : dynamicFeaturedProducts[index];
                                return GestureDetector(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ProductDetailsPage(
                                                    product: product,
                                                  ),
                                            ),
                                          );
                                        },
                                  child: ProductItems(product: product),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // القسم الثاني: الهواتف الحديثة الحقيقية
                        ProductTitleWithSquare(
                          title: 'هواتف ذكية وأجهزة حديثة',
                          isLoading: isLoading,
                        ),
                        SizedBox(
                          height: 220,
                          child: Skeletonizer(
                            enabled: isLoading,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: isLoading
                                  ? 5
                                  : dynamicPhonesProducts.length,
                              itemBuilder: (context, index) {
                                final product = isLoading
                                    ? null
                                    : dynamicPhonesProducts[index];
                                return GestureDetector(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ProductDetailsPage(
                                                    product: product,
                                                  ),
                                            ),
                                          );
                                        },
                                  child: ProductItems(product: product),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // القسم الثالث: عروض الساعات والإكسسوارات المفلترة
                        ProductTitleWithSquare(
                          title: 'عروض ساعات ذكية وفخمة',
                          isLoading: isLoading,
                        ),
                        SizedBox(
                          height: 220,
                          child: Skeletonizer(
                            enabled: isLoading,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: isLoading
                                  ? 5
                                  : dynamicDiscountProducts.length,
                              itemBuilder: (context, index) {
                                final product = isLoading
                                    ? null
                                    : dynamicDiscountProducts[index];
                                return GestureDetector(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ProductDetailsPage(
                                                    product: product,
                                                  ),
                                            ),
                                          );
                                        },
                                  child: ProductItems(product: product),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        ProductTitleWithSquare(
                          title: 'أفضل العروض الحصرية',
                          isLoading: isLoading,
                        ),
                        Skeletonizer(
                          enabled: isLoading,
                          child: HomeBannerSlider(banners: banners),
                        ),
                        const SizedBox(height: 20),
                      ],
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
}
