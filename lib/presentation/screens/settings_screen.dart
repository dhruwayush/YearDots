import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/core/constants/app_info.dart';
import 'package:year_dots/data/services/wallpaper_service.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<HomeViewModel>(context);
    final isDark = viewModel.isDarkMode;
    final backgroundColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          "Settings",
          style: TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          _buildAppearanceCard(context, viewModel, isDark, textColor, secondaryTextColor, surfaceColor),
          const SizedBox(height: 30),
          
          _buildDonateCard(context),
          const SizedBox(height: 30),

          _buildSectionTitle("LIVE WALLPAPER", textColor: secondaryTextColor),
          const SizedBox(height: 10),
          _buildInfoCard(context, isDark, textColor, secondaryTextColor, surfaceColor),
          
          const SizedBox(height: 30),
          _buildSectionTitle("SUPPORT", textColor: secondaryTextColor),
          const SizedBox(height: 10),
          _buildSupportCard(context, isDark, textColor, secondaryTextColor, surfaceColor),

          const SizedBox(height: 30),
          _buildSectionTitle("TROUBLESHOOTING", textColor: secondaryTextColor),
          const SizedBox(height: 10),
          _buildTroubleshootingCard(context, isDark, textColor, secondaryTextColor, surfaceColor),

          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                Text(
                  "Made by Dhruwayush ⚡",
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 14, 
                    fontWeight: FontWeight.w600,
                    color: secondaryTextColor
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "YearDots v$appVersion",
                  style: TextStyle(color: secondaryTextColor.withValues(alpha: 0.5), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAppearanceCard(BuildContext context, HomeViewModel viewModel, bool isDark, Color textColor, Color secondaryTextColor, Color surfaceColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Dark Mode",
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isDark ? "Dark theme enabled" : "Light theme enabled",
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: isDark,
            onChanged: (_) => viewModel.toggleThemeMode(),
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildDonateCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade400, Colors.pink.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                "Support Development",
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 18, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.white
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "If you enjoy using YearDots, consider supporting its focused development! Your support keeps the dots moving.",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14, 
              height: 1.5, 
              color: Colors.white.withValues(alpha: 0.9)
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _launchUrl(context, failureMessage: 'No UPI app found on this phone.', 'upi://pay?pa=paytmqr28100505010119630dcxadmy@paytm&pn=Paytm%20Merchant&mc=5499&mode=02&orgid=000000&paytmqr=28100505010119630DCXADMY&sign=MEUCIGxKP4ucXxOCaNOYr5HDimqzUxRF7N9W9DOEKvP3oop+AiEAgA85+WNYmc77eGWPn+J8j70KhpinRIgkX5YXOH43BI4=&tn=YearDots'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.pink.shade500,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.volunteer_activism, size: 20),
                  SizedBox(width: 8),
                  Text("Support via UPI", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(BuildContext context, bool isDark, Color textColor, Color secondaryTextColor, Color surfaceColor) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.lightbulb_outline,
            color: Colors.amber,
            title: "Request Feature",
            subtitle: "Have an idea? Let me know!",
            trailing: Icon(Icons.arrow_outward, size: 16, color: secondaryTextColor),
            textColor: textColor,
            secondaryTextColor: secondaryTextColor,
            onTap: () => _launchUrl(context, 'https://yeardots.vercel.app/request.html'),
          ),
          Divider(height: 1, color: secondaryTextColor.withValues(alpha: 0.1), indent: 60, endIndent: 20),
          _buildActionRow(
            icon: Icons.bug_report_outlined,
            color: Colors.redAccent,
            title: "Report Bug",
            subtitle: "Something not working?",
            trailing: Icon(Icons.arrow_outward, size: 16, color: secondaryTextColor),
            textColor: textColor,
            secondaryTextColor: secondaryTextColor,
            onTap: () => _launchUrl(context, 'https://yeardots.vercel.app/bug.html'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context, String url, {String failureMessage = 'Could not open the link.'}) async {
    final messenger = ScaffoldMessenger.of(context);
    var launched = false;
    try {
      launched = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } on PlatformException catch (e) {
      // Thrown when no installed app can open the link.
      debugPrint('Could not launch $url: ${e.message}');
    }
    if (!launched) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }

  Widget _buildSectionTitle(String title, {required Color textColor}) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'SpaceGrotesk',
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, bool isDark, Color textColor, Color secondaryTextColor, Color surfaceColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wallpaper, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Native Live Wallpaper",
                  style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "YearDots uses a native Android Live Wallpaper to update your progress efficiently without background service limitations. Ensure it is set as your active wallpaper.",
            style: TextStyle(color: secondaryTextColor, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                await WallpaperService.openLiveWallpaperPicker();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("Open Wallpaper Settings"),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTroubleshootingCard(BuildContext context, bool isDark, Color textColor, Color secondaryTextColor, Color surfaceColor) {
     return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.refresh,
            color: Colors.orangeAccent,
            title: "Re-open Chooser",
            subtitle: "If wallpaper is stuck or not showing",
            trailing: Icon(Icons.chevron_right, color: secondaryTextColor),
            textColor: textColor,
            secondaryTextColor: secondaryTextColor,
            onTap: () async {
                 await WallpaperService.openLiveWallpaperPicker();
            },
          ),
        ],
      ),
    );
  }

   Widget _buildActionRow({
    required IconData icon, 
    required Color color, 
    required String title, 
    required String subtitle, 
    required Widget trailing, 
    required Color textColor,
    required Color secondaryTextColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
             Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: secondaryTextColor, fontSize: 11)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
