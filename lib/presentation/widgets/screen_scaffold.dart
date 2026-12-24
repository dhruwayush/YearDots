import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';

/// Page with a back button and title, in the app's light or dark colours.
class ScreenScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? floatingActionButton;

  const ScreenScaffold({super.key, required this.title, required this.children, this.floatingActionButton});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<HomeViewModel>().isDarkMode;
    final textColor = isDark ? AppColors.textWhite : Colors.black87;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title, style: TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
      ),
      floatingActionButton: floatingActionButton,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
        children: children,
      ),
    );
  }
}
