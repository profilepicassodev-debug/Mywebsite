import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'auth_token_model.dart';
import 'auth_user_model.dart';

part 'auth_response_model.g.dart';

@JsonSerializable()
class AuthResponseModel extends Equatable {
  final AuthTokenModel token;
  final AuthUserModel user;
  final bool requiresVerification;
  @JsonKey(name: 'requires_profile_completion')
  final bool requiresProfileCompletion;
  @JsonKey(name: 'is_new_user')
  final bool isNewUser;

  const AuthResponseModel({
    required this.token,
    required this.user,
    this.requiresVerification = false,
    this.requiresProfileCompletion = false,
    this.isNewUser = false,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseModelToJson(this);

  @override
  List<Object> get props => [
        token,
        user,
        requiresVerification,
        requiresProfileCompletion,
        isNewUser,
      ];
}
