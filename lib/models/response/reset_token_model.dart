import 'package:json_annotation/json_annotation.dart';

part 'reset_token_model.g.dart';

@JsonSerializable()
class ResetTokenModel {
  String? resetToken;

  ResetTokenModel({this.resetToken});

  factory ResetTokenModel.fromJson(Map<String, dynamic> json) =>
      _$ResetTokenModelFromJson(json);

  Map<String, dynamic> toJson() => _$ResetTokenModelToJson(this);
}
