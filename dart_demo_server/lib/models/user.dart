class User {
  final int id;
  final String account;
  final String email;
  final String password;
  final String? fullName;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.account,
    required this.email,
    required this.password,
    this.fullName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int,
      account: map['account'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      fullName: map['full_name'] as String?,
      createdAt: map['created_at'] as DateTime,
      updatedAt: map['updated_at'] as DateTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account': account,
      'email': email,
      'fullName': fullName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Không trả password về client
  Map<String, dynamic> toSafeJson() {
    return {'id': id, 'account': account, 'email': email, 'fullName': fullName};
  }
}
