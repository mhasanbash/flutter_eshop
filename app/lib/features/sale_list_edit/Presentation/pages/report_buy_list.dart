import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_order_detail/order_detail_bloc.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/order_bloc.dart';
import 'package:app/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'dart:ui' as ui;
// import 'package:persian_datetime_picker/src/date/src/jalali/jalali_date.dart' as d_j;

import 'package:shamsi_date/src/jalali/jalali_date.dart' as s_j;

final mtableTextStyle = TextStyle(fontSize: 12);
final ltableTextStyle = TextStyle(fontSize: 10);

String _convertDate(String utcString){
  if(utcString != "" ){
    DateTime utcTime = DateTime.parse(utcString).toLocal();

    final jalaliDate = s_j.Jalali.fromDateTime(utcTime);

    return '${jalaliDate.year}/${jalaliDate.month.toString().padLeft(2, '0')}/${jalaliDate.day.toString().padLeft(2, '0')}'
                     ' - ${utcTime.hour.toString().padLeft(2, '0')}:${utcTime.minute.toString().padLeft(2, '0')}';
  }

  final date =s_j.Jalali.now();

  return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}'
                     ' - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}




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
    // BlocProvider<OrderBloc>.value(
    //   value: sl<OrderBloc>()..add(GetOrders("", "", "")),
    //   child:Container(
    //     decoration: BoxDecoration(
    //       color: Colors.white,
    //     ),
    //     margin: EdgeInsets.fromLTRB(screenWidth*0.05, screenHeight*0.05, screenWidth*0.05, screenHeight*0.05),
        
    //     child: OrderListTileSelect(),
    //   )
    
    // );
  } 
}

