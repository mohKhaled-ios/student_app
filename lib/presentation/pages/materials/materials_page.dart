// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:dio/dio.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/constants/api_endpoints.dart';
// import '../../../core/constants/app_constants.dart';
// import '../../../core/di/injection_container.dart';
// import '../../../core/network/dio_client.dart';
// import '../../cubits/auth/auth_cubit.dart';
// import '../../widgets/app_widgets.dart';
// import 'package:url_launcher/url_launcher.dart';

// class MaterialsPage extends StatefulWidget {
//   const MaterialsPage({super.key});

//   @override
//   State<MaterialsPage> createState() => _MaterialsPageState();
// }

// class _MaterialsPageState extends State<MaterialsPage> {
//   List<Map<String, dynamic>> _materials = [];
//   List<Map<String, dynamic>> _filtered = [];
//   bool _isLoading = true;
//   String? _error;
//   String _selectedType = 'all';
//   String? _selectedSubject;

//   List<Map<String, dynamic>> _subjects = [];
//   bool _isLoadingSubjects = true;

//   static const _typeFilters = [
//     {'key': 'all', 'label': 'الكل', 'icon': Icons.apps_rounded},
//     {'key': 'pdf', 'label': 'PDF', 'icon': Icons.picture_as_pdf_rounded},
//     {'key': 'video', 'label': 'فيديو', 'icon': Icons.play_circle_rounded},
//     {'key': 'image', 'label': 'صور', 'icon': Icons.image_rounded},
//     {'key': 'document', 'label': 'مستندات', 'icon': Icons.description_rounded},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadSubjects();
//     _loadMaterials();
//   }

//   Future<void> _loadSubjects() async {
//     setState(() => _isLoadingSubjects = true);
//     try {
//       final auth = context.read<AuthCubit>().state;
//       final classId = auth is AuthAuthenticated ? auth.user.classId : null;
//       final client = sl<DioClient>();
//       final response = await client.get(
//         ApiEndpoints.subjects,
//         queryParameters: classId != null ? {'classId': classId} : null,
//       );
//       final List data = response.data is List ? response.data as List : [];
//       setState(() {
//         _subjects = data.map((s) {
//           return {'id': s['_id'] ?? s['id'] ?? '', 'name': s['name'] ?? ''};
//         }).toList();
//         _isLoadingSubjects = false;
//       });
//     } catch (e) {
//       setState(() => _isLoadingSubjects = false);
//     }
//   }

//   Future<void> _loadMaterials() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     try {
//       final client = sl<DioClient>();
//       final Map<String, dynamic> params = {};
//       if (_selectedSubject != null && _selectedSubject!.isNotEmpty) {
//         params['subjectId'] = _selectedSubject;
//       }
//       final response = await client.get(
//         ApiEndpoints.materials,
//         queryParameters: params.isNotEmpty ? params : null,
//       );
//       final List data = response.data is List ? response.data as List : [];

//       setState(() {
//         _materials = data.map((m) {
//           final base = AppConstants.baseUrl.replaceAll('/api', '');
//           return {
//             'id': m['_id'] ?? m['id'] ?? '',
//             'title': m['title'] ?? '',
//             'description': m['description'] ?? '',
//             'subjectId': m['subjectId'] is Map
//                 ? m['subjectId']['_id']
//                 : m['subjectId'],
//             'subjectName': m['subjectId'] is Map ? m['subjectId']['name'] : '',
//             'teacherName': m['teacherId'] is Map ? m['teacherId']['name'] : '',
//             'fileType': m['fileType'] ?? 'document',
//             'fileUrl': base + (m['fileUrl'] ?? ''),
//             'fileName': m['fileName'] ?? '',
//             'fileSize': m['fileSize'] ?? 0,
//             'createdAt': m['createdAt'] ?? '',
//           };
//         }).toList();
//         _isLoading = false;
//         _applyFilter(_selectedType);
//       });
//     } on DioException catch (e) {
//       setState(() {
//         _error =
//             e.response?.data?['message'] ?? 'خطأ في تحميل المواد التعليمية';
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   void _applyFilter(String type) {
//     setState(() {
//       _selectedType = type;
//       _filtered = _materials.where((m) {
//         final typeMatch = type == 'all' || m['fileType'] == type;
//         return typeMatch;
//       }).toList();
//     });
//   }

//   Future<void> _openFile(String url) async {
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri, mode: LaunchMode.externalApplication);
//       } else {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('لا يمكن فتح الملف')));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('خطأ في فتح الملف: $e')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'المواد التعليمية',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh_rounded),
//             onPressed: _loadMaterials,
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return ListView(
//         padding: const EdgeInsets.all(16),
//         children: const [
//           ShimmerCard(height: 90),
//           ShimmerCard(height: 90),
//           ShimmerCard(height: 90),
//         ],
//       );
//     }

//     if (_error != null) {
//       return AppErrorWidget(message: _error!, onRetry: _loadMaterials);
//     }

//     return RefreshIndicator(
//       color: AppColors.primary,
//       onRefresh: _loadMaterials,
//       child: Column(
//         children: [
//           // Subject Filter
//           if (_subjects.isNotEmpty) ...[
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   children: [
//                     _SubjectChip(
//                       label: 'الكل',
//                       selected: _selectedSubject == null,
//                       onTap: () {
//                         setState(() {
//                           _selectedSubject = null;
//                         });
//                         _loadMaterials();
//                       },
//                     ),
//                     ..._subjects.map(
//                       (s) => _SubjectChip(
//                         label: s['name'] as String,
//                         selected: _selectedSubject == s['id'],
//                         onTap: () {
//                           setState(() {
//                             _selectedSubject = s['id'] as String;
//                           });
//                           _loadMaterials();
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],

//           // Type Filter
//           _FilterBar(
//             filters: _typeFilters,
//             selected: _selectedType,
//             onSelect: _applyFilter,
//           ),

//           // Count
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
//             child: Align(
//               alignment: Alignment.centerRight,
//               child: Text(
//                 '${_filtered.length} ملف',
//                 style: GoogleFonts.cairo(
//                   color: Theme.of(context).brightness == Brightness.dark
//                       ? AppColors.textSecondDark
//                       : AppColors.textSecondLight,
//                   fontSize: 13,
//                 ),
//               ),
//             ),
//           ),

//           // List
//           Expanded(
//             child: _filtered.isEmpty
//                 ? EmptyState(
//                     icon: Icons.folder_open_rounded,
//                     title: 'لا يوجد محتوى',
//                     subtitle: 'لم يتم رفع مواد تعليمية بعد',
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: _filtered.length,
//                     itemBuilder: (_, i) => _MaterialCard(
//                       material: _filtered[i],
//                       onTap: () => _openFile(_filtered[i]['fileUrl'] as String),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SubjectChip extends StatelessWidget {
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;

//   const _SubjectChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(left: 8, bottom: 4),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: selected
//               ? AppColors.primary
//               : AppColors.primary.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Text(
//           label,
//           style: GoogleFonts.cairo(
//             color: selected ? Colors.white : AppColors.primary,
//             fontWeight: FontWeight.w600,
//             fontSize: 13,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _FilterBar extends StatelessWidget {
//   final List<Map<String, dynamic>> filters;
//   final String selected;
//   final void Function(String) onSelect;

//   const _FilterBar({
//     required this.filters,
//     required this.selected,
//     required this.onSelect,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
//       child: Row(
//         children: filters.map((f) {
//           final isSelected = f['key'] == selected;
//           return GestureDetector(
//             onTap: () => onSelect(f['key'] as String),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               margin: const EdgeInsets.only(left: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? AppColors.primary
//                     : AppColors.primary.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     f['icon'] as IconData,
//                     size: 15,
//                     color: isSelected ? Colors.white : AppColors.primary,
//                   ),
//                   const SizedBox(width: 6),
//                   Text(
//                     f['label'] as String,
//                     style: GoogleFonts.cairo(
//                       color: isSelected ? Colors.white : AppColors.primary,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }

// class _MaterialCard extends StatelessWidget {
//   final Map<String, dynamic> material;
//   final VoidCallback onTap;

//   const _MaterialCard({required this.material, required this.onTap});

//   Color _typeColor(String type) {
//     switch (type) {
//       case 'pdf':
//         return AppColors.error;
//       case 'video':
//         return AppColors.primary;
//       case 'image':
//         return AppColors.success;
//       case 'document':
//         return AppColors.warning;
//       default:
//         return AppColors.info;
//     }
//   }

//   IconData _typeIcon(String type) {
//     switch (type) {
//       case 'pdf':
//         return Icons.picture_as_pdf_rounded;
//       case 'video':
//         return Icons.play_circle_rounded;
//       case 'image':
//         return Icons.image_rounded;
//       case 'document':
//         return Icons.description_rounded;
//       default:
//         return Icons.insert_drive_file_rounded;
//     }
//   }

//   String _typeLabel(String type) {
//     switch (type) {
//       case 'pdf':
//         return 'PDF';
//       case 'video':
//         return 'فيديو';
//       case 'image':
//         return 'صورة';
//       case 'document':
//         return 'مستند';
//       default:
//         return 'ملف';
//     }
//   }

//   String _formatSize(int bytes) {
//     if (bytes <= 0) return '';
//     if (bytes < 1024) return '${bytes}B';
//     if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
//     return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final fileType = material['fileType'] as String? ?? 'document';
//     final color = _typeColor(fileType);
//     final icon = _typeIcon(fileType);
//     final label = _typeLabel(fileType);
//     final size = _formatSize(material['fileSize'] as int? ?? 0);

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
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
//             Container(
//               width: 52,
//               height: 52,
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(icon, color: color, size: 26),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     material['title'] as String? ?? '',
//                     style: GoogleFonts.cairo(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 14,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   const SizedBox(height: 3),
//                   if ((material['subjectName'] as String? ?? '').isNotEmpty)
//                     Text(
//                       material['subjectName'] as String,
//                       style: GoogleFonts.cairo(
//                         color: isDark
//                             ? AppColors.textSecondDark
//                             : AppColors.textSecondLight,
//                         fontSize: 12,
//                       ),
//                     ),
//                   const SizedBox(height: 4),
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: color.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           label,
//                           style: GoogleFonts.cairo(
//                             color: color,
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                       if (size.isNotEmpty) ...[
//                         const SizedBox(width: 8),
//                         Text(
//                           size,
//                           style: GoogleFonts.cairo(
//                             color: isDark
//                                 ? AppColors.textSecondDark
//                                 : AppColors.textSecondLight,
//                             fontSize: 11,
//                           ),
//                         ),
//                       ],
//                       if ((material['teacherName'] as String? ?? '')
//                           .isNotEmpty) ...[
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             material['teacherName'] as String,
//                             style: GoogleFonts.cairo(
//                               color: isDark
//                                   ? AppColors.textSecondDark
//                                   : AppColors.textSecondLight,
//                               fontSize: 11,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             Icon(
//               Icons.arrow_forward_ios_rounded,
//               size: 16,
//               color: isDark
//                   ? AppColors.textSecondDark
//                   : AppColors.textSecondLight,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  materials_page.dart - صفحة المواد التعليمية مع فلتر حسب المادة
// ════════════════════════════════════════════════════

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:dio/dio.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/constants/api_endpoints.dart';
// import '../../../core/constants/app_constants.dart';
// import '../../../core/di/injection_container.dart';
// import '../../../core/network/dio_client.dart';
// import '../../cubits/auth/auth_cubit.dart';
// import '../../widgets/app_widgets.dart';

// class MaterialsPage extends StatefulWidget {
//   const MaterialsPage({super.key});

//   @override
//   State<MaterialsPage> createState() => _MaterialsPageState();
// }

// class _MaterialsPageState extends State<MaterialsPage> {
//   List<Map<String, dynamic>> _materials = [];
//   List<Map<String, dynamic>> _filtered = [];
//   bool _isLoading = true;
//   String? _error;
//   String _selectedType = 'all';
//   String? _selectedSubject;
//   List<Map<String, dynamic>> _subjects = [];
//   bool _isLoadingSubjects = true;

//   static const _typeFilters = [
//     {'key': 'all', 'label': 'الكل', 'icon': Icons.apps_rounded},
//     {'key': 'pdf', 'label': 'PDF', 'icon': Icons.picture_as_pdf_rounded},
//     {'key': 'video', 'label': 'فيديو', 'icon': Icons.play_circle_rounded},
//     {'key': 'image', 'label': 'صور', 'icon': Icons.image_rounded},
//     {'key': 'document', 'label': 'مستندات', 'icon': Icons.description_rounded},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadSubjects();
//     _loadMaterials();
//   }

//   Future<void> _loadSubjects() async {
//     setState(() => _isLoadingSubjects = true);
//     try {
//       final auth = context.read<AuthCubit>().state;
//       final classId = auth is AuthAuthenticated ? auth.user.classId : null;
//       final client = sl<DioClient>();
//       final response = await client.get(
//         ApiEndpoints.subjects,
//         queryParameters: classId != null ? {'classId': classId} : null,
//       );
//       final List data = response.data is List ? response.data as List : [];
//       setState(() {
//         _subjects = data.map((s) {
//           return {'id': s['_id'] ?? s['id'] ?? '', 'name': s['name'] ?? ''};
//         }).toList();
//         _isLoadingSubjects = false;
//       });
//     } catch (e) {
//       setState(() => _isLoadingSubjects = false);
//     }
//   }

//   Future<void> _loadMaterials() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     try {
//       final client = sl<DioClient>();
//       final Map<String, dynamic> params = {};
//       if (_selectedSubject != null && _selectedSubject!.isNotEmpty) {
//         params['subjectId'] = _selectedSubject;
//       }
//       final response = await client.get(
//         ApiEndpoints.materials,
//         queryParameters: params.isNotEmpty ? params : null,
//       );
//       final List data = response.data is List ? response.data as List : [];

//       setState(() {
//         _materials = data.map((m) {
//           final base = AppConstants.baseUrl.replaceAll('/api', '');
//           return {
//             'id': m['_id'] ?? m['id'] ?? '',
//             'title': m['title'] ?? '',
//             'description': m['description'] ?? '',
//             'subjectId': m['subjectId'] is Map
//                 ? m['subjectId']['_id']
//                 : m['subjectId'],
//             'subjectName': m['subjectId'] is Map ? m['subjectId']['name'] : '',
//             'teacherName': m['teacherId'] is Map ? m['teacherId']['name'] : '',
//             'fileType': m['fileType'] ?? 'document',
//             'fileUrl': base + (m['fileUrl'] ?? ''),
//             'fileName': m['fileName'] ?? '',
//             'fileSize': m['fileSize'] ?? 0,
//             'createdAt': m['createdAt'] ?? '',
//           };
//         }).toList();
//         _isLoading = false;
//         _applyFilter(_selectedType);
//       });
//     } on DioException catch (e) {
//       setState(() {
//         _error =
//             e.response?.data?['message'] ?? 'خطأ في تحميل المواد التعليمية';
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   void _applyFilter(String type) {
//     setState(() {
//       _selectedType = type;
//       _filtered = _materials.where((m) {
//         final typeMatch = type == 'all' || m['fileType'] == type;
//         return typeMatch;
//       }).toList();
//     });
//   }

//   Future<void> _openFile(String url) async {
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri, mode: LaunchMode.externalApplication);
//       } else {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('لا يمكن فتح الملف')));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('خطأ في فتح الملف: $e')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'المواد التعليمية',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh_rounded),
//             onPressed: () {
//               _loadSubjects();
//               _loadMaterials();
//             },
//           ),
//         ],
//       ),
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return ListView(
//         padding: const EdgeInsets.all(16),
//         children: const [
//           ShimmerCard(height: 90),
//           ShimmerCard(height: 90),
//           ShimmerCard(height: 90),
//         ],
//       );
//     }

//     if (_error != null) {
//       return AppErrorWidget(message: _error!, onRetry: _loadMaterials);
//     }

//     return RefreshIndicator(
//       color: AppColors.primary,
//       onRefresh: _loadMaterials,
//       child: Column(
//         children: [
//           // ✅ Subject Filter - اختيار المادة
//           if (_subjects.isNotEmpty) ...[
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'اختر المادة:',
//                     style: GoogleFonts.cairo(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecondLight,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: [
//                         _SubjectChip(
//                           label: 'الكل',
//                           selected: _selectedSubject == null,
//                           onTap: () {
//                             setState(() {
//                               _selectedSubject = null;
//                             });
//                             _loadMaterials();
//                           },
//                         ),
//                         ..._subjects.map(
//                           (s) => _SubjectChip(
//                             label: s['name'] as String,
//                             selected: _selectedSubject == s['id'],
//                             onTap: () {
//                               setState(() {
//                                 _selectedSubject = s['id'] as String;
//                               });
//                               _loadMaterials();
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],

//           // ✅ Type Filter - فلتر حسب نوع الملف
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'نوع الملف:',
//                   style: GoogleFonts.cairo(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textSecondLight,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 _FilterBar(
//                   filters: _typeFilters,
//                   selected: _selectedType,
//                   onSelect: _applyFilter,
//                 ),
//               ],
//             ),
//           ),

//           // Count
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//             child: Align(
//               alignment: Alignment.centerRight,
//               child: Text(
//                 '${_filtered.length} ملف',
//                 style: GoogleFonts.cairo(
//                   color: Theme.of(context).brightness == Brightness.dark
//                       ? AppColors.textSecondDark
//                       : AppColors.textSecondLight,
//                   fontSize: 13,
//                 ),
//               ),
//             ),
//           ),

//           // List
//           Expanded(
//             child: _filtered.isEmpty
//                 ? EmptyState(
//                     icon: Icons.folder_open_rounded,
//                     title: 'لا يوجد محتوى',
//                     subtitle: _selectedSubject != null
//                         ? 'لم يتم رفع مواد لهذه المادة بعد'
//                         : 'لم يتم رفع مواد تعليمية بعد',
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: _filtered.length,
//                     itemBuilder: (_, i) => _MaterialCard(
//                       material: _filtered[i],
//                       onTap: () => _openFile(_filtered[i]['fileUrl'] as String),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SubjectChip extends StatelessWidget {
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;

//   const _SubjectChip({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(left: 8, bottom: 4),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: selected
//               ? AppColors.primary
//               : AppColors.primary.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Text(
//           label,
//           style: GoogleFonts.cairo(
//             color: selected ? Colors.white : AppColors.primary,
//             fontWeight: FontWeight.w600,
//             fontSize: 13,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _FilterBar extends StatelessWidget {
//   final List<Map<String, dynamic>> filters;
//   final String selected;
//   final void Function(String) onSelect;

//   const _FilterBar({
//     required this.filters,
//     required this.selected,
//     required this.onSelect,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children: filters.map((f) {
//           final isSelected = f['key'] == selected;
//           return GestureDetector(
//             onTap: () => onSelect(f['key'] as String),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               margin: const EdgeInsets.only(left: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? AppColors.primary
//                     : AppColors.primary.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     f['icon'] as IconData,
//                     size: 15,
//                     color: isSelected ? Colors.white : AppColors.primary,
//                   ),
//                   const SizedBox(width: 6),
//                   Text(
//                     f['label'] as String,
//                     style: GoogleFonts.cairo(
//                       color: isSelected ? Colors.white : AppColors.primary,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }

// class _MaterialCard extends StatelessWidget {
//   final Map<String, dynamic> material;
//   final VoidCallback onTap;

//   const _MaterialCard({required this.material, required this.onTap});

//   Color _typeColor(String type) {
//     switch (type) {
//       case 'pdf':
//         return AppColors.error;
//       case 'video':
//         return AppColors.primary;
//       case 'image':
//         return AppColors.success;
//       case 'document':
//         return AppColors.warning;
//       default:
//         return AppColors.info;
//     }
//   }

//   IconData _typeIcon(String type) {
//     switch (type) {
//       case 'pdf':
//         return Icons.picture_as_pdf_rounded;
//       case 'video':
//         return Icons.play_circle_rounded;
//       case 'image':
//         return Icons.image_rounded;
//       case 'document':
//         return Icons.description_rounded;
//       default:
//         return Icons.insert_drive_file_rounded;
//     }
//   }

//   String _typeLabel(String type) {
//     switch (type) {
//       case 'pdf':
//         return 'PDF';
//       case 'video':
//         return 'فيديو';
//       case 'image':
//         return 'صورة';
//       case 'document':
//         return 'مستند';
//       default:
//         return 'ملف';
//     }
//   }

//   String _formatSize(int bytes) {
//     if (bytes <= 0) return '';
//     if (bytes < 1024) return '${bytes}B';
//     if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
//     return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final fileType = material['fileType'] as String? ?? 'document';
//     final color = _typeColor(fileType);
//     final icon = _typeIcon(fileType);
//     final label = _typeLabel(fileType);
//     final size = _formatSize(material['fileSize'] as int? ?? 0);

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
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
//             Container(
//               width: 52,
//               height: 52,
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(icon, color: color, size: 26),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     material['title'] as String? ?? '',
//                     style: GoogleFonts.cairo(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 14,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   const SizedBox(height: 3),
//                   if ((material['subjectName'] as String? ?? '').isNotEmpty)
//                     Text(
//                       material['subjectName'] as String,
//                       style: GoogleFonts.cairo(
//                         color: isDark
//                             ? AppColors.textSecondDark
//                             : AppColors.textSecondLight,
//                         fontSize: 12,
//                       ),
//                     ),
//                   const SizedBox(height: 4),
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: color.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           label,
//                           style: GoogleFonts.cairo(
//                             color: color,
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                       if (size.isNotEmpty) ...[
//                         const SizedBox(width: 8),
//                         Text(
//                           size,
//                           style: GoogleFonts.cairo(
//                             color: isDark
//                                 ? AppColors.textSecondDark
//                                 : AppColors.textSecondLight,
//                             fontSize: 11,
//                           ),
//                         ),
//                       ],
//                       if ((material['teacherName'] as String? ?? '')
//                           .isNotEmpty) ...[
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             material['teacherName'] as String,
//                             style: GoogleFonts.cairo(
//                               color: isDark
//                                   ? AppColors.textSecondDark
//                                   : AppColors.textSecondLight,
//                               fontSize: 11,
//                             ),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const Icon(
//               Icons.open_in_new_rounded,
//               size: 20,
//               color: AppColors.primary,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  materials_page.dart - صفحة المواد التعليمية مع فلتر حسب المادة
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/network/dio_client.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../widgets/app_widgets.dart';

class MaterialsPage extends StatefulWidget {
  const MaterialsPage({super.key});

  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  List<Map<String, dynamic>> _materials = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _isLoading = true;
  String? _error;
  String _selectedType = 'all';
  String? _selectedSubject;
  List<Map<String, dynamic>> _subjects = [];
  bool _isLoadingSubjects = true;

  static const _typeFilters = [
    {'key': 'all', 'label': 'الكل', 'icon': Icons.apps_rounded},
    {'key': 'pdf', 'label': 'PDF', 'icon': Icons.picture_as_pdf_rounded},
    {'key': 'video', 'label': 'فيديو', 'icon': Icons.play_circle_rounded},
    {'key': 'image', 'label': 'صور', 'icon': Icons.image_rounded},
    {'key': 'document', 'label': 'مستندات', 'icon': Icons.description_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadMaterials();
  }

  Future<void> _loadSubjects() async {
    setState(() => _isLoadingSubjects = true);
    try {
      final auth = context.read<AuthCubit>().state;
      final classId = auth is AuthAuthenticated ? auth.user.classId : null;
      final client = sl<DioClient>();
      final response = await client.get(
        ApiEndpoints.subjects,
        queryParameters: classId != null ? {'classId': classId} : null,
      );
      final List data = response.data is List ? response.data as List : [];
      setState(() {
        _subjects = data.map((s) {
          return {'id': s['_id'] ?? s['id'] ?? '', 'name': s['name'] ?? ''};
        }).toList();
        _isLoadingSubjects = false;
      });
    } catch (e) {
      setState(() => _isLoadingSubjects = false);
    }
  }

  Future<void> _loadMaterials() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final client = sl<DioClient>();
      final Map<String, dynamic> params = {};
      if (_selectedSubject != null && _selectedSubject!.isNotEmpty) {
        params['subjectId'] = _selectedSubject;
      }
      final response = await client.get(
        ApiEndpoints.materials,
        queryParameters: params.isNotEmpty ? params : null,
      );
      final List data = response.data is List ? response.data as List : [];

      setState(() {
        _materials = data.map((m) {
          final base = AppConstants.baseUrl.replaceAll('/api', '');
          return {
            'id': m['_id'] ?? m['id'] ?? '',
            'title': m['title'] ?? '',
            'description': m['description'] ?? '',
            'subjectId': m['subjectId'] is Map
                ? m['subjectId']['_id']
                : m['subjectId'],
            'subjectName': m['subjectId'] is Map ? m['subjectId']['name'] : '',
            'teacherName': m['teacherId'] is Map ? m['teacherId']['name'] : '',
            'fileType': m['fileType'] ?? 'document',
            'fileUrl': base + (m['fileUrl'] ?? ''),
            'fileName': m['fileName'] ?? '',
            'fileSize': m['fileSize'] ?? 0,
            'createdAt': m['createdAt'] ?? '',
          };
        }).toList();
        _isLoading = false;
        _applyFilter(_selectedType);
      });
    } on DioException catch (e) {
      setState(() {
        _error =
            e.response?.data?['message'] ?? 'خطأ في تحميل المواد التعليمية';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilter(String type) {
    setState(() {
      _selectedType = type;
      _filtered = _materials.where((m) {
        final typeMatch = type == 'all' || m['fileType'] == type;
        return typeMatch;
      }).toList();
    });
  }

  Future<void> _openFile(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('لا يمكن فتح الملف')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في فتح الملف: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'المواد التعليمية',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _loadSubjects();
              _loadMaterials();
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ShimmerCard(height: 90),
          ShimmerCard(height: 90),
          ShimmerCard(height: 90),
        ],
      );
    }

    if (_error != null) {
      return AppErrorWidget(message: _error!, onRetry: _loadMaterials);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadMaterials,
      child: Column(
        children: [
          // ✅ Subject Filter - اختيار المادة
          if (_subjects.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اختر المادة:',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SubjectChip(
                          label: 'الكل',
                          selected: _selectedSubject == null,
                          onTap: () {
                            setState(() {
                              _selectedSubject = null;
                            });
                            _loadMaterials();
                          },
                        ),
                        ..._subjects.map(
                          (s) => _SubjectChip(
                            label: s['name'] as String,
                            selected: _selectedSubject == s['id'],
                            onTap: () {
                              setState(() {
                                _selectedSubject = s['id'] as String;
                              });
                              _loadMaterials();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ✅ Type Filter - فلتر حسب نوع الملف
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نوع الملف:',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondLight,
                  ),
                ),
                const SizedBox(height: 8),
                _FilterBar(
                  filters: _typeFilters,
                  selected: _selectedType,
                  onSelect: _applyFilter,
                ),
              ],
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_filtered.length} ملف',
                style: GoogleFonts.cairo(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.textSecondDark
                      : AppColors.textSecondLight,
                  fontSize: 13,
                ),
              ),
            ),
          ),

          // List
          Expanded(
            child: _filtered.isEmpty
                ? EmptyState(
                    icon: Icons.folder_open_rounded,
                    title: 'لا يوجد محتوى',
                    subtitle: _selectedSubject != null
                        ? 'لم يتم رفع مواد لهذه المادة بعد'
                        : 'لم يتم رفع مواد تعليمية بعد',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _MaterialCard(
                      material: _filtered[i],
                      onTap: () => _openFile(_filtered[i]['fileUrl'] as String),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SubjectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 8, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: selected ? Colors.white : AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final List<Map<String, dynamic>> filters;
  final String selected;
  final void Function(String) onSelect;

  const _FilterBar({
    required this.filters,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = f['key'] == selected;
          return GestureDetector(
            onTap: () => onSelect(f['key'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    f['icon'] as IconData,
                    size: 15,
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    f['label'] as String,
                    style: GoogleFonts.cairo(
                      color: isSelected ? Colors.white : AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  final Map<String, dynamic> material;
  final VoidCallback onTap;

  const _MaterialCard({required this.material, required this.onTap});

  Color _typeColor(String type) {
    switch (type) {
      case 'pdf':
        return AppColors.error;
      case 'video':
        return AppColors.primary;
      case 'image':
        return AppColors.success;
      case 'document':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'video':
        return Icons.play_circle_rounded;
      case 'image':
        return Icons.image_rounded;
      case 'document':
        return Icons.description_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'pdf':
        return 'PDF';
      case 'video':
        return 'فيديو';
      case 'image':
        return 'صورة';
      case 'document':
        return 'مستند';
      default:
        return 'ملف';
    }
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fileType = material['fileType'] as String? ?? 'document';
    final color = _typeColor(fileType);
    final icon = _typeIcon(fileType);
    final label = _typeLabel(fileType);
    final size = _formatSize(material['fileSize'] as int? ?? 0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    material['title'] as String? ?? '',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  if ((material['subjectName'] as String? ?? '').isNotEmpty)
                    Text(
                      material['subjectName'] as String,
                      style: GoogleFonts.cairo(
                        color: isDark
                            ? AppColors.textSecondDark
                            : AppColors.textSecondLight,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          label,
                          style: GoogleFonts.cairo(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (size.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          size,
                          style: GoogleFonts.cairo(
                            color: isDark
                                ? AppColors.textSecondDark
                                : AppColors.textSecondLight,
                            fontSize: 11,
                          ),
                        ),
                      ],
                      if ((material['teacherName'] as String? ?? '')
                          .isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            material['teacherName'] as String,
                            style: GoogleFonts.cairo(
                              color: isDark
                                  ? AppColors.textSecondDark
                                  : AppColors.textSecondLight,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
