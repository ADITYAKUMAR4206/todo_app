import 'package:flutter/material.dart';
import 'package:todo_app/auth/login_page.dart';
import 'package:todo_app/db/db_helper.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  bool isLoading = false;

  void resetPassword() async {
    String email = emailController.text.trim();
    String newPass = passController.text.trim();

    if (email.isEmpty || newPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and new password')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Check if user exists
    final user = await DBHelper.getLoggedInUser(); // better: we need a function to get user by email
    final db = await DBHelper().database;
    final res = await db.query("users", where: "email=?", whereArgs: [email]);

    if (res.isNotEmpty) {
      // User exists, update password
      await DBHelper.updatePassword(email, newPass);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully')),
      );

      // Go to login page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User with this email does not exist')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(35),
        child: Center(
          child: Column(
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "New Password"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : resetPassword,
                child: isLoading
                    ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
                    : const Text('Create'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
