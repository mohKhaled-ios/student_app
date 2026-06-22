
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:dio/dio.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/constants/api_endpoints.dart';
// import '../../../core/di/injection_container.dart';
// import '../../../core/network/dio_client.dart';
// import '../../cubits/auth/auth_cubit.dart';
// import '../../widgets/app_widgets.dart';
// import 'chat_conversation_page.dart';

// class ChatPage extends StatefulWidget {
//   const ChatPage({super.key});

//   @override
//   State<ChatPage> createState() => _ChatPageState();
// }

// class _ChatPageState extends State<ChatPage> {
//   List<Map<String, dynamic>> _chatRooms = [];
//   List<Map<String, dynamic>> _allUsers = [];
//   bool _isLoading = true;
//   bool _isLoadingUsers = false;
//   String? _error;
//   String? _myUserId;
//   int _selectedTab = 0;

//   @override
//   void initState() {
//     super.initState();
//     final auth = context.read<AuthCubit>().state;
//     if (auth is AuthAuthenticated) {
//       _myUserId = auth.user.id;
//     }
//     _loadChatRooms();
//     _loadAllUsers();
//   }

//   Future<void> _loadChatRooms() async {
//     if (!mounted) return;
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     try {
//       final client = sl<DioClient>();
//       final response = await client.get(ApiEndpoints.chatRooms);
//       final List data = response.data is List ? response.data as List : [];

//       if (!mounted) return;
//       setState(() {
//         _chatRooms = data.map((room) {
//           final participants = room['participants'] as List? ?? [];
//           final other = participants.firstWhere(
//             (p) => (p is Map ? p['_id'] : p) != _myUserId,
//             orElse: () => participants.isNotEmpty ? participants.first : null,
//           );
//           final lastMsg = room['lastMessage'];
//           return {
//             'roomId': room['_id'] ?? '',
//             'otherId': other is Map ? other['_id'] ?? '' : other ?? '',
//             'otherName': other is Map ? other['name'] ?? 'مستخدم' : 'مستخدم',
//             'otherRole': other is Map ? other['role'] ?? '' : '',
//             'lastMessage': lastMsg is Map ? lastMsg['message'] ?? '' : '',
//             'isOnline': other is Map ? other['isOnline'] ?? false : false,
//           };
//         }).toList();
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _error = 'خطأ في تحميل المحادثات';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _loadAllUsers() async {
//     if (!mounted) return;
//     setState(() => _isLoadingUsers = true);
//     try {
//       final client = sl<DioClient>();
//       final response = await client.get(ApiEndpoints.users);
//       final List data = response.data is List ? response.data as List : [];

//       final filteredUsers = data.where((user) {
//         final role = user['role'] as String? ?? '';
//         return role == 'admin' || role == 'teacher';
//       }).toList();

//       if (!mounted) return;
//       setState(() {
//         _allUsers = filteredUsers.map((user) {
//           return {
//             '_id': user['_id'] ?? '',
//             'name': user['name'] ?? 'مستخدم',
//             'role': user['role'] ?? '',
//             'isOnline': user['isOnline'] ?? false,
//           };
//         }).toList();
//         _isLoadingUsers = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _isLoadingUsers = false);
//     }
//   }

//   void _startChat(Map<String, dynamic> user) {
//     final id = user['_id'] as String? ?? '';
//     final name = user['name'] as String? ?? 'مستخدم';
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) =>
//             ChatConversationPage(receiverId: id, receiverName: name),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'الرسائل',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(48),
//           child: Container(
//             color: isDark ? AppColors.surfaceDark : Colors.white,
//             child: Row(
//               children: [
//                 _TabButton(
//                   label: 'المحادثات',
//                   isSelected: _selectedTab == 0,
//                   onTap: () => setState(() => _selectedTab = 0),
//                 ),
//                 _TabButton(
//                   label: 'المعلمون والأدمن',
//                   isSelected: _selectedTab == 1,
//                   onTap: () => setState(() => _selectedTab = 1),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh_rounded),
//             onPressed: () {
//               _loadChatRooms();
//               _loadAllUsers();
//             },
//           ),
//         ],
//       ),
//       body: _selectedTab == 0 ? _buildChatsTab() : _buildUsersTab(),
//     );
//   }

//   Widget _buildChatsTab() {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.primary),
//       );
//     }
//     if (_error != null) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.error_outline, size: 64, color: AppColors.error),
//             const SizedBox(height: 16),
//             Text(_error!, style: GoogleFonts.cairo()),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: _loadChatRooms,
//               child: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
//             ),
//           ],
//         ),
//       );
//     }
//     if (_chatRooms.isEmpty) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
//             SizedBox(height: 16),
//             Text('لا توجد محادثات', style: TextStyle(fontSize: 18)),
//             SizedBox(height: 8),
//             Text('ابدأ محادثة مع معلم أو أدمن'),
//           ],
//         ),
//       );
//     }
//     return RefreshIndicator(
//       color: AppColors.primary,
//       onRefresh: _loadChatRooms,
//       child: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: _chatRooms.length,
//         itemBuilder: (_, i) => _ChatRoomTile(
//           room: _chatRooms[i],
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => ChatConversationPage(
//                   receiverId: _chatRooms[i]['otherId'] as String,
//                   receiverName: _chatRooms[i]['otherName'] as String,
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildUsersTab() {
//     if (_isLoadingUsers) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.primary),
//       );
//     }
//     if (_allUsers.isEmpty) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.people_outline, size: 64, color: Colors.grey),
//             SizedBox(height: 16),
//             Text('لا يوجد معلمين أو أدمن', style: TextStyle(fontSize: 18)),
//             SizedBox(height: 8),
//             Text('برجاء إضافة معلمين أو أدمن في النظام'),
//           ],
//         ),
//       );
//     }
//     return RefreshIndicator(
//       color: AppColors.primary,
//       onRefresh: _loadAllUsers,
//       child: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: _allUsers.length,
//         itemBuilder: (_, i) => _UserTile(
//           user: _allUsers[i],
//           onTap: () => _startChat(_allUsers[i]),
//         ),
//       ),
//     );
//   }
// }

// class _TabButton extends StatelessWidget {
//   final String label;
//   final bool isSelected;
//   final VoidCallback onTap;

//   const _TabButton({
//     required this.label,
//     required this.isSelected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             border: Border(
//               bottom: BorderSide(
//                 color: isSelected ? AppColors.primary : Colors.transparent,
//                 width: 3,
//               ),
//             ),
//           ),
//           child: Text(
//             label,
//             style: GoogleFonts.cairo(
//               color: isSelected ? AppColors.primary : AppColors.textSecondLight,
//               fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
//               fontSize: 14,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _ChatRoomTile extends StatelessWidget {
//   final Map<String, dynamic> room;
//   final VoidCallback onTap;

//   const _ChatRoomTile({required this.room, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final name = room['otherName'] as String? ?? 'مستخدم';
//     final lastMsg = room['lastMessage'] as String? ?? '';
//     final isOnline = room['isOnline'] as bool? ?? false;

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Theme.of(context).cardColor,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color: isDark ? AppColors.borderDark : AppColors.borderLight,
//           ),
//         ),
//         child: Row(
//           children: [
//             Stack(
//               children: [
//                 CircleAvatar(
//                   radius: 26,
//                   backgroundColor: AppColors.primary.withOpacity(0.15),
//                   child: Text(
//                     name.isNotEmpty ? name[0] : '؟',
//                     style: GoogleFonts.cairo(
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 18,
//                     ),
//                   ),
//                 ),
//                 if (isOnline)
//                   Positioned(
//                     bottom: 0,
//                     right: 0,
//                     child: Container(
//                       width: 14,
//                       height: 14,
//                       decoration: const BoxDecoration(
//                         color: AppColors.success,
//                         shape: BoxShape.circle,
//                         border: Border.fromBorderSide(
//                           BorderSide(color: Colors.white, width: 2),
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     name,
//                     style: GoogleFonts.cairo(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 15,
//                     ),
//                   ),
//                   if (lastMsg.isNotEmpty) ...[
//                     const SizedBox(height: 3),
//                     Text(
//                       lastMsg,
//                       style: GoogleFonts.cairo(
//                         color: isDark
//                             ? AppColors.textSecondDark
//                             : AppColors.textSecondLight,
//                         fontSize: 13,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             const Icon(
//               Icons.chevron_right_rounded,
//               color: AppColors.textSecondLight,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _UserTile extends StatelessWidget {
//   final Map<String, dynamic> user;
//   final VoidCallback onTap;

//   const _UserTile({required this.user, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final name = user['name'] as String? ?? 'مستخدم';
//     final role = user['role'] as String? ?? '';
//     final isOnline = user['isOnline'] as bool? ?? false;
//     final roleLabel = role == 'admin' ? 'أدمن' : 'معلم';

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Theme.of(context).cardColor,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color: isOnline
//                 ? AppColors.success.withOpacity(0.3)
//                 : (isDark ? AppColors.borderDark : AppColors.borderLight),
//           ),
//         ),
//         child: Row(
//           children: [
//             Stack(
//               children: [
//                 CircleAvatar(
//                   radius: 26,
//                   backgroundColor: AppColors.primary.withOpacity(0.15),
//                   child: Text(
//                     name.isNotEmpty ? name[0] : '؟',
//                     style: GoogleFonts.cairo(
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 18,
//                     ),
//                   ),
//                 ),
//                 if (isOnline)
//                   Positioned(
//                     bottom: 0,
//                     right: 0,
//                     child: Container(
//                       width: 14,
//                       height: 14,
//                       decoration: const BoxDecoration(
//                         color: AppColors.success,
//                         shape: BoxShape.circle,
//                         border: Border.fromBorderSide(
//                           BorderSide(color: Colors.white, width: 2),
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     name,
//                     style: GoogleFonts.cairo(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 15,
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       Text(
//                         roleLabel,
//                         style: GoogleFonts.cairo(
//                           color: isDark
//                               ? AppColors.textSecondDark
//                               : AppColors.textSecondLight,
//                           fontSize: 13,
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: isOnline
//                               ? AppColors.success.withOpacity(0.1)
//                               : Colors.grey.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 8,
//                               height: 8,
//                               decoration: BoxDecoration(
//                                 color: isOnline
//                                     ? AppColors.success
//                                     : Colors.grey,
//                                 shape: BoxShape.circle,
//                               ),
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               isOnline ? 'متاح' : 'غير متاح',
//                               style: GoogleFonts.cairo(
//                                 color: isOnline
//                                     ? AppColors.success
//                                     : Colors.grey,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: AppColors.primary,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 'محادثة',
//                 style: GoogleFonts.cairo(
//                   color: Colors.white,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  chat_page.dart - نسخة مستقرة
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/network/dio_client.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../widgets/app_widgets.dart';
import 'chat_conversation_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  List<Map<String, dynamic>> _chatRooms = [];
  List<Map<String, dynamic>> _allUsers = [];
  bool _isLoading = true;
  bool _isLoadingUsers = false;
  String? _error;
  String? _myUserId;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      _myUserId = auth.user.id;
    }
    _loadChatRooms();
    _loadAllUsers();
  }

  Future<void> _loadChatRooms() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final client = sl<DioClient>();
      final response = await client.get(ApiEndpoints.chatRooms);
      final List data = response.data is List ? response.data as List : [];
      
      if (!mounted) return;
      setState(() {
        _chatRooms = data.map((room) {
          final participants = room['participants'] as List? ?? [];
          final other = participants.firstWhere(
            (p) => (p is Map ? p['_id'] : p) != _myUserId,
            orElse: () => participants.isNotEmpty ? participants.first : null,
          );
          final lastMsg = room['lastMessage'];
          return {
            'roomId': room['_id'] ?? '',
            'otherId': other is Map ? other['_id'] ?? '' : other ?? '',
            'otherName': other is Map ? other['name'] ?? 'مستخدم' : 'مستخدم',
            'otherRole': other is Map ? other['role'] ?? '' : '',
            'lastMessage': lastMsg is Map ? lastMsg['message'] ?? '' : '',
            'isOnline': other is Map ? other['isOnline'] ?? false : false,
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'خطأ في تحميل المحادثات';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAllUsers() async {
    if (!mounted) return;
    setState(() => _isLoadingUsers = true);
    try {
      final client = sl<DioClient>();
      final response = await client.get(ApiEndpoints.users);
      final List data = response.data is List ? response.data as List : [];
      
      final filteredUsers = data.where((user) {
        final role = user['role'] as String? ?? '';
        return role == 'admin' || role == 'teacher';
      }).toList();
      
      if (!mounted) return;
      setState(() {
        _allUsers = filteredUsers.map((user) {
          return {
            '_id': user['_id'] ?? '',
            'name': user['name'] ?? 'مستخدم',
            'role': user['role'] ?? '',
            'isOnline': user['isOnline'] ?? false,
          };
        }).toList();
        _isLoadingUsers = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingUsers = false);
    }
  }

  void _startChat(Map<String, dynamic> user) {
    final id = user['_id'] as String? ?? '';
    final name = user['name'] as String? ?? 'مستخدم';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatConversationPage(
          receiverId: id,
          receiverName: name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الرسائل',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            child: Row(
              children: [
                _TabButton(
                  label: 'المحادثات',
                  isSelected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                _TabButton(
                  label: 'المعلمون والأدمن',
                  isSelected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _loadChatRooms();
              _loadAllUsers();
            },
          ),
        ],
      ),
      body: _selectedTab == 0 ? _buildChatsTab() : _buildUsersTab(),
    );
  }

  Widget _buildChatsTab() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_error!, style: GoogleFonts.cairo()),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadChatRooms,
              child: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
            ),
          ],
        ),
      );
    }
    if (_chatRooms.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('لا توجد محادثات', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('ابدأ محادثة مع معلم أو أدمن'),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadChatRooms,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _chatRooms.length,
        itemBuilder: (_, i) => _ChatRoomTile(
          room: _chatRooms[i],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatConversationPage(
                  receiverId: _chatRooms[i]['otherId'] as String,
                  receiverName: _chatRooms[i]['otherName'] as String,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildUsersTab() {
    if (_isLoadingUsers) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (_allUsers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('لا يوجد معلمين أو أدمن', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('برجاء إضافة معلمين أو أدمن في النظام'),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadAllUsers,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _allUsers.length,
        itemBuilder: (_, i) => _UserTile(
          user: _allUsers[i],
          onTap: () => _startChat(_allUsers[i]),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.cairo(
              color: isSelected ? AppColors.primary : AppColors.textSecondLight,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _ChatRoomTile extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback onTap;

  const _ChatRoomTile({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = room['otherName'] as String? ?? 'مستخدم';
    final lastMsg = room['lastMessage'] as String? ?? '';
    final isOnline = room['isOnline'] as bool? ?? false;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: Text(
                    name.isNotEmpty ? name[0] : '؟',
                    style: GoogleFonts.cairo(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (lastMsg.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      lastMsg,
                      style: GoogleFonts.cairo(
                        color: isDark ? AppColors.textSecondDark : AppColors.textSecondLight,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onTap;

  const _UserTile({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = user['name'] as String? ?? 'مستخدم';
    final role = user['role'] as String? ?? '';
    final isOnline = user['isOnline'] as bool? ?? false;
    final roleLabel = role == 'admin' ? 'أدمن' : 'معلم';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isOnline
                ? AppColors.success.withOpacity(0.3)
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: Text(
                    name.isNotEmpty ? name[0] : '؟',
                    style: GoogleFonts.cairo(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        roleLabel,
                        style: GoogleFonts.cairo(
                          color: isDark ? AppColors.textSecondDark : AppColors.textSecondLight,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isOnline
                              ? AppColors.success.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isOnline ? AppColors.success : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isOnline ? 'متاح' : 'غير متاح',
                              style: GoogleFonts.cairo(
                                color: isOnline ? AppColors.success : Colors.grey,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'محادثة',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}