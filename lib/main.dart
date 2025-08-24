import 'package:flutter/material.dart';
import 'package:todo_app/auth/login_page.dart';
import 'package:todo_app/screens/launcher_page.dart';
import 'package:todo_app/themes/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modern Todo App',
      theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
      home: const LauncherPage(),
    );
  }
}
