class User {
  final String roll;
  final String name;
  final String club;
  
  User({
    required this.roll,
    required this.name,
    required this.club,
  });

  factory User.fromCsv(List<String> data) {
    return User(
      roll: data[0],
      name: data[1],
      club: data[2],
    );
  }
}