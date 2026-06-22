// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:student_app/presentation/cubits/chat/chat_state.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/di/injection_container.dart';
// import '../../cubits/auth/auth_cubit.dart';
// import '../../cubits/chat/chat_cubit.dart';
// import '../../../data/models/message_model.dart';

// class ChatConversationPage extends StatefulWidget {
//   final String receiverId;
//   final String receiverName;

//   const ChatConversationPage({
//     super.key,
//     required this.receiverId,
//     required this.receiverName,
//   });

//   @override
//   State<ChatConversationPage> createState() => _ChatConversationPageState();
// }

// class _ChatConversationPageState extends State<ChatConversationPage> {
//   final _msgController = TextEditingController();
//   final _scrollController = ScrollController();
//   String? _myUserId;

//   @override
//   void initState() {
//     super.initState();
//     final auth = context.read<AuthCubit>().state;
//     if (auth is AuthAuthenticated) {
//       _myUserId = auth.user.id;
//     }
//     context.read<ChatCubit>().loadMessages(widget.receiverId);
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         _scrollController.animateTo(
//           _scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }

//   void _sendMessage() {
//     final text = _msgController.text.trim();
//     if (text.isEmpty) return;
//     _msgController.clear();
//     context.read<ChatCubit>().sendMessage(text);
//     _scrollToBottom();
//   }

//   @override
//   void dispose() {
//     _msgController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           widget.receiverName,
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: BlocConsumer<ChatCubit, ChatState>(
//               listener: (_, state) {
//                 if (state is ChatLoaded) _scrollToBottom();
//               },
//               builder: (_, state) {
//                 if (state is ChatLoading) {
//                   return const Center(
//                     child: CircularProgressIndicator(color: AppColors.primary),
//                   );
//                 }
//                 if (state is ChatError) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(
//                           Icons.error_outline,
//                           size: 64,
//                           color: AppColors.error,
//                         ),
//                         const SizedBox(height: 16),
//                         Text(state.message, style: GoogleFonts.cairo()),
//                         const SizedBox(height: 16),
//                         ElevatedButton(
//                           onPressed: () => context
//                               .read<ChatCubit>()
//                               .loadMessages(widget.receiverId),
//                           child: Text(
//                             'إعادة المحاولة',
//                             style: GoogleFonts.cairo(),
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//                 if (state is! ChatLoaded || state.messages.isEmpty) {
//                   return const Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.chat_bubble_outline,
//                           size: 64,
//                           color: Colors.grey,
//                         ),
//                         SizedBox(height: 16),
//                         Text('لا توجد رسائل', style: TextStyle(fontSize: 18)),
//                         SizedBox(height: 8),
//                         Text('ابدأ المحادثة الآن'),
//                       ],
//                     ),
//                   );
//                 }
//                 return ListView.builder(
//                   controller: _scrollController,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 12,
//                   ),
//                   itemCount: state.messages.length,
//                   itemBuilder: (_, i) {
//                     final msg = state.messages[i];
//                     final isMe = msg.senderId == _myUserId;
//                     return _MessageBubble(message: msg, isMe: isMe);
//                   },
//                 );
//               },
//             ),
//           ),
//           _MessageInputBar(
//             controller: _msgController,
//             onSend: _sendMessage,
//             isDark: isDark,
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _MessageBubble extends StatelessWidget {
//   final MessageModel message;
//   final bool isMe;

//   const _MessageBubble({required this.message, required this.isMe});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Align(
//       alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         constraints: BoxConstraints(
//           maxWidth: MediaQuery.of(context).size.width * 0.75,
//         ),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//         decoration: BoxDecoration(
//           color: isMe
//               ? AppColors.primary
//               : (isDark ? AppColors.surfaceDark : Colors.white),
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(16),
//             topRight: const Radius.circular(16),
//             bottomLeft: isMe
//                 ? const Radius.circular(16)
//                 : const Radius.circular(4),
//             bottomRight: isMe
//                 ? const Radius.circular(4)
//                 : const Radius.circular(16),
//           ),
//           border: isMe
//               ? null
//               : Border.all(
//                   color: isDark ? AppColors.borderDark : AppColors.borderLight,
//                 ),
//         ),
//         child: Column(
//           crossAxisAlignment: isMe
//               ? CrossAxisAlignment.end
//               : CrossAxisAlignment.start,
//           children: [
//             Text(
//               message.message,
//               style: GoogleFonts.cairo(
//                 color: isMe ? Colors.white : null,
//                 fontSize: 14,
//                 height: 1.4,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _formatTime(message.createdAt),
//               style: GoogleFonts.cairo(
//                 color: isMe
//                     ? Colors.white.withOpacity(0.7)
//                     : AppColors.textSecondLight,
//                 fontSize: 10,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatTime(DateTime dt) {
//     return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
//   }
// }

// class _MessageInputBar extends StatelessWidget {
//   final TextEditingController controller;
//   final VoidCallback onSend;
//   final bool isDark;

//   const _MessageInputBar({
//     required this.controller,
//     required this.onSend,
//     required this.isDark,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.only(
//         left: 16,
//         right: 16,
//         top: 10,
//         bottom: MediaQuery.of(context).padding.bottom + 10,
//       ),
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.surfaceDark : Colors.white,
//         border: Border(
//           top: BorderSide(
//             color: isDark ? AppColors.borderDark : AppColors.borderLight,
//           ),
//         ),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: controller,
//               maxLines: 4,
//               minLines: 1,
//               textInputAction: TextInputAction.newline,
//               style: GoogleFonts.cairo(fontSize: 15),
//               decoration: InputDecoration(
//                 hintText: 'اكتب رسالة...',
//                 hintStyle: GoogleFonts.cairo(
//                   color: isDark
//                       ? AppColors.textSecondDark
//                       : AppColors.textSecondLight,
//                 ),
//                 filled: true,
//                 fillColor: isDark ? AppColors.bgDark : AppColors.primaryLight,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(24),
//                   borderSide: BorderSide.none,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 10,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           BlocBuilder<ChatCubit, ChatState>(
//             builder: (ctx, state) {
//               final isSending = state is ChatSending;
//               return GestureDetector(
//                 onTap: isSending ? null : onSend,
//                 child: Container(
//                   width: 48,
//                   height: 48,
//                   decoration: BoxDecoration(
//                     color: isSending
//                         ? AppColors.primary.withOpacity(0.6)
//                         : AppColors.primary,
//                     shape: BoxShape.circle,
//                   ),
//                   child: isSending
//                       ? const Padding(
//                           padding: EdgeInsets.all(14),
//                           child: CircularProgressIndicator(
//                             color: Colors.white,
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : const Icon(
//                           Icons.send_rounded,
//                           color: Colors.white,
//                           size: 22,
//                         ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  chat_conversation_page.dart - نسخة مستقرة مع Provider
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_app/presentation/cubits/chat/chat_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/di/injection_container.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/chat/chat_cubit.dart';
import '../../../data/models/message_model.dart';

class ChatConversationPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatConversationPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatConversationPage> createState() => _ChatConversationPageState();
}

class _ChatConversationPageState extends State<ChatConversationPage> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  late ChatCubit _chatCubit;
  String? _myUserId;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      _myUserId = auth.user.id;
    }

    // ✅ إنشاء ChatCubit جديد باستخدام sl
    _chatCubit = sl<ChatCubit>();
    _chatCubit.loadMessages(widget.receiverId);
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    _chatCubit.close();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    _msgController.clear();
    _chatCubit.sendMessage(text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider<ChatCubit>.value(
      value: _chatCubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.receiverName,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocConsumer<ChatCubit, ChatState>(
                listener: (_, state) {
                  if (state is ChatLoaded) _scrollToBottom();
                },
                builder: (_, state) {
                  if (state is ChatLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  if (state is ChatError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: 16),
                          Text(state.message, style: GoogleFonts.cairo()),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                _chatCubit.loadMessages(widget.receiverId),
                            child: Text(
                              'إعادة المحاولة',
                              style: GoogleFonts.cairo(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is! ChatLoaded || state.messages.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text('لا توجد رسائل', style: TextStyle(fontSize: 18)),
                          SizedBox(height: 8),
                          Text('ابدأ المحادثة الآن'),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: state.messages.length,
                    itemBuilder: (_, i) {
                      final msg = state.messages[i];
                      final isMe = msg.senderId == _myUserId;
                      return _MessageBubble(message: msg, isMe: isMe);
                    },
                  );
                },
              ),
            ),
            _MessageInputBar(
              controller: _msgController,
              onSend: _sendMessage,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? AppColors.primary
              : (isDark ? AppColors.surfaceDark : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe
                ? const Radius.circular(16)
                : const Radius.circular(4),
            bottomRight: isMe
                ? const Radius.circular(4)
                : const Radius.circular(16),
          ),
          border: isMe
              ? null
              : Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(
              message.message,
              style: GoogleFonts.cairo(
                color: isMe ? Colors.white : null,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.createdAt),
              style: GoogleFonts.cairo(
                color: isMe
                    ? Colors.white.withOpacity(0.7)
                    : AppColors.textSecondLight,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _MessageInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isDark;

  const _MessageInputBar({
    required this.controller,
    required this.onSend,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 4,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              style: GoogleFonts.cairo(fontSize: 15),
              decoration: InputDecoration(
                hintText: 'اكتب رسالة...',
                hintStyle: GoogleFonts.cairo(
                  color: isDark
                      ? AppColors.textSecondDark
                      : AppColors.textSecondLight,
                ),
                filled: true,
                fillColor: isDark ? AppColors.bgDark : AppColors.primaryLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          BlocBuilder<ChatCubit, ChatState>(
            builder: (ctx, state) {
              final isSending = state is ChatSending;
              return GestureDetector(
                onTap: isSending ? null : onSend,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSending
                        ? AppColors.primary.withOpacity(0.6)
                        : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: isSending
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
