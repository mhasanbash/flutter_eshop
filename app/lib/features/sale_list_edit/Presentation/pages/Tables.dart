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


  void _addRow(BuildContext context,) {
    barcodecontroller = TextEditingController(text: scannedText);
    bool _isProcessing = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          scannerController.start();
        });
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 🧾 Title
                        const Row(
                          children: [
                            Icon(Icons.qr_code_scanner_rounded,
                                color: Colors.blueAccent, size: 28),
                            SizedBox(width: 10),
                            Text(
                              'افزودن محصول جدید',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 🧩 Barcode Input
                        TextField(
                          controller: barcodecontroller,
                          decoration: InputDecoration(
                            hintText: "شماره بارکد محصول",
                            prefixIcon: const Icon(Icons.qr_code_2_rounded,
                                color: Colors.blueAccent),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: Colors.blueAccent.withOpacity(0.3)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: Colors.blueAccent, width: 1.5),
                            ),
                          ),
                          onChanged: (value) {
                            scannedText = value;
                            
                          },
                        ),

                        const SizedBox(height: 20),

                        // 📷 Scanner Box
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 260,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.blueAccent.withOpacity(0.4), width: 2),
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.6),
                                Colors.blue.shade50.withOpacity(0.4),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              RotatedBox(
                                quarterTurns: 3,
                                child: MobileScanner(
                                  controller: scannerController,
                                  onDetect: (capture) {
                                    final List<Barcode> barcodes = capture.barcodes;
                                    for (final barcode in barcodes) {
                                      if (_isProcessing) return;
                                      _isProcessing = true;

                                      final code = barcode.rawValue ?? '';
                                      if (code.isNotEmpty) {
                                        playDingSound();
                                        sl<OrderBloc>().add(GetItem(code));
                                        scannerController.stop();
                                        Future.delayed(const Duration(milliseconds: 500), () {
                                          Navigator.of(context).pop();
                                        });
                                      }
                                    }
                                  },
                                ),
                              ),
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Icon(Icons.camera_alt_rounded,
                                    color: Colors.blueAccent.withOpacity(0.7)),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 🔘 Buttons Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.close_rounded, color: Colors.redAccent),
                              label: const Text('لغو',
                                  style: TextStyle(color: Colors.redAccent)),
                              onPressed: () {
                                scannerController.stop();
                                
                                
                                barcodecontroller!.clear();
                                scannedText = "";
                                
                                Future.delayed(const Duration(milliseconds: 500), () {
                                  Navigator.of(context).pop();
                                });
                              },
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.check_circle_outline, size: 20),
                              label: const Text('افزودن'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                final code = barcodecontroller!.text.trim();
                                if (code.isNotEmpty) {
                                    sl<OrderBloc>().add(GetItem(code));
                                    playDingSound();

                                    scannerController.stop();
                                    Navigator.of(context).pop();
                                }

                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              ),
            ),
          ),
        );
      },
    );
  }


  void _deleteRow(int index) {
    sl<OrderBloc>().add(DeleteItem(index));
  }

  @override
  Widget build(BuildContext context) {
      // double screenWidth = MediaQuery.of(context).size.width;
      // double screenHeight = MediaQuery.of(context).size.height;
      double sum = 0;
      double takhfif = 0;
      double cost = 0;
      // final bool isTablet = screenWidth > 700;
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
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.yellowAccent,
                  duration: const Duration(seconds: 2),
                  content: Text(
                    state.message,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            });
          }
        },
        child:BlocBuilder<OrderBloc, OrderState>(
          builder : (_, state){
            bool flag = false;
            bool overcount = true;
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
                else if (state.message ==  "change count"){
                  print("change items count ... ");
                }
                else{
                  for(int i = 0; i < items.length; i++){
                    if(items[i].inventoryItem == state.item!.inventoryItem){
                      print("items[i].id : ${items[i].inventoryItem} / state.item!.id : ${state.item!.inventoryItem} ");
                      if(items[i].count! < items[i].max_count!){
                        items[i].count = items[i].count! + 1;
                        overcount = false;
                      }
                      flag = true;
                      break;
                      
                    }
                  }
                  if(flag == false){
                    items.add(state.item!);
                    
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.greenAccent,
                          duration: const Duration(seconds: 1),
                          content: const Text(
                            "محصول اضافه شد.",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    });
                  }
                  else{
                    if(overcount){
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.yellowAccent,
                            duration: const Duration(seconds: 1),
                            content: const Text(
                              "⚠️ محصول خواسته‌شده موجود نیست",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      });
                    }
                    else{
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.greenAccent,
                            duration: const Duration(seconds: 1),
                            content: const Text(
                              "به تعداد محصول اضافه شد.",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      });
                    }
                    
                  }
                  
                  flag = false;
                  
                }
              }
              else if(state.index != null){
                if(items.elementAtOrNull(state.index!) != null){
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.redAccent,
                          duration: const Duration(seconds: 2),
                          content: const Text(
                            "محصول از لیست حذف شد",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    });
                  items.removeAt(state.index!);
                }

              }
              
              return 
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.6),
                        Colors.white.withOpacity(0.3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16,16,16,0),
                        child: Column(
                          children: [
                            // 🔸 Header Row
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'نام کالا',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'سایز / رنگ',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'قیمت',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                  SizedBox(width: 70, child: Center(child: Text('تعداد'))),
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        'تخفیف',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 40, child: Center(child: Text('حذف'))),
                                ],
                              ),
                            ),

                            const SizedBox(height: 10),

                            // 🔸 List of Items
                            Expanded(
                              child: items.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'هنوز محصولی اضافه نشده است',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    )
                                  : Scrollbar(
                                      thumbVisibility: true,
                                      radius: const Radius.circular(10),
                                      child: ListView.separated(
                                        itemCount: items.length,
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(height: 8),
                                        itemBuilder: (context, index) {
                                          final item = items[index];
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.4),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: Colors.white.withOpacity(0.4)),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 8),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    item.name ?? '-',
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    item.type ?? '-',
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    '${item.selling_price} تومان',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.blueGrey,
                                                    ),
                                                  ),
                                                ),
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    IconButton(
                                                      icon: const Icon(Icons.remove,
                                                          size: 18),
                                                      onPressed: () {
                                                        if (item.count! > 0) {
                                                          item.count = item.count! - 1;
                                                          sl<OrderBloc>().add(ChangeItem(
                                                              "change count"));
                                                        }
                                                      },
                                                    ),
                                                    Text(
                                                      '${item.count}',
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(Icons.add, size: 18),
                                                      onPressed: () {
                                                        if (item.count! < (item.max_count!)) {
                                                          item.count = item.count! + 1;
                                                          sl<OrderBloc>().add(ChangeItem(
                                                              "change count"));
                                                        } else {
                                                          WidgetsBinding.instance.addPostFrameCallback((_) {
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                backgroundColor: Colors.yellowAccent,
                                                                duration: const Duration(seconds: 2),
                                                                content: const Text(
                                                                  "⚠️موجودی کم تر تعداد درخواستی است ",
                                                                  style: TextStyle(
                                                                    color: Colors.black,
                                                                    fontWeight: FontWeight.bold,
                                                                  ),
                                                                ),
                                                                behavior: SnackBarBehavior.floating,
                                                                shape: RoundedRectangleBorder(
                                                                  borderRadius: BorderRadius.circular(10),
                                                                ),
                                                              ),
                                                            );
                                                          });
                                                        }
                                                      },
                                                    ),
                                                  ],
                                                ),
                                                Expanded(
                                                  child: Center(
                                                    child: Text(
                                                      '%${item.discount ?? 0}',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.green,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete_outline),
                                                  color: Colors.red.shade300,
                                                  tooltip: 'حذف',
                                                  onPressed: () => _deleteRow(index),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                            ),

                            const SizedBox(height: 12),

                            // 🔸 Footer Buttons
                            SafeArea(
                              top: false,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(16)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, -2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton.icon(
                                      icon: const Icon(Icons.add),
                                      label: const Text('افزودن'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blueAccent,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 12),
                                      ),
                                      onPressed: () => _addRow(context),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => {
                                        sum, takhfif, cost = 0,
                                        for (int i = 0; i < items.length; i++)
                                        { 
                                          sum += items[i].selling_price! * items[i].count!,
                                          takhfif += (items[i].selling_price! * items[i].discount!/100) * items[i].count!,
                                          cost += items[i].raw_price! * items[i].count!,
                                        },
                                        _showDetailsDialog(takhfif, cost, sum)
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade600,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 24, vertical: 12),
                                      ),
                                      child: const Text('پرداخت'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () => sl<OrderBloc>()
                                          .add(const ChangeItem("clear items")),
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                            color: Colors.red.shade300, width: 1.5),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 12),
                                      ),
                                      child: const Text(
                                        'فاکتور جدید',
                                        style: TextStyle(color: Colors.redAccent),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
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
    // double maxHeight = MediaQuery.of(context).size.height;


    return AlertDialog(
      shape: RoundedRectangleBorder( // اینجا حاشیه را تعریف می‌کنیم
        side: const BorderSide(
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
