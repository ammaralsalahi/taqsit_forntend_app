import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/model/bank_model.dart';
import '../../../../data/repository/home_repository.dart';

// --- الـ Events ---
abstract class HomeEvent {}
class FetchHomeData extends HomeEvent {}

// --- الـ States ---
abstract class HomeState {}
class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final BankModel bankData;
  HomeLoaded({required this.bankData});
}
class HomeError extends HomeState {
  final String message;
  HomeError({required this.message});
}

// --- الـ Bloc ---
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;

  HomeBloc({required this.homeRepository}) : super(HomeInitial()) {
    
    // معالجة حدث جلب البيانات
    on<FetchHomeData>((event, emit) async {
      emit(HomeLoading());
      try {
        final bankData = await homeRepository.getBankDetails();
        emit(HomeLoaded(bankData: bankData)); // إرسال البيانات الناجحة للواجهة
      } catch (e) {
        emit(HomeError(message: e.toString()));
      }
    });
  }
}