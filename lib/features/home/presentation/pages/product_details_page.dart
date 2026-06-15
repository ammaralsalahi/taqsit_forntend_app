import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installment/core/theme/app_buttons.dart';
import 'package:installment/core/theme/app_colors.dart';
import 'package:installment/core/theme/app_text_style.dart';
import 'package:installment/core/widegets/main_app_bar.dart';
import 'package:installment/features/cart/bloc/cart_bloc.dart';
import 'package:installment/features/cart/bloc/cart_event.dart';
import 'package:installment/features/cart/bloc/cart_state.dart';
import 'package:installment/features/favorites/bloc/favorite_bloc.dart';
import 'package:installment/features/favorites/bloc/favorite_event.dart';
import 'package:installment/features/favorites/bloc/favorite_state.dart';
import '../../../home/data/model/product_model.dart';

class ProductDetailsPage extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MainAppBar(
        centerTitles: false,
        leadingIcon: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 15,
          ),
        ),
        title: product.name,
        showCart: true,
        iconcolor: Colors.black,
        backgroundColor: AppColors.colorproductiamge,
        titleStyle: AppTextStyles.productappbr,
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.colorproductiamge,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromARGB(103, 0, 0, 0),
                    blurRadius: 10,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Image.asset(product.image, fit: BoxFit.contain),
            ),

            const SizedBox(height: 5),

            Container(
              decoration: const BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.productappbr,
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 5),

                  Text(
                    product.description,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.productPrice3,
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text("ريال ", style: AppTextStyles.productPrice2),
                      Text(
                        product.price.toString(),
                        style: AppTextStyles.productPrice2,
                      ),
                      Text(" :السعر كاش", style: AppTextStyles.productPrice2),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "الكمية المتاحة: ${product.quantity}",
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.productPrice2,
                  ),

                  const SizedBox(height: 15),

                  // 💡 إضافة بطاقة حساب القسط الشهري الآلي لإبراز فكرة مشروع التخرج
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "خطة التقسيط المرنة",
                              style: AppTextStyles.productPrice2.copyWith(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.credit_card,
                              color: Colors.blue,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "قسط شهري يبدأ من: ${(product.price / 12).toStringAsFixed(2)} ريال / شهرياً",
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.productPrice3.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          "* فترة السداد تصل إلى 12 شهر بناءً على السكور الائتماني الخاص بك",
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.productPrice3.copyWith(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: Center(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BlocBuilder<CartBloc, CartState>(
                            builder: (context, state) {
                              final isInCart = state.cartItems.any(
                                (item) => item.id == product.id,
                              );

                              return ElevatedButton.icon(
                                icon: Icon(isInCart ? Icons.check : Icons.add),
                                style: isInCart
                                    ? AppButtons.medium.copyWith(
                                        backgroundColor:
                                            WidgetStateProperty.all(
                                              Colors.green,
                                            ),
                                      )
                                    : AppButtons.medium,

                                onPressed: () {
                                  if (!isInCart) {
                                    context.read<CartBloc>().add(
                                      AddToCart(product),
                                    );

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("تمت إضافة المنتج للسلة"),
                                      ),
                                    );
                                  }
                                },

                                label: Text(
                                  isInCart ? "تمت الإضافة" : "إضافة إلى السلة",
                                  style: AppTextStyles.buttontextaddcard,
                                ),
                              );
                            },
                          ),

                          const SizedBox(width: 10),

                          BlocBuilder<FavoritesBloc, FavoritesState>(
                            builder: (context, state) {
                              final isFavorite = state.favorites.any(
                                (item) => item.id == product.id,
                              );

                              return IconButton(
                                onPressed: () {
                                  if (isFavorite) {
                                    context.read<FavoritesBloc>().add(
                                      RemoveFromFavorites(product),
                                    );
                                  } else {
                                    context.read<FavoritesBloc>().add(
                                      AddToFavorites(product),
                                    );
                                  }
                                },
                                icon: Icon(
                                  isFavorite
                                      ? CupertinoIcons.heart_fill
                                      : CupertinoIcons.heart,
                                  color: isFavorite ? Colors.red : Colors.grey,
                                  size: 30,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
