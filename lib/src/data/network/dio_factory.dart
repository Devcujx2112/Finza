import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Shared base configuration for every [Dio] the app creates.
Dio createDio() => Dio(
  BaseOptions(
    baseUrl: dotenv.env['BASE_URL'] ?? "",
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "User-Agent": "Flutter-App",
    },
  ),
);
