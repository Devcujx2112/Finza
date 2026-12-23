// base_response_data.dart
class BaseResponseData<T> {
  final String message;
  final int statusCode;
  final T? data;

  BaseResponseData({
    required this.message,
    required this.statusCode,
    this.data,
  });

  /// The parser is required by the code Retrofit generates.
  factory BaseResponseData.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) {
    return BaseResponseData(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  bool get isSuccess => statusCode == 200 || statusCode == 201;
}
