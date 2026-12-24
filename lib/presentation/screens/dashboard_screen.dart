import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/presentation/native_actions.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';
import 'package:year_dots/presentation/widgets/glass_card.dart';
import 'package:year_dots/presentation/widgets/phone_frame_preview.dart';
import 'package:year_dots/presentation/screens/countdown_screen.dart';
import 'package:year_dots/presentation/screens/customizer_screen.dart';
import 'package:year_dots/presentation/screens/settings_screen.dart';
import 'package:year_dots/presentation/screens/special_days_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<HomeViewModel>(context);
    final progress = viewModel.progress;
    final theme = viewModel.selectedTheme;
    final isDark = viewModel.isDarkMode;
    
    // Theme-aware colors
    final backgroundColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textWhite : Colors.black87;
    final secondaryTextColor = isDark ? AppColors.textSecondary : Colors.black54;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "YearDots",
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.settings_outlined, color: secondaryTextColor),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Main Content Scrollable
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Phone Preview (Hero)
                    SizedBox(
                      height: 500,
                      child: Center(
                        child: SizedBox(
                          width: 260,
                          child: PhoneFramePreview(progress: progress, theme: theme),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: GlassCard(
                            isDark: isDark,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.pie_chart_outline, color: AppColors.primary, size: 20),
                                    const SizedBox(width: 8),
                                    Text("COMPLETE", style: TextStyle(fontFamily: 'SplineSans', color: secondaryTextColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "${progress.percent}%",
                                  style: TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 32, fontWeight: FontWeight.bold, color: textColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GlassCard(
                            isDark: isDark,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.hourglass_bottom, color: AppColors.primary, size: 20),
                                    const SizedBox(width: 8),
                                    Text("DAYS LEFT", style: TextStyle(fontFamily: 'SplineSans', color: secondaryTextColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "${progress.daysLeft}",
                                  style: TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 32, fontWeight: FontWeight.bold, color: textColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Actions Card
                    GlassCard(
                      isDark: isDark,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          for (final (icon, title, subtitle, onTap) in [
                            (
                              Icons.palette_outlined,
                              "Customize Style",
                              "Themes, colors & layout",
                              () => _open(context, const CustomizerScreen()),
                            ),
                            (
                              Icons.flag_outlined,
                              "Countdown",
                              viewModel.isCountdownOn ? "Showing “${viewModel.countdown!.title}”" : "Count the days to your own date",
                              () => _open(context, const CountdownScreen()),
                            ),
                            (
                              Icons.cake_outlined,
                              "Special Days",
                              "Birthdays & holidays in their own color",
                              () => _open(context, const SpecialDaysScreen()),
                            ),
                            (
                              Icons.wallpaper,
                              "Set Live Wallpaper",
                              "Updates daily automatically",
                              () => openWallpaperPicker(context),
                            ),
                            (
                              Icons.widgets_outlined,
                              "Add Home Screen Widget",
                              "Keep your own wallpaper",
                              () => addHomeScreenWidget(context),
                            ),
                          ]) ...[
                            if (icon != Icons.palette_outlined)
                              Divider(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05), height: 1),
                            ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.backgroundDark : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Icon(icon, color: secondaryTextColor),
                              ),
                              title: Text(title, style: TextStyle(fontFamily: 'SplineSans', color: textColor, fontWeight: FontWeight.w600)),
                              subtitle: Text(subtitle, style: TextStyle(fontFamily: 'SplineSans', color: secondaryTextColor, fontSize: 12)),
                              trailing: Icon(Icons.arrow_forward_ios, size: 16, color: secondaryTextColor),
                              onTap: onTap,
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
