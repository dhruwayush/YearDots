import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/core/constants/app_theme.dart';
import 'package:year_dots/presentation/native_actions.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';
import 'package:year_dots/presentation/widgets/phone_frame_preview.dart';

class CustomizerScreen extends StatelessWidget {
  const CustomizerScreen({super.key});

  // For the highlight and the text
  static const List<Color> _colorPalette = [
    Colors.white,
    AppColors.primary,
    Color(0xFFFFD740),
    Color(0xFFFF4081),
    Color(0xFF00E676),
    Color(0xFF76FF03),
    Color(0xFFD500F9),
    Color(0xFFFF6D00),
    Color(0xFF80DEEA),
    Color(0xFFFFAB91),
    Color(0xFFF48FB1),
    Color(0xFFCE93D8),
    Color(0xFF2979FF),
    Color(0xFF3D5AFE),
    Color(0xFF607D8B),
    Color(0xFF1F2937), // For light backgrounds
  ];

  static const List<Color> _backgroundPalette = [
    Color(0xFF0F172A), // Default
    AppColors.backgroundDark,
    Colors.black,
    Color(0xFF1A237E),
    Color(0xFF000051),
    Color(0xFF1B5E20),
    Color(0xFF263238),
    Color(0xFF3E2723),
    Color(0xFF212121),
    Color(0xFF311B92),
    Color(0xFF0D47A1),
    Color(0xFFB71C1C),
    Color(0xFFF7F3EA),
    Color(0xFFE3F4EC),
    Colors.white,
  ];

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<HomeViewModel>(context);
    final theme = viewModel.selectedTheme;
    final progress = viewModel.progress;
    final isDark = viewModel.isDarkMode;
    
    // Theme-aware colors
    final backgroundColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textWhite : Colors.black87;
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final surfaceDarkerColor = isDark ? AppColors.surfaceDarker : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Text("Customize Wallpaper", style: TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                         viewModel.setTheme(AppTheme.defaults);
                    },
                    child: const Text("Reset", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),

            // Preview Area (Top Half)
            Expanded(
              flex: 5,
              child: Center(
                child: SizedBox(
                   width: 240, 
                   child: PhoneFramePreview(progress: progress, theme: theme)
                ),
              ),
            ),

            // Controls Area (Bottom Half)
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, -4))
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Drag Handle
                    Container(width: 48, height: 6, decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.black12, borderRadius: BorderRadius.circular(3))),
                    
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          // Section: Themes
                          _buildSectionHeader("Themes", secondaryTextColor),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 92,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: ThemePreset.all.length,
                              separatorBuilder: (context, index) => const SizedBox(width: 12),
                              itemBuilder: (context, index) => _buildPreset(viewModel, ThemePreset.all[index], isDark, textColor),
                            ),
                          ),

                          const SizedBox(height: 32),
                          // Section: Dot Style
                          _buildSectionHeader("Dot Style", secondaryTextColor),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildStyleOption(
                                "Round", 
                                Icons.circle, 
                                theme.dotStyle == DotStyle.round,
                                () => viewModel.setTheme(theme.copyWith(dotStyle: DotStyle.round)),
                                isDark,
                                textColor,
                                surfaceDarkerColor,
                              ),
                              const SizedBox(width: 16),
                              _buildStyleOption(
                                "Square", 
                                Icons.square_rounded, 
                                theme.dotStyle == DotStyle.square,
                                () => viewModel.setTheme(theme.copyWith(dotStyle: DotStyle.square)),
                                isDark,
                                textColor,
                                surfaceDarkerColor,
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // Section: Position and size
                          _buildSectionHeader("Position", secondaryTextColor),
                          const SizedBox(height: 4),
                          Text("Move the dots clear of your lock screen clock.", style: TextStyle(color: secondaryTextColor, fontSize: 12)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              for (final (label, icon, position) in const [
                                ("Top", Icons.vertical_align_top, DotPosition.top),
                                ("Middle", Icons.vertical_align_center, DotPosition.middle),
                                ("Bottom", Icons.vertical_align_bottom, DotPosition.bottom),
                              ]) ...[
                                if (position != DotPosition.top) const SizedBox(width: 12),
                                _buildStyleOption(
                                  label,
                                  icon,
                                  theme.dotPosition == position,
                                  () => viewModel.setTheme(theme.copyWith(dotPosition: position)),
                                  isDark,
                                  textColor,
                                  surfaceDarkerColor,
                                ),
                              ],
                            ],
                          ),

                          const SizedBox(height: 32),
                          _buildSectionHeader("Size", secondaryTextColor),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              for (final (label, icon, size) in const [
                                ("Small", Icons.photo_size_select_small, DotSize.small),
                                ("Medium", Icons.photo_size_select_large, DotSize.medium),
                                ("Large", Icons.photo_size_select_actual_outlined, DotSize.large),
                              ]) ...[
                                if (size != DotSize.small) const SizedBox(width: 12),
                                _buildStyleOption(
                                  label,
                                  icon,
                                  theme.dotSize == size,
                                  () => viewModel.setTheme(theme.copyWith(dotSize: size)),
                                  isDark,
                                  textColor,
                                  surfaceDarkerColor,
                                ),
                              ],
                            ],
                          ),

                          const SizedBox(height: 32),
                          // Section: Highlight Color (Dot)
                          _buildSectionHeader("Highlight Color", secondaryTextColor),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 60,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _colorPalette.length,
                              itemBuilder: (context, index) {
                                return _buildColorOption(viewModel, _colorPalette[index], isText: false, isDark: isDark);
                              },
                            ),
                          ),

                          const SizedBox(height: 32),
                          // Section: Background Color
                          _buildSectionHeader("Background Color", secondaryTextColor),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 60,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _backgroundPalette.length,
                              itemBuilder: (context, index) {
                                return _buildColorOption(viewModel, _backgroundPalette[index], isText: false, isBackground: true, isDark: isDark);
                              },
                            ),
                          ),
                          
                          const SizedBox(height: 32),

                          // Section: Grid Density
                          _buildSectionHeader("Dots per Row", secondaryTextColor),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildStyleOption(
                                "Fewer", 
                                Icons.grid_view, 
                                theme.gridColumns == 12,
                                () => viewModel.setTheme(theme.copyWith(gridColumns: 12)),
                                isDark,
                                textColor,
                                surfaceDarkerColor,
                              ),
                              const SizedBox(width: 12),
                              _buildStyleOption(
                                "Standard", 
                                Icons.grid_on, 
                                theme.gridColumns == 15,
                                () => viewModel.setTheme(theme.copyWith(gridColumns: 15)),
                                isDark,
                                textColor,
                                surfaceDarkerColor,
                              ),
                              const SizedBox(width: 12),
                              _buildStyleOption(
                                "More", 
                                Icons.apps, 
                                theme.gridColumns == 19,
                                () => viewModel.setTheme(theme.copyWith(gridColumns: 19)),
                                isDark,
                                textColor,
                                surfaceDarkerColor,
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),
                          // Section: Text Visibility & Color
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                               _buildSectionHeader("Text Details", secondaryTextColor),
                               Switch(
                                 value: theme.showText,
                                 activeThumbColor: AppColors.primary,
                                 onChanged: (val) {
                                   viewModel.setTheme(theme.copyWith(showText: val));
                                 },
                               )
                            ],
                          ),
                          const SizedBox(height: 12),
                          
                          if (theme.showText) ...[
                            SizedBox(
                              height: 60,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _colorPalette.length,
                                itemBuilder: (context, index) {
                                  return _buildColorOption(viewModel, _colorPalette[index], isText: true, isDark: isDark);
                                },
                              ),
                            ),
                          ] else 
                             Text("Text overlay hidden on wallpaper.", style: TextStyle(color: secondaryTextColor.withValues(alpha: 0.5), fontSize: 12)),
                          
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Apply Button Floating
      floatingActionButton: Container(
        width: MediaQuery.of(context).size.width - 48,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: ElevatedButton(
          onPressed: () async {
             await openWallpaperPicker(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surfaceDarker,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 0,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Set Live Wallpaper", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Icon(Icons.wallpaper)
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0, color: textColor),
    );
  }

  Widget _buildStyleOption(String label, IconData icon, bool isSelected, VoidCallback onTap, bool isDark, Color textColor, Color surfaceDarkerColor) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected 
                ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05))
                : surfaceDarkerColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? AppColors.primary : (isDark ? Colors.white10 : Colors.black12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: isSelected ? AppColors.primary : (isDark ? Colors.white24 : Colors.black26)),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: isSelected ? textColor : (isDark ? Colors.white60 : Colors.black54), fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorOption(HomeViewModel viewModel, Color color, {required bool isText, bool isBackground = false, required bool isDark}) {
    Color currentVal;
    if (isBackground) {
        currentVal = viewModel.selectedTheme.background;
    } else if (isText) {
        currentVal = viewModel.selectedTheme.textPrimary;
    } else {
        currentVal = viewModel.selectedTheme.dotToday;
    }
    
    final isSelected = currentVal == color;
    
    return GestureDetector(
      onTap: () {
        final theme = viewModel.selectedTheme;
        if (isBackground) {
          viewModel.setTheme(theme.withBackground(color));
        } else if (isText) {
          viewModel.setTheme(theme.copyWith(textPrimary: color));
        } else {
          viewModel.setTheme(theme.copyWith(dotToday: color));
        }
      },
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected 
              ? Border.all(color: isDark ? Colors.white : Colors.black, width: 3) 
              : Border.all(color: isDark ? Colors.white10 : Colors.black12),
          boxShadow: [if (isSelected) BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10)],
        ),
        child: isSelected ? Icon(Icons.check, color: color.computeLuminance() > 0.5 ? Colors.black54 : Colors.white) : null,
      ),
    );
  }

  Widget _buildPreset(HomeViewModel viewModel, ThemePreset preset, bool isDark, Color textColor) {
    final isSelected = viewModel.selectedTheme.matchesPreset(preset);
    final colors = AppTheme.defaults.withPreset(preset);

    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () => viewModel.setTheme(viewModel.selectedTheme.withPreset(preset)),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: preset.background,
                borderRadius: BorderRadius.circular(16),
                border: isSelected
                    ? Border.all(color: AppColors.primary, width: 3)
                    : Border.all(color: isDark ? Colors.white10 : Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  for (final color in [colors.dotPassed, colors.dotToday, colors.dotFuture])
                    CircleAvatar(radius: 6, backgroundColor: color),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(preset.name, style: TextStyle(color: textColor, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
