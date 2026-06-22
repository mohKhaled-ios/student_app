// // ════════════════════════════════════════════════════
// //  profile_page.dart
// //  صفحة الملف الشخصي للمستخدم
// //  تعرض معلومات المستخدم وتسمح بتعديل بعض البيانات
// // ════════════════════════════════════════════════════

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../cubits/auth/auth_cubit.dart';
// import '../../cubits/theme/theme_cubit.dart';
// import '../../../data/models/user_model.dart';
// import '../../widgets/app_widgets.dart';

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   late UserModel _user;
//   bool _isEditing = false;
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _nameController;
//   late TextEditingController _phoneController;
//   late TextEditingController _emailController;

//   @override
//   void initState() {
//     super.initState();
//     final auth = context.read<AuthCubit>().state;
//     if (auth is AuthAuthenticated) {
//       _user = auth.user;
//       _nameController = TextEditingController(text: _user.name);
//       _phoneController = TextEditingController(text: _user.phone ?? '');
//       _emailController = TextEditingController(text: _user.email);
//     }
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _phoneController.dispose();
//     _emailController.dispose();
//     super.dispose();
//   }

//   String _getRoleLabel(String role) {
//     switch (role) {
//       case 'admin':
//         return 'مدير النظام';
//       case 'teacher':
//         return 'معلم';
//       case 'student':
//         return 'طالب';
//       case 'parent':
//         return 'ولي أمر';
//       default:
//         return role;
//     }
//   }

//   IconData _getRoleIcon(String role) {
//     switch (role) {
//       case 'admin':
//         return Icons.admin_panel_settings_rounded;
//       case 'teacher':
//         return Icons.school_rounded;
//       case 'student':
//         return Icons.person_rounded;
//       case 'parent':
//         return Icons.family_restroom_rounded;
//       default:
//         return Icons.person_rounded;
//     }
//   }

//   void _saveChanges() {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isEditing = false);
//       // TODO: Implement update profile API
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('تم تحديث الملف الشخصي')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'الملف الشخصي',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         actions: [
//           IconButton(
//             icon: Icon(_isEditing ? Icons.save_rounded : Icons.edit_rounded),
//             onPressed: () {
//               if (_isEditing) {
//                 _saveChanges();
//               } else {
//                 setState(() => _isEditing = true);
//               }
//             },
//           ),
//         ],
//       ),
//       body: RefreshIndicator(
//         color: AppColors.primary,
//         onRefresh: () async {
//           // TODO: Refresh user data
//         },
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               children: [
//                 // ── Profile Image ──
//                 _buildProfileImage(isDark),

//                 const SizedBox(height: 20),

//                 // ── Role Badge ──
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [AppColors.primary, AppColors.primaryDark],
//                     ),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         _getRoleIcon(_user.role),
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         _getRoleLabel(_user.role),
//                         style: GoogleFonts.cairo(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 24),

//                 // ── Info Cards ──
//                 _buildInfoCard(
//                   icon: Icons.person_outline_rounded,
//                   label: 'الاسم الكامل',
//                   value: _user.name,
//                   isEditing: _isEditing,
//                   controller: _nameController,
//                   isDark: isDark,
//                 ),

//                 const SizedBox(height: 16),

//                 _buildInfoCard(
//                   icon: Icons.email_outlined,
//                   label: 'البريد الإلكتروني',
//                   value: _user.email,
//                   isEditing: false,
//                   controller: null,
//                   isDark: isDark,
//                   enabled: false,
//                 ),

//                 const SizedBox(height: 16),

//                 _buildInfoCard(
//                   icon: Icons.phone_outlined,
//                   label: 'رقم الهاتف',
//                   value: _user.phone ?? 'غير مدخل',
//                   isEditing: _isEditing,
//                   controller: _phoneController,
//                   isDark: isDark,
//                   keyboardType: TextInputType.phone,
//                 ),

//                 if (_user.className != null) ...[
//                   const SizedBox(height: 16),
//                   _buildInfoCard(
//                     icon: Icons.class_outlined,
//                     label: 'الصف الدراسي',
//                     value: _user.className!,
//                     isEditing: false,
//                     controller: null,
//                     isDark: isDark,
//                   ),
//                 ],

//                 const SizedBox(height: 24),

//                 // ── Stats Section ──
//                 _buildStatsSection(isDark),

//                 const SizedBox(height: 24),

//                 // ── Danger Zone (Logout) ──
//                 _buildDangerZone(),

//                 const SizedBox(height: 30),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProfileImage(bool isDark) {
//     return Stack(
//       alignment: Alignment.bottomRight,
//       children: [
//         Container(
//           width: 110,
//           height: 110,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             gradient: LinearGradient(
//               colors: [AppColors.primary, AppColors.primaryDark],
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.primary.withOpacity(0.3),
//                 blurRadius: 12,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: CircleAvatar(
//             radius: 52,
//             backgroundColor: Colors.white,
//             child: CircleAvatar(
//               radius: 50,
//               backgroundColor: AppColors.primaryLight,
//               child: Text(
//                 _user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'U',
//                 style: GoogleFonts.cairo(
//                   fontSize: 40,
//                   fontWeight: FontWeight.w800,
//                   color: AppColors.primary,
//                 ),
//               ),
//             ),
//           ),
//         ),
//         if (_isEditing)
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.primary,
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 2),
//             ),
//             child: const Icon(
//               Icons.camera_alt_rounded,
//               color: Colors.white,
//               size: 18,
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildInfoCard({
//     required IconData icon,
//     required String label,
//     required String value,
//     required bool isEditing,
//     required bool isDark,
//     TextEditingController? controller,
//     bool enabled = true,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Theme.of(context).cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isDark ? AppColors.borderDark : AppColors.borderLight,
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: AppColors.primary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: AppColors.primary, size: 22),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.cairo(
//                     color: isDark
//                         ? AppColors.textSecondDark
//                         : AppColors.textSecondLight,
//                     fontSize: 12,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 if (isEditing && controller != null && enabled)
//                   TextFormField(
//                     controller: controller,
//                     keyboardType: keyboardType,
//                     style: GoogleFonts.cairo(fontSize: 15),
//                     decoration: InputDecoration(
//                       isDense: true,
//                       contentPadding: EdgeInsets.zero,
//                       border: InputBorder.none,
//                       hintText: 'أدخل $label',
//                     ),
//                     validator: (v) {
//                       if (label == 'الاسم الكامل' && (v == null || v.isEmpty)) {
//                         return 'الاسم مطلوب';
//                       }
//                       return null;
//                     },
//                   )
//                 else
//                   Text(
//                     value,
//                     style: GoogleFonts.cairo(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatsSection(bool isDark) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Theme.of(context).cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isDark ? AppColors.borderDark : AppColors.borderLight,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'إحصائيات الحساب',
//             style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: _StatItem(
//                   label: 'عضو منذ',
//                   value: DateFormat(
//                     'MMM yyyy',
//                     'ar',
//                   ).format(DateTime.now()), // TODO: Get from API
//                   isDark: isDark,
//                 ),
//               ),
//               Container(
//                 width: 1,
//                 height: 40,
//                 color: isDark ? AppColors.borderDark : AppColors.borderLight,
//               ),
//               Expanded(
//                 child: _StatItem(
//                   label: 'آخر دخول',
//                   value: DateFormat('dd/MM/yyyy', 'ar').format(DateTime.now()),
//                   isDark: isDark,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDangerZone() {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.error.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.error.withOpacity(0.2)),
//       ),
//       child: Column(
//         children: [
//           ListTile(
//             leading: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppColors.error.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(
//                 Icons.logout_rounded,
//                 color: AppColors.error,
//                 size: 20,
//               ),
//             ),
//             title: Text(
//               'تسجيل الخروج',
//               style: GoogleFonts.cairo(
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.error,
//               ),
//             ),
//             subtitle: Text(
//               'تسجيل الخروج من التطبيق',
//               style: GoogleFonts.cairo(fontSize: 12),
//             ),
//             trailing: OutlinedButton(
//               onPressed: () async {
//                 final confirmed = await showDialog<bool>(
//                   context: context,
//                   builder: (_) => AlertDialog(
//                     title: Text(
//                       'تسجيل الخروج',
//                       style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//                     ),
//                     content: Text(
//                       'هل أنت متأكد من تسجيل الخروج؟',
//                       style: GoogleFonts.cairo(),
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, false),
//                         child: Text('إلغاء', style: GoogleFonts.cairo()),
//                       ),
//                       ElevatedButton(
//                         onPressed: () => Navigator.pop(context, true),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.error,
//                         ),
//                         child: Text('خروج', style: GoogleFonts.cairo()),
//                       ),
//                     ],
//                   ),
//                 );
//                 if (confirmed == true && context.mounted) {
//                   await context.read<AuthCubit>().logout();
//                   if (context.mounted) {
//                     Navigator.pushReplacementNamed(context, '/login');
//                   }
//                 }
//               },
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: AppColors.error),
//                 foregroundColor: AppColors.error,
//               ),
//               child: Text('تسجيل الخروج', style: GoogleFonts.cairo()),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _StatItem extends StatelessWidget {
//   final String label;
//   final String value;
//   final bool isDark;

//   const _StatItem({
//     required this.label,
//     required this.value,
//     required this.isDark,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.cairo(
//             color: isDark
//                 ? AppColors.textSecondDark
//                 : AppColors.textSecondLight,
//             fontSize: 12,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           value,
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 14),
//         ),
//       ],
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  profile_page.dart - صفحة الملف الشخصي
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/theme/theme_cubit.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late UserModel _user;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      _user = auth.user;
      _nameController = TextEditingController(text: _user.name);
      _phoneController = TextEditingController(text: _user.phone ?? '');
      _emailController = TextEditingController(text: _user.email);
    } else {
      // Fallback
      _nameController = TextEditingController();
      _phoneController = TextEditingController();
      _emailController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'مدير النظام';
      case 'teacher':
        return 'معلم';
      case 'student':
        return 'طالب';
      case 'parent':
        return 'ولي أمر';
      default:
        return role;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'teacher':
        return Icons.school_rounded;
      case 'student':
        return Icons.person_rounded;
      case 'parent':
        return Icons.family_restroom_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم تحديث الملف الشخصي')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الملف الشخصي',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save_rounded : Icons.edit_rounded),
            onPressed: () {
              if (_isEditing) {
                _saveChanges();
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {},
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildProfileImage(isDark),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getRoleIcon(_user.role),
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _getRoleLabel(_user.role),
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildInfoCard(
                  icon: Icons.person_outline_rounded,
                  label: 'الاسم الكامل',
                  value: _user.name,
                  isEditing: _isEditing,
                  controller: _nameController,
                  isDark: isDark,
                ),
                const SizedBox(height: 16),
                _buildInfoCard(
                  icon: Icons.email_outlined,
                  label: 'البريد الإلكتروني',
                  value: _user.email,
                  isEditing: false,
                  controller: null,
                  isDark: isDark,
                  enabled: false,
                ),
                const SizedBox(height: 16),
                _buildInfoCard(
                  icon: Icons.phone_outlined,
                  label: 'رقم الهاتف',
                  value: _user.phone ?? 'غير مدخل',
                  isEditing: _isEditing,
                  controller: _phoneController,
                  isDark: isDark,
                  keyboardType: TextInputType.phone,
                ),
                if (_user.className != null) ...[
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.class_outlined,
                    label: 'الصف الدراسي',
                    value: _user.className!,
                    isEditing: false,
                    controller: null,
                    isDark: isDark,
                  ),
                ],
                const SizedBox(height: 24),
                _buildStatsSection(isDark),
                const SizedBox(height: 24),
                _buildDangerZone(),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(bool isDark) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 52,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                _user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'U',
                style: GoogleFonts.cairo(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
        if (_isEditing)
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required bool isEditing,
    required bool isDark,
    TextEditingController? controller,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: isDark
                        ? AppColors.textSecondDark
                        : AppColors.textSecondLight,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                if (isEditing && controller != null && enabled)
                  TextFormField(
                    controller: controller,
                    keyboardType: keyboardType,
                    style: GoogleFonts.cairo(fontSize: 15),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      hintText: 'أدخل $label',
                    ),
                    validator: (v) {
                      if (label == 'الاسم الكامل' && (v == null || v.isEmpty)) {
                        return 'الاسم مطلوب';
                      }
                      return null;
                    },
                  )
                else
                  Text(
                    value,
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إحصائيات الحساب',
            style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'عضو منذ',
                  value: DateFormat('MMM yyyy', 'ar').format(DateTime.now()),
                  isDark: isDark,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
              Expanded(
                child: _StatItem(
                  label: 'آخر دخول',
                  value: DateFormat('dd/MM/yyyy', 'ar').format(DateTime.now()),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.logout_rounded,
            color: AppColors.error,
            size: 20,
          ),
        ),
        title: Text(
          'تسجيل الخروج',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.w600,
            color: AppColors.error,
          ),
        ),
        subtitle: Text(
          'تسجيل الخروج من التطبيق',
          style: GoogleFonts.cairo(fontSize: 12),
        ),
        trailing: OutlinedButton(
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: Text(
                  'تسجيل الخروج',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                ),
                content: Text(
                  'هل أنت متأكد من تسجيل الخروج؟',
                  style: GoogleFonts.cairo(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text('إلغاء', style: GoogleFonts.cairo()),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    child: Text('خروج', style: GoogleFonts.cairo()),
                  ),
                ],
              ),
            );
            if (confirmed == true && context.mounted) {
              await context.read<AuthCubit>().logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            }
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.error),
            foregroundColor: AppColors.error,
          ),
          child: Text('تسجيل الخروج', style: GoogleFonts.cairo()),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _StatItem({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            color: isDark
                ? AppColors.textSecondDark
                : AppColors.textSecondLight,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ],
    );
  }
}
