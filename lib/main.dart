import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:installment/core/router/app_router.dart';
import 'package:installment/features/cart/bloc/cart_bloc.dart';
// import 'package:installment/features/cart/presentation/pages/cart_page.dart';
import 'package:installment/features/favorites/bloc/favorite_bloc.dart';

import 'data/repository/auth_repository.dart' show AuthRepository;
import 'features/Auth/bloc/auth_bloc.dart';
// import 'package:installment/features/onboarding/presentation/pages/onboarding_page.dart';
// import 'package:installment/features/onboarding/presentation/pages/onboarding_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc(authRepository: AuthRepository()),
        ),
        BlocProvider(create: (context) => FavoritesBloc()),
        BlocProvider(create: (context) => CartBloc()),
      ],
      // child: MaterialApp(
      //   debugShowCheckedModeBanner: false,
      //   home: OnboardingPage(),
      //   routes: {'/CartPage': (context) => const CartPage()},
      // ),
      child: MaterialApp.router(
        routerConfig: AppRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
