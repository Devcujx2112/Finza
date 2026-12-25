import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/error/error_handle.dart';
import 'package:app/src/data/base_response/base_response_data.dart';

/// Runs a request and turns every failure, in the envelope or on the wire,
/// into an [AppException] with a sentence ready to show.
Future<BaseResponseData<T>> apiCall<T>(
  Future<BaseResponseData<T>> Function() request,
) async {
  try {
    final response = await request();
    if (response.isSuccess) return response;
    throw ErrorHandler.business(
      response.statusCode,
      response.message,
      response.data,
    );
  } on AppException {
    rethrow;
  } catch (e) {
    throw ErrorHandler.handle(e);
  }
}
