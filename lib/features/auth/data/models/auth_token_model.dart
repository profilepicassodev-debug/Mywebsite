import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_token_model.g.dart';

@JsonSerializable()
class AuthTokenModel extends Equatable {
  @JsonKey(name: 'access_token')
  final String accessToken;
  
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  
  @JsonKey(name: 'token_type')
  final String tokenType;
  
  @JsonKey(name: 'expires_in')
  final int expiresIn;
  
  @JsonKey(name: 'created_at', toJson: _dateTimeToIso8601, fromJson: _iso8601ToDateTime)
  final DateTime createdAt;

  const AuthTokenModel({
    required this.accessToken,
    required this.refreshToken,
    this.tokenType = 'Bearer',
    required this.expiresIn,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuthTokenModelToJson(this);

  bool get isExpired {
    final expiryDate = createdAt.add(Duration(seconds: expiresIn));
    return DateTime.now().isAfter(expiryDate);
  }

  bool get willExpireSoon {
    const bufferDuration = Duration(minutes: 5);
    final expiryDate = createdAt.add(Duration(seconds: expiresIn));
    return DateTime.now().add(bufferDuration).isAfter(expiryDate);
  }

  @override
  List<Object> get props => [accessToken, refreshToken, tokenType, expiresIn, createdAt];

  // Helper methods for JSON serialization
  static DateTime _iso8601ToDateTime(String date) => DateTime.parse(date);
  static String _dateTimeToIso8601(DateTime date) => date.toIso8601String();
}
