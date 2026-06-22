// // ════════════════════════════════════════════════════
// //  settings_page.dart
// //  صفحة الإعدادات
// //  تشمل: تبديل الثيم، اللغة، الإشعارات، وغيرها
// // ════════════════════════════════════════════════════

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../cubits/theme/theme_cubit.dart';

// class SettingsPage extends StatefulWidget {
//   const SettingsPage({super.key});

//   @override
//   State<SettingsPage> createState() => _SettingsPageState();
// }

// class _SettingsPageState extends State<SettingsPage> {
//   bool _notificationsEnabled = true;
//   bool _soundEnabled = true;
//   String _selectedLanguage = 'ar';

//   @override
//   void initState() {
//     super.initState();
//     _loadSettings();
//   }

//   Future<void> _loadSettings() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _notificationsEnabled = prefs.getBool('notifications') ?? true;
//       _soundEnabled = prefs.getBool('sound') ?? true;
//       _selectedLanguage = prefs.getString('language') ?? 'ar';
//     });
//   }

//   Future<void> _saveSettings() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('notifications', _notificationsEnabled);
//     await prefs.setBool('sound', _soundEnabled);
//     await prefs.setString('language', _selectedLanguage);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'الإعدادات',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(20),
//         children: [
//           // ── Appearance Section ──
//           _buildSectionHeader('المظهر'),
//           const SizedBox(height: 8),

//           Card(
//             elevation: 0,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//               side: BorderSide(
//                 color: isDark ? AppColors.borderDark : AppColors.borderLight,
//               ),
//             ),
//             child: SwitchListTile(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//               title: Text(
//                 'الوضع الليلي',
//                 style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
//               ),
//               subtitle: Text(
//                 'تبديل بين الوضع الفاتح والداكن',
//                 style: GoogleFonts.cairo(fontSize: 12),
//               ),
//               secondary: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.primary.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(
//                   isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
//                   color: AppColors.primary,
//                 ),
//               ),
//               value: isDark,
//               onChanged: (value) {
//                 context.read<ThemeCubit>().toggleTheme();
//               },
//               activeColor: AppColors.primary,
//             ),
//           ),

//           const SizedBox(height: 20),

//           // ── Notifications Section ──
//           _buildSectionHeader('الإشعارات'),
//           const SizedBox(height: 8),

//           Card(
//             elevation: 0,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//               side: BorderSide(
//                 color: isDark ? AppColors.borderDark : AppColors.borderLight,
//               ),
//             ),
//             child: Column(
//               children: [
//                 SwitchListTile(
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//                   title: Text(
//                     'الإشعارات',
//                     style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
//                   ),
//                   subtitle: Text(
//                     'استلام إشعارات الامتحانات والدرجات',
//                     style: GoogleFonts.cairo(fontSize: 12),
//                   ),
//                   secondary: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: AppColors.primary.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(
//                       Icons.notifications_rounded,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                   value: _notificationsEnabled,
//                   onChanged: (value) {
//                     setState(() => _notificationsEnabled = value);
//                     _saveSettings();
//                   },
//                   activeColor: AppColors.primary,
//                 ),
//                 const Divider(height: 1),
//                 SwitchListTile(
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//                   title: Text(
//                     'الأصوات',
//                     style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
//                   ),
//                   subtitle: Text(
//                     'تشغيل الأصوات عند استلام الإشعارات',
//                     style: GoogleFonts.cairo(fontSize: 12),
//                   ),
//                   secondary: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: AppColors.primary.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(
//                       Icons.volume_up_rounded,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                   value: _soundEnabled,
//                   onChanged: (value) {
//                     setState(() => _soundEnabled = value);
//                     _saveSettings();
//                   },
//                   activeColor: AppColors.primary,
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 20),

//           // ── Language Section ──
//           _buildSectionHeader('اللغة'),
//           const SizedBox(height: 8),

//           Card(
//             elevation: 0,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//               side: BorderSide(
//                 color: isDark ? AppColors.borderDark : AppColors.borderLight,
//               ),
//             ),
//             child: RadioListTile<String>(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//               title: Text(
//                 'العربية',
//                 style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
//               ),
//               secondary: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.primary.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Text('🇸🇦', style: TextStyle(fontSize: 20)),
//               ),
//               value: 'ar',
//               groupValue: _selectedLanguage,
//               onChanged: (value) {
//                 setState(() => _selectedLanguage = value!);
//                 _saveSettings();
//                 // TODO: Implement language change
//               },
//               activeColor: AppColors.primary,
//             ),
//           ),

//           const SizedBox(height: 20),

//           // ── About Section ──
//           _buildSectionHeader('عن التطبيق'),
//           const SizedBox(height: 8),

//           Card(
//             elevation: 0,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//               side: BorderSide(
//                 color: isDark ? AppColors.borderDark : AppColors.borderLight,
//               ),
//             ),
//             child: Column(
//               children: [
//                 ListTile(
//                   leading: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: AppColors.primary.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(
//                       Icons.info_rounded,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                   title: Text(
//                     'الإصدار',
//                     style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
//                   ),
//                   trailing: Text(
//                     '1.0.0',
//                     style: GoogleFonts.cairo(
//                       color: isDark
//                           ? AppColors.textSecondDark
//                           : AppColors.textSecondLight,
//                     ),
//                   ),
//                 ),
//                 const Divider(height: 1),
//                 ListTile(
//                   leading: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: AppColors.primary.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(
//                       Icons.build_rounded,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                   title: Text(
//                     'تراخيص المكتبات',
//                     style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
//                   ),
//                   trailing: const Icon(
//                     Icons.chevron_right_rounded,
//                     size: 20,
//                     color: AppColors.textSecondLight,
//                   ),
//                   onTap: () {
//                     _showLicensesDialog(context);
//                   },
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 30),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 8, bottom: 4),
//       child: Text(
//         title,
//         style: GoogleFonts.cairo(
//           fontSize: 14,
//           fontWeight: FontWeight.w700,
//           color: AppColors.primary,
//         ),
//       ),
//     );
//   }

//   void _showLicensesDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text(
//           'تراخيص المكتبات',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildLicenseItem('Flutter', 'BSD 3-Clause'),
//               _buildLicenseItem('Dio', 'MIT'),
//               _buildLicenseItem('Bloc', 'MIT'),
//               _buildLicenseItem('Hive', 'Apache 2.0'),
//               _buildLicenseItem('Socket.io', 'MIT'),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: Text('إغلاق', style: GoogleFonts.cairo()),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLicenseItem(String name, String license) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(name, style: GoogleFonts.cairo(fontWeight: FontWeight.w500)),
//           Text(
//             license,
//             style: GoogleFonts.cairo(
//               color: AppColors.textSecondLight,
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  settings_page.dart - صفحة الإعدادات
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../cubits/theme/theme_cubit.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  String _selectedLanguage = 'ar';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _soundEnabled = prefs.getBool('sound') ?? true;
      _selectedLanguage = prefs.getString('language') ?? 'ar';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _notificationsEnabled);
    await prefs.setBool('sound', _soundEnabled);
    await prefs.setString('language', _selectedLanguage);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الإعدادات',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionHeader('المظهر'),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text(
                'الوضع الليلي',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'تبديل بين الوضع الفاتح والداكن',
                style: GoogleFonts.cairo(fontSize: 12),
              ),
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: AppColors.primary,
                ),
              ),
              value: isDark,
              onChanged: (value) {
                context.read<ThemeCubit>().toggleTheme();
              },
              activeColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader('الإشعارات'),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    'الإشعارات',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'استلام إشعارات الامتحانات والدرجات',
                    style: GoogleFonts.cairo(fontSize: 12),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                    _saveSettings();
                  },
                  activeColor: AppColors.primary,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    'الأصوات',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'تشغيل الأصوات عند استلام الإشعارات',
                    style: GoogleFonts.cairo(fontSize: 12),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  value: _soundEnabled,
                  onChanged: (value) {
                    setState(() => _soundEnabled = value);
                    _saveSettings();
                  },
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader('اللغة'),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: RadioListTile<String>(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text(
                'العربية',
                style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
              ),
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('🇸🇦', style: TextStyle(fontSize: 20)),
              ),
              value: 'ar',
              groupValue: _selectedLanguage,
              onChanged: (value) {
                setState(() => _selectedLanguage = value!);
                _saveSettings();
              },
              activeColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader('عن التطبيق'),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.info_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    'الإصدار',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
                  ),
                  trailing: Text(
                    '1.0.0',
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.build_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    'تراخيص المكتبات',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w500),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textSecondLight,
                  ),
                  onTap: () {
                    _showLicensesDialog(context);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 4),
      child: Text(
        title,
        style: GoogleFonts.cairo(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }

  void _showLicensesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'تراخيص المكتبات',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLicenseItem('Flutter', 'BSD 3-Clause'),
              _buildLicenseItem('Dio', 'MIT'),
              _buildLicenseItem('Bloc', 'MIT'),
              _buildLicenseItem('Hive', 'Apache 2.0'),
              _buildLicenseItem('Socket.io', 'MIT'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إغلاق', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }

  Widget _buildLicenseItem(String name, String license) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: GoogleFonts.cairo(fontWeight: FontWeight.w500)),
          Text(
            license,
            style: GoogleFonts.cairo(
              color: AppColors.textSecondLight,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
