import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misaalbyas/DTO/auth_dto/customer_service_dto.dart';
import 'package:misaalbyas/DTO/auth_dto/dio_client_helper.dart';
import 'package:misaalbyas/DTO/model/auth_dto_model.dart';
import 'package:misaalbyas/data/repository/authentication_repository.dart';
import 'package:misaalbyas/logic/authentication/authentication_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit(this.authRepository) : super(AuthInitial());

  // Check if user is authenticated with Firebase and optionally WooCommerce
  Future<void> checkUserAuthentication() async {
    emit(AuthLoading());
    try {
      final User? user = await authRepository.getCurrentUser();
      if (user != null) {
        // 🔄 Optional: You may want to fetch WooCommerce ID from server if already exists
        emit(AuthAuthenticated(null, user)); // No Woo ID known yet
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError("Error checking user authentication: ${e.toString()}"));
    }
  }

  // Google Sign-in
  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    try {
      final User? user = await authRepository.signInWithGoogle();
      if (user != null) {
        // ✅ Create WooCommerce customer and get their ID
        final int? wooCustomerId = await _createWooCommerceCustomer(user);
        if (wooCustomerId != null) {
          emit(AuthAuthenticated(wooCustomerId, user)); // ✅ Use WooCommerce ID
        } else {
          emit(AuthError("Failed to create WooCommerce customer"));
        }
      } else {
        emit(AuthError("Google sign-in failed"));
      }
    } catch (e) {
      emit(AuthError("Google sign-in error: ${e.toString()}"));
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await authRepository.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ✅ Return WooCommerce Customer ID
  int? getUserId() {
    if (state is AuthAuthenticated) {
      return (state as AuthAuthenticated).userId;
    }
    return null;
  }
  
  Future<int?> _createWooCommerceCustomer(User user) async {
  try {
    final dio = getWooCommerceDioClient(
      baseUrl: "https://misaalbyas.com/",
      consumerKey: 'ck_49a59e1f2d562a7b4e2d008653618746b053db8d',
      consumerSecret: 'cs_0153085b3d0bf4d609c3d02709a28363992782b2',
    );

    final customerService = CustomerService(dio: dio);

    // 🟡 1. First check if the customer already exists
    final email = user.email ?? '';
    final response = await dio.get('/wp-json/wc/v3/customers', queryParameters: {
      'email': email,
    });

    if (response.statusCode == 200 && response.data is List && response.data.isNotEmpty) {
      final existingCustomer = response.data[0];
      final int customerId = existingCustomer['id'];
      print('🔁 Existing customer found: $customerId');
      return customerId;
    }

    // 🟢 2. If not found, create a new customer
    final customerDto = CreateCustomerRequestDto(
      email: email,
      firstName: user.displayName?.split(' ').first ?? 'First',
      lastName: user.displayName?.split(' ').last ?? 'Last',
      username: email.split('@').first,
    );

    final createResponse = await customerService.createCustomer(customerDto);

    if (createResponse.statusCode == 200 || createResponse.statusCode == 201) {
      final int customerId = createResponse.data['id'];
      print('✅ WooCommerce Customer created: $customerId');
      return customerId;
    } else {
      print('⚠️ Unexpected create response: ${createResponse.data}');
      return null;
    }
  } on DioException catch (e) {
    if (e.response?.data is String && (e.response?.data as String).contains('expired')) {
      print('⚠️ Domain expired or invalid!');
    } else {
      print('❌ WooCommerce error: ${e.message}');
    }
    return null;
  } catch (e) {
    print('❌ Unexpected error: $e');
    return null;
  }
}

}
