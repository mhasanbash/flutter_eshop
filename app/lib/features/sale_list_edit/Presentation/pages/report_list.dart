import 'dart:io';
import 'dart:typed_data';

import 'package:app/features/sale_list_edit/Data/models/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_order_detail/order_detail_bloc.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/order_bloc.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_gallery_saver/flutter_image_gallery_saver.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'dart:ui' as ui;
// import 'package:persian_datetime_picker/src/date/src/jalali/jalali_date.dart' as d_j;

import 'package:shamsi_date/src/jalali/jalali_date.dart' as s_j;
import 'package:share_plus/share_plus.dart';

const mtableTextStyle = TextStyle(fontSize: 12);
const ltableTextStyle = TextStyle(fontSize: 12, fontWeight: FontWeight.bold);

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




class OrderListWidget extends StatefulWidget {
  const OrderListWidget({super.key});

  @override
  State<OrderListWidget> createState() => _OrderListWidgetState();
}
class _OrderListWidgetState extends State<OrderListWidget> {
  

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return BlocProvider<OrderBloc>.value(
      value: sl<OrderBloc>()..add(GetOrders("", "", "", "")),
      child:Container(
        decoration: BoxDecoration(
          color: Colors.white,
        ),
        margin: EdgeInsets.fromLTRB(screenWidth*0.05, screenHeight*0.05, screenWidth*0.05, screenHeight*0.05),
        
        child: OrderListTileSelect(),
      )
    
    );
  } 
}



class OrderListTileSelect extends StatefulWidget {
  const OrderListTileSelect ({super.key});

  @override
  OrderListTileSelectState createState() => OrderListTileSelectState();
}
class OrderListTileSelectState extends State<OrderListTileSelect> {
  static const Map<String, String> statusChoices = {
      'f': 'قسطی',
      't': 'نقدی',
      'o': 'آنلاین',
      "": 'انتخاب کنید'
  };

  late List<OrderEntity> rows;
 
  bool isSelectionMode = false;
  late int listLength = rows.length;
  late List<bool> _selected = [];
  late List<int> _selectedorderid = [];
  bool _selectAll = false;
  Key key = UniqueKey();
  String? _selectedDate;
  String? enteredPhoneNumKeyword;
  String? status;

  int? currentPage = 1;
  int? totalPages = 0 ;
  

  Future<void> _selectDate(BuildContext context) async {
    Jalali? picked = await showPersianDatePicker(
      context: context,
      initialDate: Jalali.now(),
      firstDate: Jalali(1390, 1),
      lastDate: Jalali(1450, 12),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = "${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}";
      });
      sl<OrderBloc>().add(GetOrders(_selectedDate??"", enteredPhoneNumKeyword??"", status??"", ""));
    }
  }

  void _runFilter() {
    if (enteredPhoneNumKeyword == "" || enteredPhoneNumKeyword!.isEmpty) {
      setState(() {
        enteredPhoneNumKeyword = "";
        _selectedDate ="";
        status = "";
      });
      
      print("enteredKeyword $enteredPhoneNumKeyword");
        currentPage = 1;
 
      
      sl<OrderBloc>().add(GetOrders(_selectedDate??"", enteredPhoneNumKeyword??"", status??"", ""));
      // if the search field is empty or only contains white-space, we'll display all users
    } else {
      print("enteredKeyword in secend if $enteredPhoneNumKeyword");
      sl<OrderBloc>().add(GetOrders(_selectedDate??"", enteredPhoneNumKeyword??"", status??"", ""));
  
        totalPages = ((sl<OrderManager>().count??1) / 50).ceil();

    }
  }



  Future<void> deleteOrders() async {
     showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('حذف کردن محصول'),
            content: Text('آیا حذف محصولات انتخاب شده اطمینان دارید؟'),
            actions: <Widget>[
            TextButton(
              child: Text('لغو'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('ذخیره'),
              onPressed: () async {
                
                  Navigator.of(context).pop();
                
                
              },
            ),
          ]
        );
        }
      );
  }

  @override
  void initState() {
    super.initState();
  }
  Future<bool> showConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('تأیید عملیات'),
          content: Text('آیا مطمئن هستید؟'),
          actions: <Widget>[
            TextButton(
              child: Text('خیر'),
              onPressed: () {
                Navigator.of(context).pop(false);  
              },
            ),
            TextButton(
              child: Text('بله'),
              onPressed: () {
                Navigator.of(context).pop(true);  
              },
            ),
          ],
        );
      },
    ) ?? false; 
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width ;
    double height = MediaQuery.of(context).size.height ;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height*0.1,
        backgroundColor: Colors.white,
        title: const Text(
          'لیست خرید ها',
        ),
        leading: 
          isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    print("clear aLL of element");
                    _selectedorderid.clear();
                    isSelectionMode = false;
                  });
                },
              )
            : Icon(Icons.list),
        actions: <Widget>[
          
          if (isSelectionMode)
            IconButton(icon: const Icon(Icons.delete), color: Colors.red,
             onPressed: () async { 
              print("account id : ${_selectedorderid}");
              bool confirmed = await showConfirmationDialog(context);
                if (confirmed){
                  sl<OrderBloc>().add(DeleteOrders(_selectedorderid, "", "", ""));
                }
             }
            ),

          if (isSelectionMode)
            TextButton(
                child: !_selectAll
                    ? const Text(
                        'select all',
                        style: TextStyle(color: Colors.grey),
                      )
                    : const Text(
                        'unselect all',
                        style: TextStyle(color: Colors.red),
                      ),
                onPressed: () {
                  _selectAll = !_selectAll;
                  setState(() {
                    _selected =
                        List<bool>.generate(listLength, (_) => _selectAll);
                    if (_selectAll){
                      _selectedorderid.clear();
                      
                      print("account id : ${_selectedorderid}");
                    }
                    else{
                      print("clear aLL of element");
                      _selectedorderid.clear();
                    }
                  });
                }),
        ],
      ),
      body: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              double maxWidth = constraints.maxWidth;

              bool isMobile = maxWidth < 600;
              bool isTablet = maxWidth >= 600 && maxWidth < 1000;

              double fieldWidth = isMobile
                  ? maxWidth * 0.95
                  : isTablet
                      ? maxWidth * 0.45
                      : maxWidth * 0.25;

              double fontSize = isMobile ? 12 : isTablet ? 13.5 : 15;
              double iconSize = isMobile ? 18 : isTablet ? 20 : 22;
              EdgeInsets contentPadding = isMobile
                  ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 10);

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    // تاریخ سفارش
                    SizedBox(
                      width: fieldWidth,
                      child: TextFormField(
                        readOnly: true,
                        style: TextStyle(fontSize: fontSize),
                        decoration: InputDecoration(
                          labelText: 'تاریخ سفارش',
                          labelStyle: TextStyle(fontSize: fontSize - 1),
                          prefixIcon: Icon(Icons.date_range, color: Colors.blueGrey, size: iconSize),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: contentPadding,
                        ),
                        controller: TextEditingController(text: _selectedDate),
                        onTap: () => _selectDate(context),
                      ),
                    ),

                    // وضعیت خرید
                    SizedBox(
                      width: fieldWidth,
                      child: DropdownButtonFormField<String>(
                        value: status ?? "",
                        style: TextStyle(fontSize: fontSize),
                        decoration: InputDecoration(
                          labelText: 'وضعیت خرید',
                          labelStyle: TextStyle(fontSize: fontSize - 1),
                          prefixIcon: Icon(Icons.shopping_cart_checkout, color: Colors.blueGrey, size: iconSize),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: contentPadding,
                        ),
                        items: statusChoices.entries.map((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value, style: TextStyle(fontSize: fontSize)),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            status = newValue;
                          });
                          sl<OrderBloc>().add(GetOrders(
                            _selectedDate ?? "",
                            enteredPhoneNumKeyword ?? "",
                            status ?? "",
                            "",
                          ));
                        },
                      ),
                    ),

                    SizedBox(
                      width: fieldWidth,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              maxLines: 1,
                              style: TextStyle(fontSize: fontSize),
                              onChanged: (value) => enteredPhoneNumKeyword = value,
                              decoration: InputDecoration(
                                labelText: "شماره موبایل یا نام مشتری",
                                labelStyle: TextStyle(fontSize: fontSize - 1),
                                prefixIcon: Icon(Icons.person_search, color: Colors.blueGrey, size: iconSize),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                filled: true,
                                fillColor: Colors.grey[50],
                                contentPadding: contentPadding,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: _runFilter,
                            icon: Icon(Icons.search, color: Colors.blueAccent, size: iconSize),
                            style: ButtonStyle(
                              backgroundColor: WidgetStatePropertyAll(Colors.blue.withOpacity(0.1)),
                              padding: WidgetStatePropertyAll(EdgeInsets.all(isMobile ? 6 : 8)),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() => enteredPhoneNumKeyword = "");
                              _runFilter();
                            },
                            icon: Icon(Icons.refresh, color: Colors.blueGrey, size: iconSize),
                            style: ButtonStyle(
                              backgroundColor: WidgetStatePropertyAll(Colors.blueGrey.withOpacity(0.1)),
                              padding: WidgetStatePropertyAll(EdgeInsets.all(isMobile ? 6 : 8)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),


                        
              
            
            Expanded(
              child: BlocListener<OrderBloc, OrderState>(
              listener: (context, state) {
                if (state is OrdersDone) {
                  print("bloc listener ... ");
                  setState(() {
                    totalPages = ((sl<OrderManager>().count??1) / 50).ceil();
                  });
                  
                }
                if (state is ErrorState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.redAccent,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child:BlocBuilder<OrderBloc, OrderState>(
                builder : (_, state){
                  if (state is OrdersLoading){
                    print("bloc builder order loading... ");
                    return const Center(child: CircularProgressIndicator());
                  }
                  else if (state is OrdersDone){
                    print("bloc builder order done... ");
              
                    rows = state.orders!;
                    print(rows);
                    listLength = rows.length;
              
                    if (_selected.isEmpty) {
                      _selected = List<bool>.generate(listLength, (_) => _selectAll);
                    }
              
                    return Container(
                    decoration: const BoxDecoration(color: Colors.white),
              
                    child:
                       ListBuilder(
                           key: key,
                           selectedOrderid: _selectedorderid,
                           rows: rows,
                           isSelectionMode: isSelectionMode,
                           selectedList: _selected,
                           onSelectionChange: (bool x) {
                             setState(() {
                               isSelectionMode = x;
                             });
                           },
                         ),
                    );
                    
                  }
                  else{
                    return const SizedBox();
                  }
                  
                  }
                )
              ),
            ),
            SizedBox(
              height: 0.05*height,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    child: FilledButton.icon(
                      onPressed: currentPage! > 1
                          ? () {
                              setState(() {
                                currentPage = currentPage! - 1;
                              });
                              sl<OrderBloc>().add(GetOrders(_selectedDate??"", enteredPhoneNumKeyword??"", status??"", "$currentPage"));
                            }
                          : null,
                      icon: const Icon(Icons.arrow_back, size: 12),
                      label: const Text("قبلی",style:  TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        disabledForegroundColor: Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(2), // میشه صفر هم گذاشت
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: 0.15*height,
                    width: 0.15*width,
                    // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Text(
                        "صفحه $currentPage از $totalPages",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  // const SizedBox(width: 20),
                  SizedBox(
                    child: FilledButton.icon(
                        onPressed: currentPage! < totalPages!
                            ? () {
                                setState(() {
                                  currentPage = currentPage! + 1;
                                });
                                sl<OrderBloc>().add(GetOrders(_selectedDate??"", enteredPhoneNumKeyword??"", status??"", "$currentPage"));
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward, size: 12),
                        label: const Text("بعدی",style:  TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey.shade600,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2), // میشه صفر هم گذاشت
                          ),
                        ),
                      ),
                    
                  ),
                ],
              ),
            )
          ],
        )
    );
  }
}


class ListBuilder extends StatefulWidget {
  ListBuilder({
    required this.key,
    required this.selectedList,
    required this.isSelectionMode,
    required this.onSelectionChange,
    required this.rows,
    required this.selectedOrderid
  });
  final Key key;
  late List<int> selectedOrderid;
  final List<OrderEntity> rows;
  final bool isSelectionMode;
  final List<bool> selectedList;
  final ValueChanged<bool>? onSelectionChange;

  @override
  State<ListBuilder> createState() => _ListBuilderState();
}
class _ListBuilderState extends State<ListBuilder> {
  //scroll for more order
  late ScrollController _scrollController;
  bool isLoading = false;
  // String? status = sl<PaginationManager>().status ?? 'f';
  // String? _selectedDate = sl<PaginationManager>().selectedDate;
  // String? enteredPhoneNumKeyword = sl<PaginationManager>().enteredPhoneNumKeyword;



  static const Map<String, String> statusChoices = {
      'f': 'قسطی',
      't': 'نقدی',
      'o': 'آنلاین'
      
  };

  
  void _toggle(int index, int id) {
    if (widget.isSelectionMode) {
      setState(() {
        widget.selectedList[index] = !widget.selectedList[index];
        if (widget.selectedOrderid.contains(id)) {
            widget.selectedOrderid.remove(id);
          }
          else{
            widget.selectedOrderid.add(id);
          }
      });
    }
  }

  //scroll for more order
  // void _onScroll() {
  //   if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
  //     if (!isLoading && sl<PaginationManager>().nextPageUrl != null) {
  //       isLoading = true;
  //       sl<OrderBloc>().add(LoadMoreOrders(_foundUsers, sl<PaginationManager>().nextPageUrl!));
  //     }
  //   }
  // }


  List<OrderEntity> _foundUsers = [];
  @override
  initState() {
    //scroll for more order
    // _scrollController = ScrollController()..addListener(_onScroll);
    _foundUsers = widget.rows;
    super.initState();
  }

  

  void _showDetailsDialog(BuildContext context, String ordercode) {
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        
        return BlocProvider<OrderDetailBloc>.value(
          value: sl<OrderDetailBloc>()..add(GetOrder(ordercode)),
          child:Container(
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            
            child: 
            BlocListener<OrderDetailBloc, OrderDetailState>(
              listener: (context, state) {
                if (state is OrderDetailDone) {
                  print("bloc listener in order detail done... ");
                }
                else if (state is ErrorDetailState) {
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.redAccent,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  Navigator.of(context).pop(); 
                }
              },
              child:BlocBuilder<OrderDetailBloc, OrderDetailState>(
                builder : (_, state){
                  if (state is OrderDetailLoading || state is OrderDetailInitial){
                    print("bloc builder order loading... ");
                    return const Center(child: CircularProgressIndicator());
                  }
                  else if (state is OrderDetailDone) {
                    OrderEntity row = state.order!;
                    List<OrderItemEntity> items = state.item_list!;
                    return OrderDetail(row: row, items:items);
                  }
                  else {
                    print("state is orderDetail error...");
                    OrderEntity row = OrderEntity();
                    List<OrderItemEntity> items =  [];
                    return OrderDetail(row: row, items:items, msg:"error");
                  }
                }
              )
            ) 
          )
        );
      },
    );
  }

  void _handleTap(int index, int id) {
    if (widget.isSelectionMode) {
      _toggle(index, id);
    } else {
      _showDetailsDialog(context, widget.rows[index].ordercode!);
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width ;
    double height = MediaQuery.of(context).size.height ;
    return LayoutBuilder(
      builder: (context, constraints) {
        double rowHeight = constraints.maxHeight;
        double rowWidth = constraints.maxWidth;
        return Column(
          children: [
            
            // Header Row
            Center(
              child: Container(
                height: rowHeight*0.15,
                color: Colors.greenAccent,
                child: ListTile(
                  title: Row(
                    children: <Widget>[
                      SizedBox(width: rowWidth*0.15,child: const Text('شماره تلفن', style: ltableTextStyle,)),
                      SizedBox(width: rowWidth*0.1,child: const Text('وضعیت خرید ', style: ltableTextStyle,)),
                      SizedBox(width: rowWidth*0.225,child: const Text("تاریخ خرید", style: ltableTextStyle,)),
                      SizedBox(width: rowWidth*0.125,child: const Text('شماره سفارش', style: ltableTextStyle,)),
                      // SizedBox(width: rowWidth*0.1,child: Text('نوع خرید', style: ltableTextStyle,)),
                      SizedBox(width: rowWidth*0.15,child: const Text('قیمت کل', style: ltableTextStyle,)),
                      SizedBox(width: rowWidth*0.15,child: const Text('مبلغ پرداخت شده', style: ltableTextStyle,)),
                    ],
                  ),
                ),
              ),
            ),
            // ListView inside Expanded to handle scrolling
            Expanded(
              child: ListView.builder(
                // controller: _scrollController,
                itemCount: _foundUsers.length + (isLoading ? 1 : 0),
                itemBuilder: (_, int index) {
                  

                  OrderEntity row = _foundUsers[index];

                  String shamsiCreate = _convertDate(row.created_at!);

                  return Container(
                    width: width,
                      decoration: BoxDecoration(color: index%2==0 ? Colors.white : Colors.grey[200]),
                    child: ListTile(
                      onTap: () => _handleTap(index, row.id!),
                      onLongPress: () {
                        if (!widget.isSelectionMode) {
                          setState(() {
                            widget.selectedList[index] = true;
                            widget.selectedOrderid.add(row.id!);  
                          });
                          widget.onSelectionChange!(true);
                        }
                      },
                      trailing: widget.isSelectionMode
                          ? Checkbox(
                              value: widget.selectedList[index],
                              onChanged: (bool? x) => _toggle(index, row.id!),
                            )
                          : const SizedBox.shrink(),
                      title:  Row(
                          children: [
                            
                            SizedBox(width: rowWidth*0.15 ,child: Text(row.customer_phone!, style: mtableTextStyle,)),
                            SizedBox(width: rowWidth*0.1 ,child: Text(statusChoices[row.status]??"نامشخص", style: mtableTextStyle,)),
                            SizedBox(width: rowWidth*0.225 ,child: Text(shamsiCreate, style: mtableTextStyle,)),
                            SizedBox(width: rowWidth*0.125 ,child: Text(row.ordercode!, style: mtableTextStyle,)),
                            // SizedBox(width: rowWidth*0.1 ,child: Text(orderTypes[row.is_online]!, style: ltableTextStyle,)),
                            SizedBox(width: rowWidth*0.15 ,child: Text("${row.amount} هزار تومان ", style: mtableTextStyle,)),
                            SizedBox(width: rowWidth*0.15 ,child: Text("${row.amount_paid} هزار تومان ", style: mtableTextStyle,)),
                          ],
                        ),
                      
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }
    );
  }
}


//order detail dialog
class OrderDetail extends StatefulWidget {
  OrderDetail({super.key,
  required this.row,
  this.items,
  this.msg
  });

  final OrderEntity row;
  String? msg;
  List<OrderItemEntity>? items;

  @override
  State<OrderDetail> createState() => _OrderDetailState();
}
class _OrderDetailState extends State<OrderDetail> {
  final _formKey = GlobalKey<FormState>();
  final GlobalKey _qrKey = GlobalKey();

    
  late TextEditingController customerController;
  late TextEditingController phonenumberController;
  late TextEditingController descriptionController;
  late TextEditingController addressController; 
  late TextEditingController createdController;
  late TextEditingController modifiedController;
  late TextEditingController amountController;
  late TextEditingController amountRawController;
  late TextEditingController amountPaidController;
  late TextEditingController ordercodeController;
  

  static const Map<String, String> statusChoices = {
      'f': 'قسطی',
      't': 'نقدی',
      'o': 'آنلاین',
      '': 'انتخاب کنید',
  };

  static const Map<String, String> statusOnline = {
      'f': "ارسال انجام شده",
      't': "در حال انتقال",
      'r': "آماده ارسال",
      'c': "لغو شده",
      'n': "در انتظار پرداخت",
      'p': "ثبت و پردازش سفارش",
      '': 'انتخاب کنید',
  };

  

  @override
  void initState() {
    super.initState();
    customerController = TextEditingController(text:widget.row.customer_name);
    phonenumberController = TextEditingController(text: widget.row.customer_phone);
    descriptionController = TextEditingController(text: widget.row.description);
    addressController = TextEditingController(text: widget.row.address);
    amountController = TextEditingController(text: widget.row.amount.toString());
    amountRawController = TextEditingController(text: widget.row.amount_raw.toString());
    amountPaidController = TextEditingController(text: widget.row.amount_paid.toString());
    ordercodeController = TextEditingController(text: widget.row.ordercode);
    
    String shamsiCreate = _convertDate(widget.row.created_at??"");
    String shamsiModifie = _convertDate(widget.row.modified_at??"");

    createdController = TextEditingController(text: shamsiCreate);
    modifiedController = TextEditingController(text: shamsiModifie);

  }

  @override
  void dispose() {

    customerController.dispose();
    phonenumberController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    createdController.dispose();
    modifiedController.dispose();
    amountController.dispose();
    amountRawController.dispose();
    amountPaidController.dispose();

    super.dispose();
  }
  Widget _buildSummaryField(String label, TextEditingController controller, double width) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        ),
        onChanged: (value) {
          setState(() {
            // discountController.text = value;
            amountPaidController.text = value;
          });
          
        },
        readOnly: controller == amountPaidController ? false : true,
        
      ),
    );
  }
  Future<void> _captureAndShareOrSave({required bool saveToGallery,required GlobalKey qrKey}) async {
    try {
      
      RenderRepaintBoundary boundary =
          qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final paint = Paint()..color = Colors.white;
      canvas.drawRect(Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), paint);
      canvas.drawImage(image, Offset.zero, Paint());

      final newImage = await recorder.endRecording().toImage(image.width, image.height);
      ByteData? byteData = await newImage.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/qr_temp.png');
      await file.writeAsBytes(pngBytes);

      if (saveToGallery) {
        if (Platform.isAndroid) {

        try {
          await FlutterImageGallerySaver.saveImage(pngBytes);
        } catch (e) {
          print('Error saving image: $e');
        }

    } else if (Platform.isWindows) {
          // ✅ Windows: Save to desktop
          final directory = await getApplicationDocumentsDirectory();
          final filePath = "${directory.path}/barcode_${DateTime.now().millisecondsSinceEpoch}.png";
          final file = File(filePath);
          await file.writeAsBytes(pngBytes);
          print("Saved to Windows path: $filePath");
        } else {
          print("This platform is not supported yet.");
        }
      } 
      else {
        await Share.shareXFiles([XFile(file.path)], text: 'فاکتور');
      }
    } catch (e) {
      print("ERROR: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("خطا: $e")),
      );
    }
  }

  
  @override
  Widget build(BuildContext context) {
    
    double maxWidth = MediaQuery.of(context).size.width;
    double maxHeight = MediaQuery.of(context).size.height;

    return AlertDialog(
      shape: RoundedRectangleBorder( 
        side: const BorderSide(
          color: Colors.black,
          width: 2,         
        ),
        borderRadius: BorderRadius.circular(16), 
      ),
      backgroundColor: Colors.white,
      title: const Text('جزئیات فاکتور'),
      contentPadding: const EdgeInsets.all(16.0),
      content: SingleChildScrollView(
              child: widget.msg == "error" ? 
              Card(
                  color: Colors.red.shade50,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, color: Colors.redAccent),
                        const SizedBox(width: 12),
                        Text(
                          "خطا در اتصال به شبکه!",
                          style: TextStyle(
                            color: Colors.red.shade800,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ): 
                RepaintBoundary(
                  key: _qrKey,
                  child: Container(
                    color: Colors.white ,
                    child: Form(
                    key: _formKey,
                    child:Column(
                    children: <Widget>[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.teal.shade400, Colors.teal.shade700],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: maxWidth * 0.1,
                              height: maxWidth * 0.05,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4), 
                                image: const DecorationImage(
                                  image: AssetImage('assets/khalij.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  margin: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today, color: Colors.teal, size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        createdController.text,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // تاریخ آخرین ویرایش
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  margin: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.edit_calendar, color: Colors.orange, size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        modifiedController.text,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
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
                    
                        Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container( 
                            margin:const EdgeInsets.all(16.0),
                            width: maxWidth*0.75,
                            height: widget.items!.length*60+95 , 
                            padding: const EdgeInsets.all(16.0),
                            child: ListDetailOrderBuilder(
                              rows: widget.items!,
                            ),
                          ),
                        
                          
                          Padding(
                            padding: const EdgeInsets.fromLTRB(32.0, 0,32,16),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _buildSummaryField('مجموع کل', amountRawController, maxWidth*0.75*0.4),  
                              ],
                            ),
                          ),
                          Padding(
                            padding:  const EdgeInsets.fromLTRB(32.0, 0,32,16),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _buildSummaryField('مبلغ پرداخت شده', amountPaidController, maxWidth*0.75*0.4),
                              ],
                            ),
                          ),
                          Padding(
                            padding:  const EdgeInsets.fromLTRB(32.0, 0,32,16),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _buildSummaryField('قیمت کل', amountController, maxWidth*0.75*0.4),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                              width: maxWidth * 0.3,
                              margin: EdgeInsets.symmetric(
                                horizontal: maxWidth * 0.025,
                                vertical: maxWidth * 0.01,
                              ),
                              child: TextFormField(
                                controller: customerController,
                                keyboardType: TextInputType.name,
                                decoration: InputDecoration(
                                  labelText: 'نام مشتری',
                                  prefixIcon: const Icon(Icons.contacts, color: Colors.teal),
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  labelStyle: const TextStyle(fontSize: 14, color: Colors.teal),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 1),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                ),
                                readOnly: true,
                              ),
                            ),
                          Container(
                              width: maxWidth * 0.3,
                              margin: EdgeInsets.symmetric(
                                horizontal: maxWidth * 0.025,
                                vertical: maxWidth * 0.01,
                              ),
                              child: TextFormField(
                                controller: phonenumberController,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: 'شماره تلفن',
                                  prefixIcon: const Icon(Icons.phone, color: Colors.teal),
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  labelStyle: const TextStyle(fontSize: 14, color: Colors.teal),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 1),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                ),
                                readOnly: true,
                              ),
                            ),
                        ]
                      ),
                                  
                      Row(
                        children: [
                          Container(
                            width: maxWidth * 0.3,
                            margin: EdgeInsets.symmetric(
                              horizontal: maxWidth * 0.025,
                              vertical: maxWidth * 0.01,
                            ),
                            child: DropdownButtonFormField<String>(
                              value: widget.row.status,
                              decoration: InputDecoration(
                                labelText: 'نوع خرید',
                                prefixIcon: const Icon(Icons.shopping_cart, color: Colors.teal),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                labelStyle: const TextStyle(fontSize: 14, color: Colors.teal),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red, width: 1),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red, width: 2),
                                ),
                              ),
                              items: statusChoices.entries.map((entry) {
                                return DropdownMenuItem<String>(
                                  value: entry.key,
                                  child: Text(entry.value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                setState(() {
                                  widget.row.status = newValue;
                                });
                              },
                              validator: (value) {
                                if (value == null) return 'وضعیت خرید الزامی است';
                                return null;
                              },
                            ),
                          ),
                          Container(
                              width: maxWidth * 0.3,
                              margin: EdgeInsets.symmetric(
                                horizontal: maxWidth * 0.025,
                                vertical: maxWidth * 0.01,
                              ),
                              child: TextFormField(
                                controller: ordercodeController,
                                keyboardType: TextInputType.name,
                                decoration: InputDecoration(
                                  labelText: 'شماره سفارش',
                                  prefixIcon: const Icon(Icons.numbers, color: Colors.teal),
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  labelStyle: const TextStyle(fontSize: 14, color: Colors.teal),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 1),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                ),
                                readOnly: true,
                              ),
                            ),                      
                        ],
                      ),
                      
                      (widget.row.status == 'o') ? Row(
                        children: [
                          Container(
                            width: maxWidth * 0.3,
                            margin: EdgeInsets.symmetric(
                              horizontal: maxWidth * 0.025,
                              vertical: maxWidth * 0.01,
                            ),
                            child: DropdownButtonFormField<String>(
                              value: widget.row.online_status,
                              decoration: InputDecoration(
                                labelText: 'وضعیت سفارش',
                                prefixIcon: const Icon(Icons.zoom_in, color: Colors.teal),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                labelStyle: const TextStyle(fontSize: 14, color: Colors.teal),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red, width: 1),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red, width: 2),
                                ),
                              ),
                              items: statusOnline.entries.map((entry) {
                                return DropdownMenuItem<String>(
                                  value: entry.key,
                                  child: Text(entry.value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                setState(() {
                                  widget.row.online_status = newValue;
                                });
                              },
                              validator: (value) {
                                if (value == null) return 'وضعیت خرید الزامی است';
                                return null;
                              },
                            ),
                          ),
                        ],    
                      ) : const SizedBox.shrink(),
                      (widget.row.status == 'o')? Row(
                          children: [
                            Container(
                              width: maxWidth * 0.65,
                              margin: EdgeInsets.symmetric(
                                horizontal: maxWidth * 0.025,
                                vertical: maxWidth * 0.01,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.15),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: addressController,
                                maxLines: 5, // حداکثر ۵ خط
                                minLines: 3, // حداقل ۳ خط
                                style: const TextStyle(fontSize: 16, height: 1.5),
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  labelText:  'آدرس',
                                  alignLabelWithHint: true, // برای درست قرار گرفتن لیبل در حالت چندخطی
                                  labelStyle: TextStyle(color: Colors.grey[600]),
                                  prefixIcon: const Icon(Icons.description_outlined, color: Colors.blueAccent),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
                                  ),
                                ),
                              ),
                            )
                    
                          ]
                        ) : const SizedBox.shrink() ,
                      Row(
                          children: [
                            Container(
                              width: maxWidth * 0.65,
                              margin: EdgeInsets.symmetric(
                                horizontal: maxWidth * 0.025,
                                vertical: maxWidth * 0.01,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.15),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: descriptionController,
                                maxLines: 5, // حداکثر ۵ خط
                                minLines: 3, // حداقل ۳ خط
                                style: const TextStyle(fontSize: 16, height: 1.5),
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  labelText: (widget.row.status == 'o')? 'کد پیگیری پستی' :  'توضیحات سفارش',
                                  alignLabelWithHint: true, // برای درست قرار گرفتن لیبل در حالت چندخطی
                                  labelStyle: TextStyle(color: Colors.grey[600]),
                                  prefixIcon: const Icon(Icons.description_outlined, color: Colors.blueAccent),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
                                  ),
                                ),
                              ),
                            )
                    
                          ]
                        ),                  
                    ],
                    
                    ),),
                  ),
                )
      ),
      actions: <Widget>[
        
          SizedBox(
          width: maxWidth * 0.15,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: Colors.blue.shade300, width: 1.5),
            ),
            onPressed: () {
              _captureAndShareOrSave(saveToGallery: false, qrKey: _qrKey);
            },
            child: const Text(
              'اشتراک',
              style: TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        SizedBox(
          width: maxWidth * 0.15,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: Colors.red.shade300, width: 1.5),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'لغو',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        SizedBox(
          width: maxWidth * 0.15,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.teal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                DateTime fullDateTime = DateTime.now().toUtc();;
                print(fullDateTime);
                widget.row.modified_at = DateFormat('yyyy-MM-ddTHH:mm:ssZ').format(fullDateTime);
                widget.row.amount_paid = double.parse(amountPaidController.text);
                widget.row.description = descriptionController.text;
                widget.row.address = addressController.text;
                
                
                BlocProvider.of<OrderDetailBloc>(context).add(UpdateOrderDeatil(widget.row));
              }
            },
            child: const Text(
              'ذخیره',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}


class ListDetailOrderBuilder extends StatefulWidget {
  ListDetailOrderBuilder({
    super.key,
    required this.rows,
  });
  final List<OrderItemEntity> rows;

  @override
  State<ListDetailOrderBuilder> createState() => _ListDetailOrderBuilderState();
}
class _ListDetailOrderBuilderState extends State<ListDetailOrderBuilder> {

  @override
  Widget build(BuildContext context) {
    return
       LayoutBuilder(
        builder: (context, constraints) {
          double rowHeight = constraints.maxHeight;
          double rowWidth = constraints.maxWidth;

          return SizedBox(
            child: Column(
              children: [
                // Header
                Container(
                  width: rowWidth,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                          width: rowWidth * 0.3,
                          child: const Text('نام محصول',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                      SizedBox(
                          width: rowWidth * 0.15,
                          child: const Text('قیمت محصول',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                      SizedBox(
                          width: rowWidth * 0.15,
                          child: const Text("تخفیف",
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                      SizedBox(
                          width: rowWidth * 0.15,
                          child: const Text('تعداد',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                      SizedBox(
                          width: rowWidth * 0.1,
                          child: const Text('قیمت فروش',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                    ],
                  ),
                ),

                // Rows
                Container(
                  width: rowWidth,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: widget.rows.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Center(
                            child: Text(
                              "محصولی در فاکتور وجود ندارد",
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ),
                        )
                      : Column(
                          children: widget.rows.asMap().entries.map((entry) {
                            int index = entry.key;
                            var row = entry.value;
                            return Container(
                              color: index % 2 == 0
                                  ? Colors.grey.shade50
                                  : Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 12),
                              child: Row(
                                children: <Widget>[
                                  SizedBox(
                                      width: rowWidth * 0.3,
                                      child: Text(row.name ?? "",
                                          style: const TextStyle(fontSize: 11))),
                                  SizedBox(
                                      width: rowWidth * 0.15,
                                      child: Text("${row.selling_price ?? 0}",
                                          style: const TextStyle(fontSize: 11))),
                                  SizedBox(
                                      width: rowWidth * 0.15,
                                      child: Text("${row.discount ?? 0}%",
                                          style: const TextStyle(fontSize: 11))),
                                  SizedBox(
                                      width: rowWidth * 0.15,
                                      child: Text("${row.count ?? 0}",
                                          style: const TextStyle(fontSize: 11))),
                                  SizedBox(
                                    width: rowWidth * 0.1,
                                    child: Text(
                                      "${((row.selling_price ?? 0) - ((row.selling_price ?? 0) * (row.discount ?? 0) / 100)) * (row.count ?? 0)} هزار تومان",
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );

        },
      );
  }
}
