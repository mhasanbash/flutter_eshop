// import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
// import 'package:flutter/material.dart';
// import 'package:app/product.dart';

// class TotalPerRow extends StatelessWidget {
//   final double screenWidth;
//   final double screenHeight;
//   final List<OrderItemEntity> items;
//   TotalPerRow({required this.screenWidth, required this.screenHeight, required this.items});

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.topRight,
//       child: Container(
//         margin: EdgeInsets.only(
//           top: screenHeight * 0.05,
//           right: screenWidth * 0.05,
//         ),
//         width: screenWidth * 0.15,
//         height: screenHeight * 0.65,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(color: Colors.blueGrey, width: 3),
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey.shade300)],
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(10),
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final rowHeight = constraints.maxHeight * 0.06;
//               return Table(
//                 border: TableBorder.symmetric(
//                   inside: BorderSide(color: Colors.blueGrey.shade100, width: 1),
//                 ),
//                 columnWidths: const {
//                   0: FlexColumnWidth(),
//                 },
//                 defaultVerticalAlignment: TableCellVerticalAlignment.middle,
//                 children: [
//                   // Header
//                   TableRow(
//                     decoration: BoxDecoration(color: Colors.grey.shade200),
//                     children: [
//                       Container(
//                         height: rowHeight,
//                         alignment: Alignment.center,
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.blueGrey.shade100),
//                         ),
//                         child: Text(
//                           'قیمت کل',
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   // Data rows
//                   ...items.map((item) {
//                     final total = (item.count ?? 1) *
//                         (item.selling_price! *
//                             (1 - item.discount! / 100));
//                     return TableRow(
//                       children: [
//                         Container(
//                           height: rowHeight,
//                           alignment: Alignment.center,
//                           child: Text(
//                             total.toStringAsFixed(0),
//                             style: TextStyle(fontSize: 14),
//                           ),
//                         ),
//                       ],
//                     );
//                   }).toList(),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );

//   }
// }