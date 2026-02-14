class User {
  final int? id;
  final String username;
  final String email;
  final String pwd;
  final double weight;
  final double height;
  final double bmi;
  final String bmiType;
  final double normalWeight;

  User({
    this.id,
    required this.username,
    required this.email,
    required this.pwd,
    required this.weight,
    required this.height,
  })  : bmi = calculateBmi(weight, height),
        bmiType = determineBmiType(calculateBmi(weight, height)),
        normalWeight = calculateNormalWeight(height);

  User.fromDatabase({
    this.id,
    required this.username,
    required this.email,
    required this.pwd,
    required this.weight,
    required this.height,
    required this.bmi,
    required this.bmiType,
    required this.normalWeight,
  });

  static double calculateBmi(double weight, double height) {
    return weight / ((height / 100) * (height / 100));
  }

  static String determineBmiType(double bmi) {
    if (bmi < 18.5) {
      return 'Underweight';
    } else if (bmi < 25) {
      return 'Normal weight';
    } else if (bmi < 30) {
      return 'Overweight';
    } else if (bmi < 35) {
      return 'Obesity';
    } else {
      return 'Severe Obesity';
    }
  }

  static double calculateNormalWeight(double height) {
    double heightMeter = height / 100;
    return 22 * (heightMeter * heightMeter);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'pwd': pwd,
      'weight': weight,
      'height': height,
      'bmi': bmi,
      'bmi_Type': bmiType,
      'normal_weight': normalWeight,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User.fromDatabase(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      pwd: map['pwd'],
      weight: map['weight'],
      height: map['height'],
      bmi: map['bmi'],
      bmiType: map['bmi_Type'],
      normalWeight: map['normal_weight'],
    );
  }
}
