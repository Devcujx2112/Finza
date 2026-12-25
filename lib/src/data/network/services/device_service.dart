import 'package:app/models/request/device_request.dart';
import 'package:app/src/data/base_response/base_response_data.dart';
import 'package:app/src/data/network/api_path.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'device_service.g.dart';

@RestApi()
abstract class DeviceService {
  factory DeviceService(Dio dio, {String? baseUrl}) = _DeviceService;

  @POST(ApiPath.devices)
  Future<BaseResponseData<dynamic>> register(@Body() DeviceTokenRequest body);
}
