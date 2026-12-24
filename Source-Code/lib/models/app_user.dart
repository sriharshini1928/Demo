/// Resident / volunteer user profile model for Servixa.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.neighbourhood,
    required this.createdAt,
    this.phone = '',
    this.bio = '',
    this.avatarIndex = 0,
    this.contactVisible = true,
    this.notifyJoins = true,
    this.notifyStatus = true,
    this.notifyComments = true,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final String neighbourhood;
  final String phone;
  final String bio;
  final int avatarIndex;
  final bool contactVisible;
  final bool notifyJoins;
  final bool notifyStatus;
  final bool notifyComments;
  final DateTime createdAt;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    String? neighbourhood,
    String? phone,
    String? bio,
    int? avatarIndex,
    bool? contactVisible,
    bool? notifyJoins,
    bool? notifyStatus,
    bool? notifyComments,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      contactVisible: contactVisible ?? this.contactVisible,
      notifyJoins: notifyJoins ?? this.notifyJoins,
      notifyStatus: notifyStatus ?? this.notifyStatus,
      notifyComments: notifyComments ?? this.notifyComments,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'neighbourhood': neighbourhood,
        'phone': phone,
        'bio': bio,
        'avatarIndex': avatarIndex,
        'contactVisible': contactVisible,
        'notifyJoins': notifyJoins,
        'notifyStatus': notifyStatus,
        'notifyComments': notifyComments,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Resident',
        email: json['email'] as String? ?? '',
        passwordHash: json['passwordHash'] as String? ?? '',
        passwordSalt: json['passwordSalt'] as String? ?? '',
        neighbourhood: json['neighbourhood'] as String? ?? 'Indiranagar',
        phone: json['phone'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
        contactVisible: json['contactVisible'] as bool? ?? true,
        notifyJoins: json['notifyJoins'] as bool? ?? true,
        notifyStatus: json['notifyStatus'] as bool? ?? true,
        notifyComments: json['notifyComments'] as bool? ?? true,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
