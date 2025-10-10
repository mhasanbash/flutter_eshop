import 'dart:ui';

import 'package:app/features/sale_list_edit/Domain/entities/order.dart';
import 'package:app/features/sale_list_edit/Domain/entities/order_item.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/bloc_order_detail/order_detail_bloc.dart';
import 'package:app/features/sale_list_edit/Presentation/bloc/order_bloc.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/final_amount.dart';
import 'package:app/features/sale_list_edit/Presentation/pages/total_per_row.dart';

import 'package:shamsi_date/shamsi_date.dart';

import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:audioplayers/audioplayers.dart';



String _convertDate(String utcString){

    DateTime utcTime = DateTime.parse(utcString).toLocal();

    final jalaliDate = Jalali.fromDateTime(utcTime);

    return '${jalaliDate.year}/${jalaliDate.month.toString().padLeft(2, '0')}/${jalaliDate.day.toString().padLeft(2, '0')}'
                     ' - ${utcTime.hour.toString().padLeft(2, '0')}:${utcTime.minute.toString().padLeft(2, '0')}';
}


class Home extends StatefulWidget {
  Home({super.key, required this.initialItems});

  final List<OrderItemEntity> initialItems;
  
  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  //List<ProductRow> rows = [ProductRow(name: "lebas", price: 20.0, takhfif: 5.0, count:1, category: []), ProductRow(name: "lebas2", price: 24.0, takhfif: 3.0, count:1, category: []), ProductRow(name: "lebas3", price: 31.0, takhfif: 6.2, count:1, category: [])];
  
  String scannedText = '';
  TextEditingController? barcodecontroller;
  late MobileScannerController scannerController;

  late List<OrderItemEntity> items;

  @override
  void initState() {
    super.initState();
    items = List.from(widget.initialItems);
    scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    
  }


  final player = AudioPlayer();

  void playDingSound() async {
    await player.play(AssetSource('beep.mp3'));
  }


  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  void _showDetailsDialog(double discount,
   double cost_raw,
   double amount_raw) {
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        
        return BlocProvider<OrderDetailBloc>(
          create: (_) => sl<OrderDetailBloc>(),
          child:Container(
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
              
            child: 
            BlocListener<OrderDetailBloc, OrderDetailState>(
              listener: (context, state) {
                if (state is OrderDetailDone) {
                  Navigator.of(context).pop(); 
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
                  if (state is OrderDetailInitial) {
                    return OrderDetail(
                      items: items,
                      amount_raw: amount_raw,
                      discount: discount,
                      cost_raw: cost_raw,
                    );
                  } else if (state is OrderDetailLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else //if (state is OrderDetailDone) {
                  {
                    print("state is product detail done. or error");
                    return const SizedBox.shrink(); 
                  } 
                }
              )
            ) 
          )
        );
      },
    );
  }

  void _addRow() {
    barcodecontroller = TextEditingController(text: scannedText);
      
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Container(
            color: Colors.blue.shade50, 
            child: const Text(
              'افزودن محصول جدید',
              style: TextStyle(color: Colors.black), 
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: barcodecontroller,
                decoration: const InputDecoration(hintText: "شماره بارکد محصول"),
                onChanged: (value) {
                  scannedText = value;
                },
              ),
              
               
                RotatedBox(
                  quarterTurns: 3,
                  child: Container(
                        margin: EdgeInsets.only(top: 20),
                        height: 300,
                        width: 300,
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                        child: MobileScanner(
                          controller: scannerController,
                          onDetect: (capture) {
                            final List<Barcode> barcodes = capture.barcodes;
                            for (final barcode in barcodes) {
                              setState(() {
                                scannedText = barcode.rawValue ?? 'بارکد نامشخص';
                                barcodecontroller!.text = scannedText;
                                playDingSound();
                                sl<OrderBloc>().add(GetItem(scannedText));
                                Navigator.of(context).pop();
                              });
                              break;
                            }
                          },
                        )
                      ),
                )
    
            ],
          ),
          actions: [
            TextButton(
              child: const Text('لغو'),
              onPressed: () {
                scannedText = "";
                barcodecontroller!.text = "";
                //SystemChrome.setPreferredOrientations(DeviceOrientation.values);
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('افزودن'),
              onPressed: () {
                print(scannedText);
                sl<OrderBloc>().add(GetItem(scannedText));
                scannedText = "";
                barcodecontroller!.text = "";
                playDingSound();
                //SystemChrome.setPreferredOrientations(DeviceOrientation.values);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteRow(int index) {
    sl<OrderBloc>().add(DeleteItem(index));
  }

  @override
  Widget build(BuildContext context) {
      double screenWidth = MediaQuery.of(context).size.width;
      double screenHeight = MediaQuery.of(context).size.height;
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        
        localizationsDelegates: const [
          GlobalCupertinoLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale("fa", "IR"), // OR Locale('ar', 'AE') OR Other RTL locales
        ],
        locale: const Locale("fa", "IR"),
        
        home: Scaffold(
        backgroundColor: const Color.fromARGB(255, 216, 237, 255),
        
        body:
      BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrdersDone) {
            print("bloc listener ... ");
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
            bool flag = false;
            print("the state is rebuilding widget!");
            if (state is ItemLoading){
              print("bloc builder account loading... ");
              return const Center(child: CircularProgressIndicator());
            }
            
            else//(state is ItemDone)
            {
              print("bloc builder product done... ");
              if (state.item != null){
                
                if (state.message == "clear items"){
                  print("clear items ... ");
                  items.clear();
                }
                else if (items.contains(state.item)){
                  print("duplicate items ... ");
                }
                else{
                  for(int i = 0; i < items.length; i++){
                    if(items[i].inventoryItem == state.item!.inventoryItem){
                      print("items[i].id : ${items[i].inventoryItem} / state.item!.id : ${state.item!.inventoryItem} ");
                      if(items[i].count! < items[i].max_count!){
                        items[i].count = items[i].count! + 1;
                      }
                      flag = true;
                      break;
                    }
                  }
                  if(flag == false){
                    items.add(state.item!);
                  }
                  print("add items ... ");
                  flag = false;
                  
                }
              }
              else if(state.index != null){
                if(items.elementAtOrNull(state.index!) != null){
                  print("remove items ... ");
                  items.removeAt(state.index!);
                }

              }
              
              return 
                Column(
                  children: [
                    Row(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    margin: EdgeInsets.only(
                      top: screenHeight * 0.05,
                      right: screenWidth * 0.05,
                    ),
                    width: screenWidth * 0.7,
                    height: screenHeight * 0.65,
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
                          final rowHeight = constraints.maxHeight * 0.06;
                          final rowWidth  = constraints.maxWidth  * 0.06;

                           
                          return Table(
                            border: TableBorder.symmetric(
                              inside: BorderSide(color: Colors.blueGrey.shade100, width: 1),
                            ),
                            columnWidths: const {
                              0: FlexColumnWidth(0.1),
                              1: FlexColumnWidth(1.5),
                              2: FlexColumnWidth(0.5),
                              3: FlexColumnWidth(),
                              4: FlexColumnWidth(0.5),
                              5: FlexColumnWidth(0.4),
                            },
                            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                            children: [
                              // Header row
                              TableRow(
                                decoration: BoxDecoration(color: Colors.grey.shade200),
                                children: ['#', 'نام محصول', 'قیمت واحد', 'تعداد', 'تخفیف', 'حذف']
                                    .map((text) => Container(
                                          height: rowHeight,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.blueGrey.shade100),
                                          ),
                                          child: Text(
                                            text,
                                            style: const TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                              // Data rows
                              ...items.asMap().entries.map((entry) {
                                final idx  = entry.key;
                                final item = entry.value;
                                
                                return TableRow(
                                  children: [
                                    // Index
                                    Container(
                                      height: rowHeight,
                                      alignment: Alignment.center,
                                      child: Text('${idx + 1}',
                                              style: const TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.w600,
                                            ),),
                                    ),
                                    // Name
                                    Container(
                                      height: rowHeight,
                                      alignment: Alignment.center,
                                      child: Text(item.name ?? '-',
                                              style: const TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.w600,
                                            ),),
                                    ),
                                    
                                    // Price
                                    Container(
                                      height: rowHeight,
                                      alignment: Alignment.center,
                                      child: Text('${item.selling_price}',
                                              style: const TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.w600,
                                            ),),
                                    ),
                                    // Count (editable)
                                    Container(
                                      height: rowHeight,
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Center(
                                        child: StatefulBuilder(
                                          builder: (ctx, setState) {
                                            return Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                // دکمه منفی
                                                IconButton(
                                                  icon: const Icon(Icons.remove, size: 18),
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                  onPressed: () {
                                                    if (item.count! > 0) {
                                                      setState(() {
                                                        item.count = item.count! - 1;
                                                      });
                                                      sl<OrderBloc>().add(ChangeItem("change count"));
                                                    }
                                                  },
                                                ),
                                                // مقدار وسط
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(color: Colors.grey),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    '${item.count}',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                // دکمه مثبت
                                                IconButton(
                                                  icon: const Icon(Icons.add, size: 18),
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                  onPressed: () {
                                                    if (item.count! < (item.max_count ?? double.infinity)) {
                                                      setState(() {
                                                        item.count = item.count! + 1;
                                                      });
                                                      sl<OrderBloc>().add(ChangeItem("change count"));
                                                    } else {
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        const SnackBar(content: Text('تعداد بیش از حد است')),
                                                      );
                                                    }
                                                  },
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ),

                                    // Discount
                                    Container(
                                      height: rowHeight,
                                      alignment: Alignment.center,
                                      child: Text('${item.discount}%', style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                                ),),
                                    ),
                                    // Delete button
                                    Container(
                                      height: rowHeight,
                                      width: rowWidth,
                                      alignment: Alignment.center,
                                      child: IconButton(
                                        iconSize: 15,
                                        icon: const Icon(Icons.delete_outline),
                                        color: Colors.red.shade300,
                                        tooltip: 'حذف',
                                        onPressed: () => _deleteRow(idx),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),

                TotalPerRow(screenWidth : screenWidth, screenHeight : screenHeight, items : items)
              ],
                  ),
                  Builder(
                    builder: (context) {
                      double sum = 0, takhfif = 0, cost = 0;
                        for (int i = 0; i < items.length; i++){
                          sum += items[i].selling_price! * items[i].count!; 
                          takhfif += (items[i].selling_price! * items[i].discount!/100) * items[i].count!;
                          cost += items[i].raw_price! * items[i].count!;
                        }
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                           Container(
                            margin: EdgeInsets.fromLTRB(0, screenWidth*0.005, screenWidth*0.6, 0),
                             child: Align(
                              alignment: Alignment.topLeft,
                              child: SizedBox(
                                width: screenWidth * 0.15,
                                height: screenHeight * 0.15,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final btnHeight = constraints.maxHeight * 0.25;
                                    final btnWidth  = screenWidth * 0.2;
                                    Widget glassButton({required Widget child, required VoidCallback onTap}) {
                                      return ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                          child: Container(
                                            width: btnWidth,
                                            height: btnHeight,
                                            margin: const EdgeInsets.symmetric(vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.1),
                                                  blurRadius: 8,
                                                  offset: Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                onTap: onTap,
                                                splashColor: Colors.white.withOpacity(0.2),
                                                child: Center(child: child),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                             
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        glassButton(
                                          onTap: _addRow,
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.add, color: Colors.white),
                                              SizedBox(width: 6),
                                              Text('افزودن', style: TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                        glassButton(
                                          onTap: () => _showDetailsDialog(takhfif, cost, sum),
                                          child: const Text('پرداخت', style: TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontSize: 12)),
                                        ),
                                        glassButton(
                                          onTap: () => sl<OrderBloc>().add(const ChangeItem("clear items")),
                                          child: const Text('فاکتور جدید', style: TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontSize: 12)),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                             ),
                           ),

                          FinalAmount(screenWidth : screenWidth, screenHeight : screenHeight, sum: sum, takhfif: takhfif,),
                        ],
                      );
                    }
                  ),
                  ],
                );
             }}
            )
            ))
              );
            }

}



class OrderDetail extends StatefulWidget {
  OrderDetail({super.key,
  this.items,
  required this.discount,
  required this.cost_raw,
  required this.amount_raw,

  });

  OrderEntity? row = OrderEntity();
  late double discount = 0;
  late double amount_paid = 0;
  final double cost_raw;
  final double amount_raw;
  List<OrderItemEntity>? items;

  @override
  State<OrderDetail> createState() => _OrderDetailState();
}
class _OrderDetailState extends State<OrderDetail> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController customerController;
  late TextEditingController phonenumberController;
  late TextEditingController descriptionController;
  late TextEditingController discountController;
  late TextEditingController createdController;
  late TextEditingController modifiedController;
  late TextEditingController amountController;
  late TextEditingController amountRawController;
  late TextEditingController amountPaidController;
  


  static const Map<String, String> statusChoices = {
      'f': 'قسطی',
      't': 'نقدی',
  };

  String? status = 't';


  @override
  void initState() {
    super.initState();
    customerController = TextEditingController();
    phonenumberController = TextEditingController(text: "بدون شماره");
    descriptionController = TextEditingController();
    discountController = TextEditingController(text: "${widget.discount}");
    amountController = TextEditingController(text: (widget.amount_raw - widget.discount).toString());
    amountRawController = TextEditingController(text: widget.amount_raw.toString());
    amountPaidController = TextEditingController(text: widget.amount_paid.toString());

    DateTime now = DateTime.now().toUtc();;
          
    widget.row?.created_at = now.toIso8601String();
    widget.row?.modified_at = widget.row!.created_at!;

    print("time: ${widget.row?.created_at}");

    String shamsiCreate = _convertDate(widget.row!.created_at!);
    String shamsiModifie = _convertDate(widget.row!.modified_at!);

    createdController = TextEditingController(text: shamsiCreate);
    modifiedController = TextEditingController(text: shamsiModifie);

  }

  @override
  void dispose() {
    discountController.dispose();
    customerController.dispose();
    phonenumberController.dispose();
    descriptionController.dispose();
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
            widget.discount = double.parse(value);
            amountController.text = "${double.parse(amountRawController.text) - double.parse(discountController.text)}";
          });
          
        },
        readOnly: controller == discountController ? false : true,
      ),
    );
  }

  
  @override
  Widget build(BuildContext context) {
    
    
    bool? type = false;
    

    double maxWidth = MediaQuery.of(context).size.width;
    double maxHeight = MediaQuery.of(context).size.height;


    return AlertDialog(
      shape: RoundedRectangleBorder( // اینجا حاشیه را تعریف می‌کنیم
        side: BorderSide(
          color: Colors.black, // رنگ حاشیه
          width: 2,          // ضخامت حاشیه
        ),
        borderRadius: BorderRadius.circular(16), // گوشه‌های گرد
      ),
      backgroundColor: Colors.white,
      title: const Text('ثبت سفارش'),
      contentPadding: const EdgeInsets.all(16.0),
      content: SingleChildScrollView(
              child: Form(
                key: _formKey,
                  child: Column(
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
                      // لیست سفارشات
                      Container( 
                          width: maxWidth*0.75,
                          height: widget.items!.length*60+95 , 
                          // padding: const EdgeInsets.all(16.0),
                          margin: EdgeInsets.all(32.0),
                          child: ListDetailOrderBuilder(
                            rows: widget.items!,
                          ),
                        ),
                      
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32.0, 16,32,16),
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
                            _buildSummaryField('تخفیف', discountController, maxWidth*0.75*0.4),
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
                        // Container(
                        //   width: maxWidth * 0.3,
                        //   margin: EdgeInsets.symmetric(horizontal: maxWidth * 0.025,vertical: maxWidth * 0.01),
                        //   child: TextFormField(
                        //     controller: customerController,
                        //     decoration: const InputDecoration(labelText: 'نام مشتری'),
                            
                        //     validator: (value) {
                        //       if (value == null || value.isEmpty) {
                        //         return 'نام مشتری الزامی است';
                        //       }
                        //       return null;
                        //     },
                        //   ),
                        // ),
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'شماره تلفن الزامی است';
                              }
                              return null;
                            },
                          ),
                        )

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
                          value: status,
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
                              status = newValue;
                            });
                          },
                          validator: (value) {
                            if (value == null) return 'وضعیت خرید الزامی است';
                            return null;
                          },
                        ),
                      )

                     
                    ],
                  ),
                  status == 'f' ? Row(
                    children: [
                      Padding(
                            padding:  const EdgeInsets.fromLTRB(32.0, 16,32,16),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _buildSummaryField('مبلغ پرداخت شده', amountPaidController, maxWidth*0.75*0.4),
                              ],
                            ),
                          ),
                    ],
                  ): SizedBox(),
                  
                    
                    // Row(
                    //   children: [
                    //     Container(
                    //       width: maxWidth * 0.3,
                    //       margin: EdgeInsets.symmetric(horizontal: maxWidth * 0.025,vertical: maxWidth * 0.01),
                    //       child: TextField(
                    //         controller: createdController,
                    //         decoration: const InputDecoration(labelText: 'تاریخ خرید'),
                    //         readOnly: true,
                    //       ),
                    //     ),
                    //     Container(
                    //       width: maxWidth * 0.3,
                    //       margin: EdgeInsets.symmetric(horizontal: maxWidth * 0.025,vertical: maxWidth * 0.01),
                    //       child: TextField(
                    //         controller: modifiedController,
                    //         decoration: const InputDecoration(labelText: 'تاریخ آخرین ویرایش'),
                    //         readOnly: true,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    
                    Row(
                      children: [
                        Container(
                          width: maxWidth * 0.6,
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
                              labelText: 'توضیحات سفارش',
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
                    // Container(
                    //   width: maxWidth * 0.3,
                    //   margin: EdgeInsets.symmetric(horizontal: maxWidth * 0.025,vertical: maxWidth * 0.01),
                    //   child: TextFormField(
                    //     controller: amountPaidController,
                    //     decoration: const InputDecoration(labelText: 'مبلغ پرداخت شده'),
                        
                    //     validator: (value) {
                    //           if (value == null || value.isEmpty) {
                    //             return 'مبلغ پرداخت شده الزامی است';
                    //           }
                    //           return null;
                    //         },
                    //   )
                    // ), 
                    
                    
                
                    
                  ],
                ),
              ),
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
        SizedBox(width: maxWidth * 0.02),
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
                if (status == 't') {
                  widget.row!.amount_paid = double.parse(amountRawController.text) - double.parse(discountController.text);
                } else {
                  widget.row!.amount_paid = double.parse(amountPaidController.text);
                }

                widget.row!.customer_phone = phonenumberController.text;
                widget.row!.description = descriptionController.text;
                widget.row!.amount = double.parse(amountRawController.text) - double.parse(discountController.text);
                widget.row!.amount_raw = double.parse(amountRawController.text);
                widget.row!.cost_raw = widget.cost_raw;
                widget.row!.is_online = type;
                widget.row!.status = status;

                BlocProvider.of<OrderDetailBloc>(context).add(
                  AddOrderDeatil(widget.row!, widget.items!),
                );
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
      ]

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
