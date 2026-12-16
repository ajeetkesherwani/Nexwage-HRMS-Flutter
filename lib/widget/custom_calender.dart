// import 'package:flutter/material.dart';
// import 'package:nexwage/util/color/app_colors.dart';
// import 'package:nexwage/widget/commonAppButton.dart';
// import 'package:table_calendar/table_calendar.dart';
//
// class CustomCalendarBottomSheet extends StatefulWidget {
//   @override
//   State<CustomCalendarBottomSheet> createState() =>
//       _CustomCalendarBottomSheetState();
// }
//
// class _CustomCalendarBottomSheetState
//     extends State<CustomCalendarBottomSheet> {
//   DateTime? startDate;
//   DateTime? endDate;
//   DateTime focusedDay = DateTime.now();
//
//   // Helper method: YYYY-MM-D format (jaise 2026-11-6)
//   // Helper method: YYYY-MM-DD format (e.g. 2026-11-05)
//   String _formatDate(DateTime? date) {
//     if (date == null) return "-";
//     final month = date.month.toString().padLeft(2, '0');
//     final day = date.day.toString().padLeft(2, '0');
//     return "${date.year}-$month-$day";
//   }
//
//   // Agar aapko do digits me chahiye (jaise 2026-11-06), toh ye use kar sakte hain:
//   // String _formatDatePadded(DateTime? date) {
//   //   if (date == null) return "-";
//   //   String month = date.month.toString().padLeft(2, '0');
//   //   String day = date.day.toString().padLeft(2, '0');
//   //   return "${date.year}-$month-$day";
//   // }
//
//   bool isInRange(DateTime day) {
//     if (startDate == null || endDate == null) return false;
//     return day.isAfter(startDate!) && day.isBefore(endDate!);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(top: 100),
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           /// DRAG HANDLE
//           Container(
//             height: 5,
//             width: 50,
//             margin: EdgeInsets.only(bottom: 10),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade300,
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//
//           /// HEADER
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "Select Dates",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.orange.shade100,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   "${focusedDay.month}/${focusedDay.year}",
//                   style: TextStyle(color: Colors.blue),
//                 ),
//               )
//             ],
//           ),
//
//           SizedBox(height: 10),
//
//           TableCalendar(
//             firstDay: DateTime(2000),
//             lastDay: DateTime(2100),
//             focusedDay: focusedDay,
//             selectedDayPredicate: (day) =>
//             isSameDay(startDate, day) || isSameDay(endDate, day),
//             onDaySelected: (selectedDay, _) {
//               setState(() {
//                 if (startDate == null || endDate != null) {
//                   startDate = selectedDay;
//                   endDate = null;
//                 } else {
//                   // Agar selectedDay startDate se pehle ka ho toh swap kar dein
//                   if (selectedDay.isBefore(startDate!)) {
//                     endDate = startDate;
//                     startDate = selectedDay;
//                   } else {
//                     endDate = selectedDay;
//                   }
//                 }
//               });
//             },
//             calendarBuilders: CalendarBuilders(
//               defaultBuilder: (context, day, _) {
//                 if (isSameDay(day, startDate) || isSameDay(day, endDate)) {
//                   return _selectedBox(day, isEnd: isSameDay(day, endDate));
//                 } else if (isInRange(day)) {
//                   return _rangeBox(day);
//                 }
//                 return Center(child: Text('${day.day}'));
//               },
//             ),
//           ),
//
//           Divider(),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("FROM", style: TextStyle(color: Colors.grey)),
//                   Text(
//                     _formatDate(startDate),
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text("TO", style: TextStyle(color: Colors.grey)),
//                   Text(
//                     _formatDate(endDate),
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//
//           SizedBox(height: 15),
//
//           CommonAppButton(
//             backgroundColor1: ColorResource.button1,
//             backgroundColor2: ColorResource.button1,
//             text: 'Apply',
//             onPressed: () {
//               if (startDate != null && endDate != null) {
//                 Navigator.pop(context, {
//                   "startDate": _formatDate(startDate), // e.g. "2026-11-6"
//                   "endDate": _formatDate(endDate),     // e.g. "2026-11-10"
//                   "rawStartDate": startDate,
//                   "rawEndDate": endDate,
//                 });
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _selectedBox(DateTime day, {bool isEnd = false}) {
//     return Container(
//       margin: EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.blue,
//         borderRadius: BorderRadius.horizontal(
//           left: Radius.circular(isEnd ? 0 : 12),
//           right: Radius.circular(isEnd ? 12 : 0),
//         ),
//       ),
//       alignment: Alignment.center,
//       child: Text("${day.day}", style: TextStyle(color: Colors.white)),
//     );
//   }
//
//   Widget _rangeBox(DateTime day) {
//     return Container(
//       margin: EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: ColorResource.primaryColor,
//       ),
//       alignment: Alignment.center,
//       child: Text("${day.day}"),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:table_calendar/table_calendar.dart';

class CustomCalendarBottomSheet extends StatefulWidget {
  const CustomCalendarBottomSheet({super.key});

  @override
  State<CustomCalendarBottomSheet> createState() =>
      _CustomCalendarBottomSheetState();
}

class _CustomCalendarBottomSheetState
    extends State<CustomCalendarBottomSheet> {
  DateTime? startDate;
  DateTime? endDate;
  DateTime focusedDay = DateTime.now();

  // Formats date into YYYY-MM-DD (e.g., 2026-11-05)
  String _formatDate(DateTime? date) {
    if (date == null) return "-";
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return "${date.year}-$month-$day";
  }

  bool isInRange(DateTime day) {
    if (startDate == null || endDate == null) return false;
    return day.isAfter(startDate!) && day.isBefore(endDate!);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 100),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// DRAG HANDLE
          Container(
            height: 5,
            width: 50,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Select Dates",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${focusedDay.month}/${focusedDay.year}",
                  style: const TextStyle(color: Colors.blue),
                ),
              )
            ],
          ),

          const SizedBox(height: 10),

          TableCalendar(
            firstDay: DateTime(2000),
            lastDay: DateTime(2100),
            focusedDay: focusedDay,
            selectedDayPredicate: (day) =>
            isSameDay(startDate, day) || isSameDay(endDate, day),
            onDaySelected: (selectedDay, _) {
              setState(() {
                if (startDate == null || endDate != null) {
                  startDate = selectedDay;
                  endDate = null;
                } else {
                  if (selectedDay.isBefore(startDate!)) {
                    endDate = startDate;
                    startDate = selectedDay;
                  } else {
                    endDate = selectedDay;
                  }
                }
              });
            },
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, _) {
                if (isSameDay(day, startDate) || isSameDay(day, endDate)) {
                  return _selectedBox(day, isEnd: isSameDay(day, endDate));
                } else if (isInRange(day)) {
                  return _rangeBox(day);
                }
                return Center(child: Text('${day.day}'));
              },
            ),
          ),

          const Divider(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("FROM", style: TextStyle(color: Colors.grey)),
                  Text(
                    _formatDate(startDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text("TO", style: TextStyle(color: Colors.grey)),
                  Text(
                    _formatDate(endDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),

          CommonAppButton(
            backgroundColor1: ColorResource.button1,
            backgroundColor2: ColorResource.button1,
            text: 'Apply',
            onPressed: () {
              if (startDate != null && endDate != null) {
                Navigator.pop(context, {
                  "startDate": _formatDate(startDate), // "2026-11-04"
                  "endDate": _formatDate(endDate),     // "2026-11-05"
                  "rawStartDate": startDate,
                  "rawEndDate": endDate,
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _selectedBox(DateTime day, {bool isEnd = false}) {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(isEnd ? 0 : 12),
          right: Radius.circular(isEnd ? 12 : 0),
        ),
      ),
      alignment: Alignment.center,
      child: Text("${day.day}", style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _rangeBox(DateTime day) {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ColorResource.primaryColor,
      ),
      alignment: Alignment.center,
      child: Text("${day.day}"),
    );
  }
}
