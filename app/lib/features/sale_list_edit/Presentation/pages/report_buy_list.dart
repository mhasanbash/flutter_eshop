import 'package:flutter/material.dart';

final mtableTextStyle = TextStyle(fontSize: 12);
final ltableTextStyle = TextStyle(fontSize: 10);

class OrderBuyListWidget extends StatefulWidget {
  const OrderBuyListWidget({super.key});

  @override
  State<OrderBuyListWidget> createState() => _OrderBuyListWidgetState();
}
class _OrderBuyListWidgetState extends State<OrderBuyListWidget> {
  

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth,
      height: screenHeight,
    );
        
    
  } 
}

