import 'package:flutter/material.dart';

class FinalAmount extends StatelessWidget {
  final double screenWidth;
  final double screenHeight;
  final double sum;
  final double takhfif;
  FinalAmount({required this.screenWidth, required this.screenHeight, required this.sum ,required this.takhfif});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        margin: EdgeInsets.only(right: screenWidth * 0.05),
        width: screenWidth * 0.15,
        height: screenHeight * 0.15,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.blueGrey, width: 3),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey.shade300)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rowHeight = constraints.maxHeight * 0.33;
              final cellPadding = EdgeInsets.symmetric(vertical: 4, horizontal: 6);
              final headerStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
              final valueStyle  = TextStyle(fontSize: 14);

              Widget buildCell(String text, {Color? bgColor, TextStyle? style}) {
                return Container(
                  height: rowHeight,
                  padding: cellPadding,
                  color: bgColor,
                  alignment: Alignment.center,
                  child: Text(text, style: style),
                );
              }

              return Table(
                columnWidths: const {0: FlexColumnWidth(), 1: FlexColumnWidth()},
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      buildCell('قیمت کل', bgColor: Colors.grey.shade200, style: headerStyle),
                      buildCell(sum.toStringAsFixed(0), style: valueStyle),
                    ],
                  ),
                  TableRow(
                    children: [
                      buildCell('تخفیف', bgColor: Colors.grey.shade200, style: headerStyle),
                      buildCell(takhfif.toStringAsFixed(0), style: valueStyle),
                    ],
                  ),
                  TableRow(
                    children: [
                      buildCell('قیمت نهایی', bgColor: Colors.grey.shade200, style: headerStyle),
                      buildCell((sum - takhfif).toStringAsFixed(0), style: valueStyle),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

  }
}