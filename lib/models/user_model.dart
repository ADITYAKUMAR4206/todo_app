class User {
  int? id;
  String email;
  String password;
  String name;
  String? profilePic; // local path to image
  int isLoggedIn;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.name,
    this.profilePic,
    this.isLoggedIn = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'name': name,
      'profilePic': profilePic,
      'isLoggedIn': isLoggedIn,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      password: map['password'],
      name: map['name'],
      profilePic: map['profilePic'],
      isLoggedIn: map['isLoggedIn'],
    );
  }
}
