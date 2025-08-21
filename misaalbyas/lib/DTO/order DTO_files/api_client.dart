// import 'dart:convert';
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// class ApiClient {
//   static Dio createDioClient({
//     required String baseUrl,
//     required String consumerKey,
//     required String consumerSecret,
//   }) {
//     final credentials = base64Encode(utf8.encode('$consumerKey:$consumerSecret'));

//     // DEBUG: print for verification
//     debugPrint('Base URL: $baseUrl');
//     debugPrint('Encoded Auth (partial): ${credentials.substring(0, 10)}...');

//     final dio = Dio(BaseOptions(
//       baseUrl: baseUrl,
//       headers: {
//         'Authorization': 'Basic $credentials',
//         'Content-Type': 'application/json',
//       },
//     ));

//     // Optional: add interceptor
//     dio.interceptors.add(LogInterceptor(
//       requestBody: true,
//       requestHeader: true,
//       responseBody: true,
//     ));

//     return dio;
//   }
// }
