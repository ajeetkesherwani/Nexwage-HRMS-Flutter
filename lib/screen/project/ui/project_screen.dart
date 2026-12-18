// import 'package:flutter/material.dart';
// import 'package:nexwage/screen/project/ui/project_byId_screen.dart';
// import 'package:nexwage/util/color/app_colors.dart';
// import 'package:nexwage/widget/commonAppBar.dart';
// import 'package:nexwage/widget/custom_text.dart';
// import 'package:nexwage/widget/navigator_method.dart';
//
// class ProjectScreen extends StatefulWidget {
//   const ProjectScreen({super.key});
//
//   @override
//   State<ProjectScreen> createState() => _ProjectScreenState();
// }
//
// class _ProjectScreenState extends State<ProjectScreen> {
//   int selectedIndex = 0;
//
//   final List<String> filters = [
//     "All",
//     "High Priority",
//     "In Progress",
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       top: false,
//       child: Scaffold(
//         appBar: CommonAppBar(title: 'Projects'),
//         backgroundColor: ColorResource.white,
//         body: Padding(
//           padding: const EdgeInsets.all(15),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//
//               Container(
//                 height: 50,
//                 padding: const EdgeInsets.symmetric(horizontal: 15),
//                 decoration: BoxDecoration(
//                   color: ColorResource.searchBar,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.search, color: Colors.grey),
//                     SizedBox(width: 10),
//                     Expanded(
//                       child: TextField(
//                         decoration: InputDecoration(
//                           hintText: "Search by ID or subject",
//                           border: InputBorder.none,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 15),
//
//               Container(
//                 height: 30,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: filters.length,
//                   itemBuilder: (context, index) {
//                     bool isSelected = selectedIndex == index;
//
//                     return GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           selectedIndex = index;
//                         });
//                       },
//                       child: Container(
//                         margin: const EdgeInsets.only(right: 10),
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 18, vertical: 5),
//                         decoration: BoxDecoration(
//                           color: isSelected
//                               ? ColorResource.button1
//                               : ColorResource.searchBar,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Center(
//                             child:
//                             CustomText(
//                               filters[index],
//                               size: 14,
//                               weight: FontWeight.w500,
//                               color: isSelected
//                                   ?ColorResource.white
//                                   :ColorResource.grayText,
//                             )
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: 10,
//                   itemBuilder: (context, index) {
//                     return ticketCard(
//                       title: "Employee Portal Redesign",
//                       status: "In Progress",
//                       date: "24 Oct, 2023",
//                       priority: "HIGH",
//                         companyName: 'TechCorp Inc.',
//                         progress: 0.65,
//                         progressValue: 65,
//                         onTap: (){
//                           navPush(context: context, action:
//                           ProjectByidScreen(
//                               title: 'Employee Portal Redesign',
//                             companyName: "TechCorp Inc.",
//                           ));
//                         },
//                         subtitle:"Complete overhaul of the internal HR portal with focus on mobile accessibility and payroll…"
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// 🎫 Ticket Card Widget
//   Widget ticketCard({
//     required String title,
//     required String subtitle,
//     required String status,
//     required String companyName,
//     required String date,
//     required String priority,
//     required double progress,
//     required int progressValue,
//     required VoidCallback onTap,
//   }) {
//     Color statusColor = status == "Resolved"
//         ? Colors.green
//         : status == "Open"
//         ? Colors.blue
//         : Colors.orange;
//
//     Color priorityBg = priority == "HIGH"
//         ? Colors.red.shade100
//         : priority == "MEDIUM"
//         ? Colors.blue.shade100
//         : Colors.grey.shade300;
//
//     Color priorityText = priority == "HIGH"
//         ? Colors.red
//         : priority == "MEDIUM"
//         ? Colors.blue
//         : Colors.black54;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 15),
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: ColorResource.white,
//           borderRadius: BorderRadius.circular(15),
//           border: Border.all(color: Color(0xffE5E7EB)),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//
//                 Container(
//                   padding:
//                   const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                   decoration: BoxDecoration(
//                     color: priorityBg,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 3,
//                         backgroundColor: priorityText,
//                       ),
//                       SizedBox(width: 6,),
//                       CustomText(
//                         '$priority PRIORITY',
//                         size: 12,
//                         weight: FontWeight.w400,
//                         color: priorityText,
//                       ),
//                     ],
//                   ),
//                 ),
//                 CustomText(
//                   "End: ${date}",
//                   size: 13,
//                   weight: FontWeight.w400,
//                   color: ColorResource.grayText,
//                 )
//               ],
//             ),
//
//             const SizedBox(height: 8),
//
//             CustomText(
//                 title,
//                 size: 16,
//                 weight: FontWeight.w700,
//                 color: ColorResource.black
//             ),
//
//             const SizedBox(height: 5),
//             CustomText(
//               subtitle,
//               size: 12,
//               weight: FontWeight.w400,
//               color: ColorResource.grayText,
//             ),
//             SizedBox(height: 10,),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 CustomText(
//                   'Progress',
//                   size: 12,
//                   weight: FontWeight.w400,
//                   color: ColorResource.gray,
//                 ),
//                 CustomText(
//                   '${progressValue}%',
//                   size: 12,
//                   weight: FontWeight.w400,
//                   color: ColorResource.button1,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//
//             ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: LinearProgressIndicator(
//                 value: progress,
//                 minHeight: 8,
//                 backgroundColor: Colors.grey.shade300,
//                 valueColor: AlwaysStoppedAnimation<Color>(
//                   ColorResource.button1
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 8),
//
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     SizedBox(
//                       width: 120,
//                       height: 40,
//                       child: Stack(
//                         children: [
//                           buildAvatar("https://i.pravatar.cc/150?img=1", 0),
//                           buildAvatar("https://i.pravatar.cc/150?img=2", 20),
//                           buildAvatar("https://i.pravatar.cc/150?img=3", 40),
//                           Positioned(
//                             left: 60,
//                             child: Container(
//                               width: 36,
//                               height: 36,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey.shade300,
//                                 shape: BoxShape.circle,
//                                 border: Border.all(color: Colors.white, width: 2),
//                               ),
//                               child: Center(
//                                 child: Text(
//                                   "+2",
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 Column(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     CustomText(
//                      'CLIENT',
//                       size: 10,
//                       weight: FontWeight.w700,
//                       color: ColorResource.grayText,
//                     ),
//                     CustomText(
//                       companyName,
//                       size: 12,
//                       weight: FontWeight.w600,
//                       color: ColorResource.gray,
//                     )
//                   ],
//                 ),
//
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }
//   Widget buildAvatar(String imageUrl, double left) {
//     return Positioned(
//       left: left,
//       child: Container(
//         width: 36,
//         height: 36,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white, width: 2),
//           image: DecorationImage(
//             image: NetworkImage(imageUrl),
//             fit: BoxFit.cover,
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:nexwage/screen/project/model/project_model.dart';
import 'package:nexwage/screen/project/provider/project_provider.dart';
import 'package:nexwage/screen/project/ui/project_byId_screen.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:nexwage/widget/navigator_method.dart';
import 'package:provider/provider.dart';

class ProjectScreen extends StatefulWidget {
  const ProjectScreen({super.key});

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectProvider>().fetchProjects(isRefresh: true);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent > 0 &&
        position.pixels >= position.maxScrollExtent - 200) {
      context.read<ProjectProvider>().loadMoreProjects();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: CommonAppBar(title: 'Projects'),
        backgroundColor: ColorResource.white,
        body: Consumer<ProjectProvider>(
          builder: (context, provider, _) {
            final filteredList = provider.filteredProjects;

            return Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: ColorResource.searchBar,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: provider.setSearchQuery,
                            decoration: const InputDecoration(
                              hintText: "Search by ID or subject",
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        if (provider.searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                            child: const Icon(
                              Icons.close,
                              color: Colors.grey,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Filter Chips
                  SizedBox(
                    height: 34,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.filters.length,
                      itemBuilder: (context, index) {
                        final isSelected =
                            provider.selectedFilterIndex == index;

                        return GestureDetector(
                          onTap: () => provider.setFilterIndex(index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? ColorResource.button1
                                  : ColorResource.searchBar,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: CustomText(
                                provider.filters[index],
                                size: 14,
                                weight: FontWeight.w500,
                                color: isSelected
                                    ? ColorResource.white
                                    : ColorResource.grayText,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Project List
                  Expanded(
                    child: _buildBody(provider, filteredList),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(ProjectProvider provider, List<Data> projects) {
    if (provider.isLoading && provider.projects.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: ColorResource.button1),
      );
    }

    if (provider.error != null && provider.projects.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              provider.error!,
              size: 14,
              weight: FontWeight.w400,
              color: ColorResource.grayText,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => provider.fetchProjects(isRefresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorResource.button1,
              ),
              child: CustomText(
                'Retry',
                size: 14,
                weight: FontWeight.w500,
                color: ColorResource.white,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: ColorResource.button1,
      onRefresh: () => provider.fetchProjects(isRefresh: true),
      child: projects.isEmpty
          ? ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Center(
            child: CustomText(
              "No projects found",
              size: 15,
              weight: FontWeight.w500,
              color: ColorResource.grayText,
            ),
          ),
        ],
      )
          : ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: projects.length + (provider.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == projects.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(
                  color: ColorResource.button1,
                ),
              ),
            );
          }

          final project = projects[index];
          final title = project.title ?? 'Untitled Project';
          final companyName = _getClientName(project);
          final subtitle = (project.summary?.trim().isNotEmpty == true)
              ? project.summary!.trim()
              : (project.description?.trim().isNotEmpty == true)
              ? project.description!.trim()
              : 'No description available';
          final priority =
          (project.projectPriority ?? 'LOW').trim().toUpperCase();
          final progressValue =
          (project.projectProgress ?? 0).clamp(0, 100);
          final progress = progressValue / 100.0;
          final endDate = _formatDate(project.endDate);
          final employees = project.assignedEmployees ?? [];

          return projectCard(
            title: title,
            date: endDate,
            priority: priority,
            companyName: companyName,
            progress: progress,
            progressValue: progressValue,
            subtitle: subtitle,
            employees: employees,
            onTap: () {
              navPush(
                context: context,
                action: ProjectByidScreen(
                  title: title,
                  companyName: companyName,
                  // Pass project.id here once ProjectByidScreen supports it
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget projectCard({
    required String title,
    required String subtitle,
    required String companyName,
    required String date,
    required String priority,
    required double progress,
    required int progressValue,
    required List<AssignedEmployees> employees,
    required VoidCallback onTap,
  }) {
    final bool isHigh = priority == "HIGH" || priority == "URGENT";
    final bool isMedium = priority == "MEDIUM";

    final Color priorityBg = isHigh
        ? Colors.red.shade100
        : isMedium
        ? Colors.blue.shade100
        : Colors.grey.shade300;

    final Color priorityText = isHigh
        ? Colors.red
        : isMedium
        ? Colors.blue
        : Colors.black54;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: ColorResource.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xffE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: priorityBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 3,
                        backgroundColor: priorityText,
                      ),
                      const SizedBox(width: 6),
                      CustomText(
                        '$priority PRIORITY',
                        size: 12,
                        weight: FontWeight.w400,
                        color: priorityText,
                      ),
                    ],
                  ),
                ),
                CustomText(
                  "End: $date",
                  size: 13,
                  weight: FontWeight.w400,
                  color: ColorResource.grayText,
                ),
              ],
            ),
            const SizedBox(height: 8),
            CustomText(
              title,
              size: 16,
              weight: FontWeight.w700,
              color: ColorResource.black,
            ),
            const SizedBox(height: 5),
            CustomText(
              subtitle,
              size: 12,
              weight: FontWeight.w400,
              color: ColorResource.grayText,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  'Progress',
                  size: 12,
                  weight: FontWeight.w400,
                  color: ColorResource.gray,
                ),
                CustomText(
                  '$progressValue%',
                  size: 12,
                  weight: FontWeight.w400,
                  color: ColorResource.button1,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorResource.button1,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildAssignedEmployees(employees),
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CustomText(
                      'CLIENT',
                      size: 10,
                      weight: FontWeight.w700,
                      color: ColorResource.grayText,
                    ),
                    CustomText(
                      companyName,
                      size: 12,
                      weight: FontWeight.w600,
                      color: ColorResource.gray,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignedEmployees(List<AssignedEmployees> employees) {
    if (employees.isEmpty) {
      return CustomText(
        'Unassigned',
        size: 12,
        weight: FontWeight.w400,
        color: ColorResource.grayText,
      );
    }

    const int maxVisible = 3;
    final visible = employees.take(maxVisible).toList();
    final extraCount = employees.length - visible.length;
    final totalCircles = visible.length + (extraCount > 0 ? 1 : 0);
    final stackWidth = (totalCircles - 1) * 20.0 + 36.0;

    return SizedBox(
      width: stackWidth,
      height: 36,
      child: Stack(
        children: [
          for (int i = 0; i < visible.length; i++)
            _buildInitialsAvatar(visible[i].name, i * 20.0, i),
          if (extraCount > 0)
            Positioned(
              left: visible.length * 20.0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Center(
                  child: Text(
                    "+$extraCount",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar(String? name, double left, int index) {
    const colors = [
      Color(0xFF4F46E5),
      Color(0xFF0EA5E9),
      Color(0xFF10B981),
    ];

    return Positioned(
      left: left,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: colors[index % colors.length],
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Text(
            _getInitials(name),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  String _getInitials(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _getClientName(Data project) {
    if (project.client is Map) {
      final clientMap = project.client as Map;
      final name = clientMap['company_name'] ?? clientMap['name'];
      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString().trim();
      }
    } else if (project.client is String &&
        (project.client as String).trim().isNotEmpty) {
      return (project.client as String).trim();
    }
    return project.company?.companyName ?? 'N/A';
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return 'N/A';
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]}, ${parsed.year}';
  }
}
