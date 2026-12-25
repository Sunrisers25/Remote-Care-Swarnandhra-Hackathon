class OrganizationModel {
  final String id;
  final String name;
  final String type; // e.g., 'Hospital System', 'Specialty RPM Clinic'
  final String address;
  final String phone;
  final String email;
  final int activePatientsCount;
  final int cliniciansCount;

  const OrganizationModel({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.phone,
    required this.email,
    required this.activePatientsCount,
    required this.cliniciansCount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'address': address,
        'phone': phone,
        'email': email,
        'activePatientsCount': activePatientsCount,
        'cliniciansCount': cliniciansCount,
      };

  factory OrganizationModel.fromJson(Map<String, dynamic> json) =>
      OrganizationModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        address: json['address'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        activePatientsCount: json['activePatientsCount'] as int? ?? 12,
        cliniciansCount: json['cliniciansCount'] as int? ?? 4,
      );
}
