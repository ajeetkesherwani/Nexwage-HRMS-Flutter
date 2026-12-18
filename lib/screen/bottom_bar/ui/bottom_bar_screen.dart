// import 'package:flutter/material.dart';
// import 'package:nexwage/widget/commonAppButton.dart';
// import '../../../util/color/app_colors.dart';
// import '../../../util/image_resource/image_resource.dart';
// import '../../../widget/custom_text.dart';
// import '../../attendance_screen/ui/attendance_screen.dart';
// import '../../home_screen/ui/home_screen.dart';
// import '../../leave_screen/ui/leave_screen.dart';
// import '../../payslip_screen/ui/payslip_screen.dart';
//
// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});
//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }
//
// class _MainScreenState extends State<MainScreen> {
//   int currentIndex = 0;
//   final List<Widget> pages = [
//     const HomeScreen(),
//     const AttendanceScreen(),
//     const LeaveScreen(),
//     const PayslipScreen(),
//   ];
//   Future<bool> showExitDialog() async {
//     return await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   height: 60,
//                   width: 60,
//                   decoration: BoxDecoration(
//                     color: Colors.red.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.logout_rounded,
//                     color: Colors.red,
//                     size: 30,
//                   ),
//                 ),
//
//                 const SizedBox(height: 15),
//
//                CustomText(
//                  'Exit App',
//                  size: 18,
//                  weight: FontWeight.w700,
//                  color: ColorResource.black,
//                ),
//
//                 const SizedBox(height: 10),
//
//                 CustomText(
//                   'Are you sure you want to exit?',
//                   size: 13,
//                   weight: FontWeight.w400,
//                   color: ColorResource.gray,
//                 ),
//
//                 const SizedBox(height: 25),
//
//                 Row(
//                   children: [
//                  Expanded(
//                    child: CommonAppButton(
//                      backgroundColor1: ColorResource.green,
//                        backgroundColor2: ColorResource.green,
//                        text: 'Cancel',
//                      onPressed: () {
//                        Navigator.pop(context, false);
//                      },
//                    ),
//                  ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: CommonAppButton(
//                         backgroundColor2: ColorResource.red,
//                         backgroundColor1: ColorResource.red,
//                         text: 'Exit',
//                         onPressed: () {
//                           Navigator.pop(context, true);
//                         },
//                       ),
//                     ),
//
//                   ],
//                 )
//               ],
//             ),
//           ),
//         );
//       },
//     ) ??
//         false;
//   }
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         return await showExitDialog();
//       },
//       child: SafeArea(
//         top: false,
//         child: Scaffold(
//           body: pages[currentIndex],
//           bottomNavigationBar: Container(
//             height: 70,
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               boxShadow: [
//                 BoxShadow(
//                   blurRadius: 10,
//                   color: Colors.black12,
//                 )
//               ],
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 bottomItem(
//                   index: 0,
//                   label: "Home",
//                   selectedIcon: AppIcons.homeActive,
//                   unSelectedIcon: AppIcons.homeInActive,
//                 ),
//                 bottomItem(
//                   index: 1,
//                   label: "Attendance",
//                   selectedIcon: AppIcons.attendeceActive,
//                   unSelectedIcon: AppIcons.attendanceInActive,
//                 ),
//                 bottomItem(
//                   index: 2,
//                   label: "Leave",
//                   selectedIcon: AppIcons.leaveActive,
//                   unSelectedIcon:  AppIcons.leaveInActive,
//                 ),
//                 bottomItem(
//                   index: 3,
//                   label: "Payslip",
//                   selectedIcon: AppIcons.payshipActive,
//                   unSelectedIcon: AppIcons.payslipInActive,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget bottomItem({
//     required int index,
//     required String label,
//     required String selectedIcon,
//     required String unSelectedIcon,
//   }) {
//     bool isSelected = currentIndex == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           currentIndex = index;
//         });
//       },
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Image.asset(
//             isSelected ? selectedIcon : unSelectedIcon,
//             height: 20,
//           ),
//           const SizedBox(height: 5),
//           CustomText(
//             label,
//             size: 10,
//             weight: FontWeight.w500,
//             color:  isSelected ? ColorResource.button1 : ColorResource.grayText,
//           )
//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import '../../../util/color/app_colors.dart';
import '../../../util/image_resource/image_resource.dart';
import '../../../widget/custom_text.dart';
import '../../attendance_screen/ui/attendance_screen.dart';
import '../../home_screen/ui/home_screen.dart';
import '../../leave_screen/ui/leave_screen.dart';
import '../../payslip_screen/ui/payslip_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    AttendanceScreen(),
    LeaveScreen(),
    PayslipScreen(),
  ];

  final List<_NavItemData> _navItems = [
    _NavItemData(
      label: "Home",
      selectedIcon: AppIcons.homeActive,
      unSelectedIcon: AppIcons.homeInActive,
    ),
    _NavItemData(
      label: "Attendance",
      selectedIcon: AppIcons.attendeceActive,
      unSelectedIcon: AppIcons.attendanceInActive,
    ),
    _NavItemData(
      label: "Leave",
      selectedIcon: AppIcons.leaveActive,
      unSelectedIcon: AppIcons.leaveInActive,
    ),
    _NavItemData(
      label: "Payslip",
      selectedIcon: AppIcons.payshipActive,
      unSelectedIcon: AppIcons.payslipInActive,
    ),
  ];

  Future<bool> showExitDialog() async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.red,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 15),
                CustomText(
                  'Exit App',
                  size: 18,
                  weight: FontWeight.w700,
                  color: ColorResource.black,
                ),
                const SizedBox(height: 10),
                CustomText(
                  'Are you sure you want to exit?',
                  size: 13,
                  weight: FontWeight.w400,
                  color: ColorResource.gray,
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: CommonAppButton(
                        backgroundColor1: ColorResource.green,
                        backgroundColor2: ColorResource.green,
                        text: 'Cancel',
                        onPressed: () {
                          Navigator.pop(context, false);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CommonAppButton(
                        backgroundColor2: ColorResource.red,
                        backgroundColor1: ColorResource.red,
                        text: 'Exit',
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    ) ??
        false;
  }

  void _onTabTapped(int index) {
    if (currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (currentIndex != 0) {
          setState(() => currentIndex = 0);
          return false;
        }
        return await showExitDialog();
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border(
              top: BorderSide(
                color: Colors.black.withOpacity(0.05),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0A2540).withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 72,
              child: Row(
                children: List.generate(_navItems.length, (index) {
                  return Expanded(
                    child: _buildBottomItem(
                      index: index,
                      item: _navItems[index],
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomItem({
    required int index,
    required _NavItemData item,
  }) {
    final bool isSelected = currentIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTabTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Background pill sirf icon ke around
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: isSelected ? 16 : 12,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? ColorResource.button1.withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: Image.asset(
                isSelected ? item.selectedIcon : item.unSelectedIcon,
                height: 20,
                width: 20,
              ),
            ),
          ),

          const SizedBox(height: 4),

          // Text pill ke bahar
          FittedBox(
            fit: BoxFit.scaleDown,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                end: isSelected
                    ? ColorResource.button1
                    : ColorResource.grayText,
              ),
              duration: const Duration(milliseconds: 220),
              builder: (context, animatedColor, _) {
                return CustomText(
                  item.label,
                  size: 11,
                  weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: animatedColor ?? ColorResource.grayText,
                );
              },
            ),
          ),

          const SizedBox(height: 5),

          // Dark indicator line text ke niche
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            height: 3.5,
            width: isSelected ? 28 : 0,
            decoration: BoxDecoration(
              color: ColorResource.button1,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final String selectedIcon;
  final String unSelectedIcon;

  const _NavItemData({
    required this.label,
    required this.selectedIcon,
    required this.unSelectedIcon,
  });
}
