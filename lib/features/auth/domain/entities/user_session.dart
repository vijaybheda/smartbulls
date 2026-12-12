import 'package:equatable/equatable.dart';

class UserSession extends Equatable {
  const UserSession({
    required this.phone,
    this.name,
    this.email,
    this.referralCode,
    this.isGuest = false,
    this.biometricEnabled = false,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
    phone: json['phone'] as String,
    name: json['name'] as String?,
    email: json['email'] as String?,
    referralCode: json['referralCode'] as String?,
    isGuest: json['isGuest'] as bool? ?? false,
    biometricEnabled: json['biometricEnabled'] as bool? ?? false,
  );

  final String phone;
  final String? name;
  final String? email;
  final String? referralCode;
  final bool isGuest;
  final bool biometricEnabled;

  bool get isProfileComplete =>
      !isGuest && name != null && name!.trim().isNotEmpty;

  UserSession copyWith({
    String? phone,
    String? name,
    String? email,
    String? referralCode,
    bool? isGuest,
    bool? biometricEnabled,
  }) => UserSession(
    phone: phone ?? this.phone,
    name: name ?? this.name,
    email: email ?? this.email,
    referralCode: referralCode ?? this.referralCode,
    isGuest: isGuest ?? this.isGuest,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
  );

  Map<String, dynamic> toJson() => {
    'phone': phone,
    if (name != null) 'name': name,
    if (email != null) 'email': email,
    if (referralCode != null) 'referralCode': referralCode,
    'isGuest': isGuest,
    'biometricEnabled': biometricEnabled,
  };

  static UserSession guest() => const UserSession(
    phone: 'guest',
    isGuest: true,
  );

  @override
  List<Object?> get props => [
    phone,
    name,
    email,
    referralCode,
    isGuest,
    biometricEnabled,
  ];
}
