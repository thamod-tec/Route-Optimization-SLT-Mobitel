enum UserType { technician, supervisor }

class User {
  final String id;
  final String username;
  final UserType userType;
  final String? area;
  final String? supervisorId;

  User({
    required this.id,
    required this.username,
    required this.userType,
    this.area,
    this.supervisorId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'userType': userType.toString(),
      'area': area,
      'supervisorId': supervisorId,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      userType: json['userType'] == 'UserType.technician' 
          ? UserType.technician 
          : UserType.supervisor,
      area: json['area'],
      supervisorId: json['supervisorId'],
    );
  }
}
