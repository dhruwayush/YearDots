import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/presentation/screens/dashboard_screen.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: Consumer<HomeViewModel>(
        builder: (context, viewModel, child) {
          return MaterialApp(
            title: 'YearDots',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF13C8EC), // Cyan
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF13C8EC), // Cyan
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            themeMode: viewModel.themeMode,
            home: const DashboardScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
