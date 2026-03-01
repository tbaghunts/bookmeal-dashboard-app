enum StaffRole {
  manager,
  chef,
  waiter,
  cashier,
  cleaner;

  static StaffRole fromString(String s) =>
      StaffRole.values.firstWhere((e) => e.name == s,
          orElse: () => StaffRole.waiter);

  String get label => switch (this) {
        StaffRole.manager => 'Manager',
        StaffRole.chef => 'Chef',
        StaffRole.waiter => 'Waiter',
        StaffRole.cashier => 'Cashier',
        StaffRole.cleaner => 'Cleaner',
      };
}

class StaffMember {
  final String id;
  final String businessId;
  final String name;
  final String? surname;
  final StaffRole role;
  final String? phone;
  final String? email;
  final String startDate;
  final bool isActive;
  final String? photo;

  const StaffMember({
    required this.id,
    required this.businessId,
    required this.name,
    required this.role,
    required this.startDate,
    required this.isActive,
    this.surname,
    this.phone,
    this.email,
    this.photo,
  });

  String get fullName =>
      surname != null ? '$name $surname' : name;

  factory StaffMember.fromJson(Map<String, dynamic> json) => StaffMember(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        name: json['name'] as String,
        surname: json['surname'] as String?,
        role: StaffRole.fromString(json['role'] as String? ?? 'waiter'),
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        startDate: json['start_date'] as String? ?? '',
        isActive: json['is_active'] as bool? ?? true,
        photo: json['photo'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'name': name,
        'role': role.name,
        'start_date': startDate,
        'is_active': isActive,
        if (surname != null) 'surname': surname,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (photo != null) 'photo': photo,
      };
}
