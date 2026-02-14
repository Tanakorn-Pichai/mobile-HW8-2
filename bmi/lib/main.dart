import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.db;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: UserList(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class UserList extends StatefulWidget {
  const UserList({super.key});

  @override
  State<UserList> createState() => _UserListState();
}

class _UserListState extends State<UserList> {
  List<User> users = [];

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final fetchedUsers = await DatabaseHelper.instance.getUsers();
    setState(() {
      users = fetchedUsers;
    });
  }

  Widget getBmiImage(String bmiType) {
    final map = {
      "Underweight": "bmi-1.png",
      "Normal weight": "bmi-2.png",
      "Overweight": "bmi-3.png",
      "Obesity": "bmi-4.png",
      "Severe Obesity": "bmi-5.png",
    };

    return Image.asset(
      "assets/images/${map[bmiType] ?? "bmi-5.png"}",
      height: 80,
    );
  }

  // ================= ADD =================
  void _addUser() {
    TextEditingController name = TextEditingController();
    TextEditingController email = TextEditingController();
    TextEditingController pwd = TextEditingController();
    TextEditingController weight = TextEditingController();
    TextEditingController height = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add User"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Username"),
              ),
              TextField(
                controller: email,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: pwd,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true,
              ),
              TextField(
                controller: weight,
                decoration: const InputDecoration(labelText: "Weight (kg)"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: height,
                decoration: const InputDecoration(labelText: "Height (cm)"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final w = double.tryParse(weight.text);
              final h = double.tryParse(height.text);

              if (name.text.isEmpty ||
                  email.text.isEmpty ||
                  pwd.text.isEmpty ||
                  w == null ||
                  h == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please fill all fields correctly"),
                  ),
                );
                return;
              }

              final user = User(
                username: name.text,
                email: email.text,
                pwd: pwd.text,
                weight: w,
                height: h,
              );

              await DatabaseHelper.instance.insertUser(user);
              Navigator.pop(context);
              _fetchUsers();
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // ================= EDIT =================
  void _editUser(User user) {
    TextEditingController name = TextEditingController(text: user.username);
    TextEditingController email = TextEditingController(text: user.email);
    TextEditingController pwd = TextEditingController(text: user.pwd);
    TextEditingController weight = TextEditingController(
      text: user.weight.toString(),
    );
    TextEditingController height = TextEditingController(
      text: user.height.toString(),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit User"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Username"),
              ),
              TextField(
                controller: email,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: pwd,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true,
              ),
              TextField(
                controller: weight,
                decoration: const InputDecoration(labelText: "Weight (kg)"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: height,
                decoration: const InputDecoration(labelText: "Height (cm)"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final w = double.tryParse(weight.text);
              final h = double.tryParse(height.text);

              if (name.text.isEmpty ||
                  email.text.isEmpty ||
                  pwd.text.isEmpty ||
                  w == null ||
                  h == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please fill all fields correctly"),
                  ),
                );
                return;
              }

              final updatedUser = User(
                id: user.id,
                username: name.text,
                email: email.text,
                pwd: pwd.text,
                weight: w,
                height: h,
              );

              await DatabaseHelper.instance.updateUser(updatedUser);
              Navigator.pop(context);
              _fetchUsers();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  Future<void> _deleteUser(int id) async {
    await DatabaseHelper.instance.deleteUser(id);
    _fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Show Users List")),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (_, index) {
          final user = users[index];
          final diff = (user.weight - user.normalWeight).abs();

          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Username: ${user.username}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text("BMI: ${user.bmi.toStringAsFixed(2)}"),
                  Text("Type: ${user.bmiType}"),
                  Text(
                    "Normal Weight: ${user.normalWeight.toStringAsFixed(2)} kg",
                  ),
                  if (user.bmiType == "Overweight" ||
                      user.bmiType == "Obesity" ||
                      user.bmiType == "Severe Obesity")
                    Text(
                      "Need to lose ${diff.toStringAsFixed(2)} kg",
                      style: const TextStyle(color: Colors.red),
                    ),
                  if (user.bmiType == "Underweight")
                    Text(
                      "Need to gain ${diff.toStringAsFixed(2)} kg",
                      style: const TextStyle(color: Colors.orange),
                    ),
                  const SizedBox(height: 10),
                  getBmiImage(user.bmiType),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _editUser(user),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteUser(user.id!),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addUser,
        child: const Icon(Icons.add),
      ),
    );
  }
}
