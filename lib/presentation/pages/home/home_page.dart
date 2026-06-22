// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:student_app/presentation/pages/home/dashboard_page.dart';
// import 'package:student_app/presentation/pages/setting/settings_page.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/di/injection_container.dart';
// import '../../cubits/grades/grades_cubit.dart';
// import '../../cubits/attendance/attendance_cubit.dart';
// import '../../cubits/exams/exams_cubit.dart';
// import '../../cubits/notifications/notifications_cubit.dart';
// import '../../cubits/auth/auth_cubit.dart';

// import '../grades/grades_page.dart';
// import '../attendance/attendance_page.dart';
// import '../exams/exams_page.dart';
// import '../notifications/notifications_page.dart';
// import '../chat/chat_page.dart';
// import '../materials/materials_page.dart';
// import '../profile/profile_page.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   int _currentIndex = 0;

//   final List<Widget> _pages = const [
//     DashboardPage(),
//     GradesPage(),
//     AttendancePage(),
//     ExamsPage(),
//     MaterialsPage(),
//     ChatPage(),
//     NotificationsPage(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<GradesCubit>(create: (_) => sl<GradesCubit>()),
//         BlocProvider<AttendanceCubit>(create: (_) => sl<AttendanceCubit>()),
//         BlocProvider<ExamsCubit>(create: (_) => sl<ExamsCubit>()),
//         BlocProvider<NotificationsCubit>(
//           create: (_) => sl<NotificationsCubit>()..loadNotifications(),
//         ),
//       ],
//       child: Scaffold(
//         body: IndexedStack(index: _currentIndex, children: _pages),
//         bottomNavigationBar: _buildBottomNav(),
//         drawer: _buildDrawer(),
//       ),
//     );
//   }

//   Widget _buildDrawer() {
//     return BlocBuilder<AuthCubit, AuthState>(
//       builder: (context, state) {
//         final user = state is AuthAuthenticated ? state.user : null;
//         return Drawer(
//           child: SafeArea(
//             child: Column(
//               children: [
//                 // Header
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(20),
//                   decoration: const BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [AppColors.primary, AppColors.primaryDark],
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       CircleAvatar(
//                         radius: 40,
//                         backgroundColor: Colors.white,
//                         child: Text(
//                           user?.name.isNotEmpty == true
//                               ? user!.name[0].toUpperCase()
//                               : 'U',
//                           style: GoogleFonts.cairo(
//                             fontSize: 32,
//                             fontWeight: FontWeight.w800,
//                             color: AppColors.primary,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       Text(
//                         user?.name ?? 'مستخدم',
//                         style: GoogleFonts.cairo(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         user?.email ?? '',
//                         style: GoogleFonts.cairo(
//                           color: Colors.white70,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Menu Items
//                 Expanded(
//                   child: ListView(
//                     padding: EdgeInsets.zero,
//                     children: [
//                       _DrawerItem(
//                         icon: Icons.person_outline_rounded,
//                         title: 'الملف الشخصي',
//                         onTap: () {
//                           Navigator.pop(context);
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const ProfilePage(),
//                             ),
//                           );
//                         },
//                       ),
//                       _DrawerItem(
//                         icon: Icons.settings_outlined,
//                         title: 'الإعدادات',
//                         onTap: () {
//                           Navigator.pop(context);
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => const SettingsPage(),
//                             ),
//                           );
//                         },
//                       ),
//                       const Divider(),
//                       _DrawerItem(
//                         icon: Icons.logout_rounded,
//                         title: 'تسجيل الخروج',
//                         isDestructive: true,
//                         onTap: () async {
//                           Navigator.pop(context);
//                           final confirmed = await showDialog<bool>(
//                             context: context,
//                             builder: (_) => AlertDialog(
//                               title: Text(
//                                 'تسجيل الخروج',
//                                 style: GoogleFonts.cairo(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                               content: Text(
//                                 'هل تريد تسجيل الخروج؟',
//                                 style: GoogleFonts.cairo(),
//                               ),
//                               actions: [
//                                 TextButton(
//                                   onPressed: () =>
//                                       Navigator.pop(context, false),
//                                   child: Text(
//                                     'إلغاء',
//                                     style: GoogleFonts.cairo(),
//                                   ),
//                                 ),
//                                 ElevatedButton(
//                                   onPressed: () => Navigator.pop(context, true),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: AppColors.error,
//                                   ),
//                                   child: Text(
//                                     'خروج',
//                                     style: GoogleFonts.cairo(),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                           if (confirmed == true && context.mounted) {
//                             await context.read<AuthCubit>().logout();
//                             if (context.mounted) {
//                               Navigator.pushReplacementNamed(context, '/login');
//                             }
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildBottomNav() {
//     return BlocBuilder<NotificationsCubit, NotificationsState>(
//       builder: (context, notifState) {
//         final unread = notifState is NotificationsLoaded
//             ? notifState.unreadCount
//             : 0;

//         return BottomNavigationBar(
//           currentIndex: _currentIndex,
//           onTap: (i) => setState(() => _currentIndex = i),
//           type: BottomNavigationBarType.fixed,
//           items: [
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.dashboard_outlined),
//               activeIcon: Icon(Icons.dashboard_rounded),
//               label: 'الرئيسية',
//             ),
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.grade_outlined),
//               activeIcon: Icon(Icons.grade_rounded),
//               label: 'الدرجات',
//             ),
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.fact_check_outlined),
//               activeIcon: Icon(Icons.fact_check_rounded),
//               label: 'الحضور',
//             ),
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.edit_note_outlined),
//               activeIcon: Icon(Icons.edit_note_rounded),
//               label: 'الامتحانات',
//             ),
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.folder_outlined),
//               activeIcon: Icon(Icons.folder_rounded),
//               label: 'المواد',
//             ),
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.chat_bubble_outline_rounded),
//               activeIcon: Icon(Icons.chat_bubble_rounded),
//               label: 'المحادثات',
//             ),
//             BottomNavigationBarItem(
//               icon: _NotifIcon(unread: unread, active: false),
//               activeIcon: _NotifIcon(unread: unread, active: true),
//               label: 'الإشعارات',
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class _DrawerItem extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final VoidCallback onTap;
//   final bool isDestructive;

//   const _DrawerItem({
//     required this.icon,
//     required this.title,
//     required this.onTap,
//     this.isDestructive = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       leading: Icon(icon, color: isDestructive ? AppColors.error : null),
//       title: Text(
//         title,
//         style: GoogleFonts.cairo(
//           color: isDestructive ? AppColors.error : null,
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//       onTap: onTap,
//     );
//   }
// }

// class _NotifIcon extends StatelessWidget {
//   final int unread;
//   final bool active;

//   const _NotifIcon({required this.unread, required this.active});

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Icon(
//           active ? Icons.notifications_rounded : Icons.notifications_outlined,
//         ),
//         if (unread > 0)
//           Positioned(
//             right: -4,
//             top: -4,
//             child: Container(
//               width: 16,
//               height: 16,
//               decoration: const BoxDecoration(
//                 color: AppColors.error,
//                 shape: BoxShape.circle,
//               ),
//               child: Center(
//                 child: Text(
//                   unread > 9 ? '9+' : '$unread',
//                   style: GoogleFonts.cairo(
//                     color: Colors.white,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  home_page.dart - الصفحة الرئيسية مع أزرار Profile و Settings
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_app/presentation/pages/home/dashboard_page.dart';
import 'package:student_app/presentation/pages/setting/settings_page.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/di/injection_container.dart';
import '../../cubits/grades/grades_cubit.dart';
import '../../cubits/attendance/attendance_cubit.dart';
import '../../cubits/exams/exams_cubit.dart';
import '../../cubits/notifications/notifications_cubit.dart';
import '../../cubits/auth/auth_cubit.dart';

import '../grades/grades_page.dart';
import '../attendance/attendance_page.dart';
import '../exams/exams_page.dart';
import '../notifications/notifications_page.dart';
import '../chat/chat_page.dart';
import '../materials/materials_page.dart';
import '../profile/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardPage(),
    GradesPage(),
    AttendancePage(),
    ExamsPage(),
    MaterialsPage(),
    ChatPage(),
    NotificationsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GradesCubit>(create: (_) => sl<GradesCubit>()),
        BlocProvider<AttendanceCubit>(create: (_) => sl<AttendanceCubit>()),
        BlocProvider<ExamsCubit>(create: (_) => sl<ExamsCubit>()),
        BlocProvider<NotificationsCubit>(
          create: (_) => sl<NotificationsCubit>()..loadNotifications(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _getPageTitle(_currentIndex),
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
          ),
          actions: [
            // ✅ أيقونة Profile
            IconButton(
              icon: const Icon(Icons.person_outline_rounded),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
              tooltip: 'الملف الشخصي',
            ),
            // ✅ أيقونة Settings
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
              tooltip: 'الإعدادات',
            ),
          ],
        ),
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: _buildBottomNav(),
        drawer: _buildDrawer(),
      ),
    );
  }

  String _getPageTitle(int index) {
    switch (index) {
      case 0:
        return 'لوحة التحكم';
      case 1:
        return 'الدرجات';
      case 2:
        return 'الحضور والغياب';
      case 3:
        return 'الامتحانات';
      case 4:
        return 'المواد التعليمية';
      case 5:
        return 'الرسائل';
      case 6:
        return 'الإشعارات';
      default:
        return 'الرئيسية';
    }
  }

  Widget _buildDrawer() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        return Drawer(
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        child: Text(
                          user?.name.isNotEmpty == true
                              ? user!.name[0].toUpperCase()
                              : 'U',
                          style: GoogleFonts.cairo(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.name ?? 'مستخدم',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.cairo(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Menu Items
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _DrawerItem(
                        icon: Icons.dashboard_rounded,
                        title: 'الرئيسية',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 0);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.grade_rounded,
                        title: 'الدرجات',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 1);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.fact_check_rounded,
                        title: 'الحضور',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 2);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.edit_note_rounded,
                        title: 'الامتحانات',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 3);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.folder_rounded,
                        title: 'المواد التعليمية',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 4);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.chat_bubble_rounded,
                        title: 'الرسائل',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 5);
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.notifications_rounded,
                        title: 'الإشعارات',
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _currentIndex = 6);
                        },
                      ),
                      const Divider(),
                      _DrawerItem(
                        icon: Icons.person_outline_rounded,
                        title: 'الملف الشخصي',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfilePage(),
                            ),
                          );
                        },
                      ),
                      _DrawerItem(
                        icon: Icons.settings_outlined,
                        title: 'الإعدادات',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsPage(),
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      _DrawerItem(
                        icon: Icons.logout_rounded,
                        title: 'تسجيل الخروج',
                        isDestructive: true,
                        onTap: () async {
                          Navigator.pop(context);
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(
                                'تسجيل الخروج',
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              content: Text(
                                'هل تريد تسجيل الخروج؟',
                                style: GoogleFonts.cairo(),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: Text(
                                    'إلغاء',
                                    style: GoogleFonts.cairo(),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.error,
                                  ),
                                  child: Text(
                                    'خروج',
                                    style: GoogleFonts.cairo(),
                                  ),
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
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, notifState) {
        final unread = notifState is NotificationsLoaded
            ? notifState.unreadCount
            : 0;

        return BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'الرئيسية',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.grade_outlined),
              activeIcon: Icon(Icons.grade_rounded),
              label: 'الدرجات',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.fact_check_outlined),
              activeIcon: Icon(Icons.fact_check_rounded),
              label: 'الحضور',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.edit_note_outlined),
              activeIcon: Icon(Icons.edit_note_rounded),
              label: 'الامتحانات',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.folder_outlined),
              activeIcon: Icon(Icons.folder_rounded),
              label: 'المواد',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              activeIcon: Icon(Icons.chat_bubble_rounded),
              label: 'المحادثات',
            ),
            BottomNavigationBarItem(
              icon: _NotifIcon(unread: unread, active: false),
              activeIcon: _NotifIcon(unread: unread, active: true),
              label: 'الإشعارات',
            ),
          ],
        );
      },
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppColors.error : null,
        size: 22,
      ),
      title: Text(
        title,
        style: GoogleFonts.cairo(
          color: isDestructive ? AppColors.error : null,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _NotifIcon extends StatelessWidget {
  final int unread;
  final bool active;

  const _NotifIcon({required this.unread, required this.active});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          active ? Icons.notifications_rounded : Icons.notifications_outlined,
        ),
        if (unread > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
