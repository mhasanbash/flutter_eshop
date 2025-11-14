// import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'package:app/features/product_list_edit/Data/models/product.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/bloc/product_bloc.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/bloc_product_detail/product_detail_bloc.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/image_entity_product_bloc/image_entity_product_bloc.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
// import 'dart:html' as html;

import 'package:flutter_image_gallery_saver/flutter_image_gallery_saver.dart';

import 'dart:ui' as ui;

import 'package:share_plus/share_plus.dart';


ConfigService config = sl<ConfigService>();

class StackImage extends StatefulWidget {
  StackImage({
    super.key,
    required this.screenHeight,
    required this.screenWidth,
    required this.images,
    required this.id,
    required this.onImagesUpdated,
  });

  final double screenHeight;
  final double screenWidth;
  List<ProductImageEntity> images;
  final int id;
  final void Function(List<ProductImageEntity>)? onImagesUpdated;

  @override
  State<StackImage> createState() => _StackImageState();
}

class _StackImageState extends State<StackImage> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0, viewportFraction: 1.0);
  }

  Future<File?> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.yellowAccent,
            duration: const Duration(seconds: 1),
            content: const Text(
              "⚠️ عکس خواسته‌شده انتخاب نشد",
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
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Stack(
        children: [
          Image.asset(
            "assets/imageholder.jpg",
            width: widget.screenWidth * 0.5,
            height: widget.screenHeight * 0.4,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 10,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.blue),
              onPressed: () async {
                File? image = await _pickImage();
                if (image != null) {
                  ProductImageEntity newImage = ProductImageEntity(
                    id: null,
                    imageurl: image.path,
                    productid: widget.id,
                  );
                  sl<ImageEntityProductBloc>().add(SaveImageProducts(newImage));
                }
              },
            ),
          ),
        ],
      );
    } else {
      return SizedBox(
        height: widget.screenHeight * 0.4,
        width: widget.screenWidth,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: widget.images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Image.network(
                  "${widget.images[index].imageurl!}",
                  fit: BoxFit.cover,
                  width: widget.screenWidth,
                );
              },
            ),
            Positioned(
              bottom: 10,
              left: 10,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      // print("in product list ${widget.images[_currentIndex].productid}");
                      sl<ImageEntityProductBloc>().add(DeleteImageProducts(widget.images[_currentIndex]));
                      // final newImages = await sl<GetProductImageUseCase>().call(params: widget.id);
                      // setState(() {
                      //   widget.images = newImages;
                      //   if (_currentIndex >= widget.images.length && widget.images.isNotEmpty) {
                      //     _currentIndex = 0;
                      //   }
                      // });
                      // widget.onImagesUpdated?.call(newImages);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.blue),
                    onPressed: () async {
                      File? image = await _pickImage();
                      if (image != null) {
                        ProductImageEntity newImage = ProductImageEntity(
                          id: null,
                          imageurl: image.path,
                          productid: widget.id,
                        );
                        sl<ImageEntityProductBloc>().add(SaveImageProducts(newImage));
                        // final newImages = await sl<GetProductImageUseCase>().call(params: widget.id);
                        // setState(() {
                        //   widget.images = newImages;
                        // });
                        // widget.onImagesUpdated?.call(newImages);
                      }
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.images.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    width: _currentIndex == index ? 16 : 16,
                    height: _currentIndex == index ? 16 : 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index ? Colors.blue : Colors.grey,
                    ),
                  );
                }),
              ),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.blueAccent),
                    onPressed: () {
                      if (_currentIndex > 0) {
                        _pageController.animateToPage(
                          _currentIndex - 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward, color: Colors.blueAccent),
                    onPressed: () {
                      if (_currentIndex < widget.images.length - 1) {
                        _pageController.animateToPage(
                          _currentIndex + 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}


class CategorySelector extends StatefulWidget {
  CategorySelector({super.key, required this.categories, required this.setcategoryname, this.current_category, this.all_parents});

  
  final List<ProductCategoryEntity> categories;
  final Function(int) setcategoryname;
  int? current_category;
  String? all_parents;
  @override
  State<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
    
    List<Widget> categoryWidgets = [];
    TextEditingController categoryController = TextEditingController();
    Map<int, Map<String, dynamic>> cats = {};


    @override
    void initState() {
      categoryController.text = widget.all_parents!;
      super.initState();
    }


    Widget buildCategoryList(ProductCategoryEntity cat, double width, double height){
      // Map<String, dynamic>? temp = cat;
      return SizedBox(
        width: width,
        child: cat.children!.isNotEmpty ? ExpansionTile(
          title: Text(cat.name!),
          children: cat.children!
            .map<Widget>((child) =>  Container(
                  margin: const EdgeInsets.only(left: 16.0),
                  child: Container(
                    child: buildCategoryList(child, width, height),
                  ),
                ),)
            .toList()
          ): SizedBox(
                width: width,
                child: ListTile(
                  title: IconButton(icon : Text(cat.name!), 
                  onPressed: () => {
                    // print("selected category in buildcategoryList : ${cat.name!}"),
                    
                    categoryController.text = cat.name!,
                    widget.setcategoryname(cat.id!),
                    Navigator.of(context).pop(),
                    // for (ProductCategoryEntity cat in widget.categories) {
                    //   print("cats name : ${cat.name!}") 
                    // }
                  }
                ),
              )
      ));
  }

  void buildExpansionTile(double width, double height) {
    
    if(categoryWidgets.isEmpty){
      for (ProductCategoryEntity cat in widget.categories) {
        categoryWidgets.add(buildCategoryList(cat, width, height));
      }
    }
    showDialog(
      context: context,
      builder: (BuildContext context)  {
        return  AlertDialog(
          title: const Text('انتخاب دسته بندی'),
          content:Container(
            width: width,
            height: height,
            child: ListView(
            children:  categoryWidgets,
            ),
          )
        );
      }
      ); 
  }

  
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    
    
    return Column(
      children: [
        TextField(
            controller: categoryController,
            decoration: const InputDecoration(
              labelText: 'دسته بندی',
            ),
            readOnly: true,

          ),
          IconButton(
            icon:  const Text("دسته بندی"),
            onPressed: () {
              buildExpansionTile(screenWidth * 0.5, screenHeight * 0.5);
            },
          ),
      ],
    );
  }
}


class SingleImage extends StatefulWidget {
  const SingleImage({super.key, required this.sendImage});

  final Function(File) sendImage;
  @override
  State<SingleImage> createState() => _SingleImageState();
}

class _SingleImageState extends State<SingleImage> {
  File? imageFile= null;

  Future<File?> _pickImage() async {
  File? _image;
  try{
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _image = File(pickedFile.path);
      // print(pickedFile.path);
    }
  } 
  catch(e) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.yellowAccent,
          duration: const Duration(seconds: 1),
          content: const Text(
            "⚠️ عکی خواسته‌شده انتخاب نشد",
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
  return _image;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(icon: const Row(children: [Icon(Icons.image),Text("بارگذاری عکس جدید")],) , onPressed: () async {imageFile = (await _pickImage())!;await widget.sendImage(imageFile!); setState(() {
          
        });}, ),
        ((imageFile) != null ?  Image.file(imageFile!, width: 100, height: 100) : SizedBox() ),
      ],
    );
  }
}


class InventoryEntry extends StatefulWidget {
  InventoryEntry({this.current_item ,super.key, required this.sharedMap, required this.deleted_entry});
  // final Function(List<InventoryItemEntity>) entries_change;
  // final Function(int) delete_entry;
  final List<int> deleted_entry;
  List<InventoryItemEntity>? current_item;
  final Map<String, List<dynamic>> sharedMap;
  

  @override
  State<InventoryEntry> createState() => _InventoryEntryState();
}

class _InventoryEntryState extends State<InventoryEntry> with AutomaticKeepAliveClientMixin{
  @override
  bool get wantKeepAlive => true;

  late List<InventoryItemEntity> list_entry;

  // Map<String, List<TextEditingController>> _countControllers = {};

  // Map<String, TextEditingController> _priceControllersBySize = {};
  // Map<String, TextEditingController> _rawPriceControllersBySize = {};
  // Map<String, TextEditingController> _discountControllersBySize = {};
  // Map<String, TextEditingController> _sizeControllersBySize = {};
  // Map<String, List<TextEditingController>> _colorControllersBySize = {};

  late Map<String, List<dynamic>> mapSize;
  late int lent;

  @override
  void initState() {
    super.initState();
    mapSize = widget.sharedMap;
    
    lent = widget.current_item!.length;
    for (int i = 0; i < lent; i++) {
      var key = "${widget.current_item![i].size}";
      print("widget.current_item! is : ${widget.current_item!}");
      print("mapSize is : ${mapSize}");

      if (mapSize.containsKey(key)) {
        if (!mapSize[key]!.any((item) =>
          item.size == widget.current_item![i].size &&
          item.color == widget.current_item![i].color)) {
          mapSize[key]!.add(widget.current_item![i]);
        }
        

        // if(_colorControllersBySize[key] != null){
        //   _colorControllersBySize[key]!.add(TextEditingController(
        //   text: widget.current_item![i].color?.toString() ?? ''
        //   ));
        //   _countControllers[key]!.add(TextEditingController(
        //     text: widget.current_item![i].shop_quantity?.toString() ?? '',
        //   )); 
        // }
        // else{
        //   _colorControllersBySize[key] = [TextEditingController(
        //   text: widget.current_item![i].color?.toString() ?? ''
        //   )];
        //   _countControllers[key] = [TextEditingController(
        //     text: widget.current_item![i].shop_quantity?.toString() ?? '',
        //   )]; 
        // }
        
        
        } else {
          mapSize[key] = [widget.current_item![i]];

          // _colorControllersBySize[key] = [TextEditingController(
          // text: widget.current_item![i].color?.toString() ?? ''
          // )];
          // _countControllers[key] = [TextEditingController(
          //   text: widget.current_item![i].shop_quantity?.toString() ?? '',
          // )]; 
        
      }

      // if (!_priceControllersBySize.containsKey(key)) {
      //   _priceControllersBySize[key] = TextEditingController(
      //     text: widget.current_item![i].price?.toString() ?? '',
      //   );
      //     _rawPriceControllersBySize[key] = TextEditingController(
      //       text: widget.current_item![i].raw_price?.toString() ?? '',
      //   );
      //     _discountControllersBySize[key] = TextEditingController(
      //       text: widget.current_item![i].discount?.toString() ?? '',
      //   );
      //   _sizeControllersBySize[key] = TextEditingController(
      //     text: widget.current_item![i].size?.toString() ?? '',
      //   );
      // }
      print("key is : ${key}");
      print("widget.current_item! is : ${widget.current_item!}");
      print("mapSize is : ${mapSize}");
      // print("_colorControllersBySize[key] is : ${_colorControllersBySize[key]}");
      // print("_countControllers[key] is : ${_countControllers[key]}");
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _addEntry(String size, double? price, double? raw_price){
    setState(() {
    
      if (size != 'سایز')
      { 
        InventoryItemEntity newItem = InventoryItemEntity(
            barcode: '',
            color: null,
            shop_quantity: 0,
            size: size,
            price: price!,
            raw_price: raw_price!,
            colorControllersBySize: TextEditingController(),
            countControllers: TextEditingController(text: '0'),
            discountControllersBySize: TextEditingController(),
            priceControllersBySize: TextEditingController(text: price.toString()),
            rawPriceControllersBySize: TextEditingController(text: raw_price.toString()),
            sizeControllersBySize: TextEditingController(text: size)
          );
        // list_entry.add(newItem);
        // widget.entries_change(List.from(list_entry));

        // print("list_entry : ${list_entry}");

        mapSize[size]!.add(
          newItem
        );
        // _countControllers[size]!.add(TextEditingController());
        // _colorControllersBySize[size]!.add(TextEditingController());
      }
      else{
        
          // _priceControllersBySize[size] = TextEditingController(
          // );
          //   _rawPriceControllersBySize[size] = TextEditingController(
          // );
          //   _discountControllersBySize[size] = TextEditingController(
          // );
          // _sizeControllersBySize[size] = TextEditingController(
          // );
          InventoryItemEntity newItem = InventoryItemEntity(
            barcode: '',
            color: null,
            shop_quantity: 0,
            size: size,
            colorControllersBySize: TextEditingController(),
            countControllers: TextEditingController(text: '0'),
            discountControllersBySize: TextEditingController(),
            priceControllersBySize: TextEditingController(),
            rawPriceControllersBySize: TextEditingController(),
            sizeControllersBySize: TextEditingController(text: size)
          );
          // list_entry.add(newItem);

          mapSize[size] = [newItem];

          // _countControllers[size] = [TextEditingController()];
          // _colorControllersBySize[size] = [TextEditingController()];
      }
      

    // list_entry = mapSize.values.expand((e) => e).cast<InventoryItemEntity>().toList();
    // print("list_entry : ${list_entry}");
    // widget.entries_change(list_entry);

    });
  }

  void _removeEntry(String size, int index) {
    setState(() {
      if(mapSize[size]![index].id == null){
        mapSize[size]!.removeAt(index);
        if (mapSize[size]!.length == 0){
          mapSize.remove(size);
        }
      }
      else{
        widget.deleted_entry.add(mapSize[size]![index].id!);
        mapSize[size]!.removeAt(index);
        if (mapSize[size]!.length == 0){
          mapSize.remove(size);
        }
      }
      // _countControllers[size]!.removeAt(index);
      // _colorControllersBySize[size]!.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    

    return SizedBox(
      width: screenWidth,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'موجودی ها',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...mapSize.entries.map((sizeEntry) {
              var size = sizeEntry.key;
              var stocks = sizeEntry.value;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                color: const Color.fromARGB(255, 244, 244, 244),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                decoration: const InputDecoration(labelText: 'سایز'),
                                initialValue: size,//_sizeControllersBySize[size]!.text,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                onChanged: (val) {
                                  if (val.isEmpty || val == size) return;

                                  setState(() {
                                    if (!mapSize.containsKey(val)) {

                                      final oldList = mapSize[size]!;


                                      // _colorControllersBySize[val] =  _colorControllersBySize[size]!;
                                      // _countControllers[val] =  _countControllers[size]!;

                                      for (var item in oldList) {
                                        item.size = val;

                                        item.sizeControllersBySize.text = val;
                                        
                                      }

                                      mapSize[val] = oldList;
                                      mapSize.remove(size);

                                      
                                  

                                      // _priceControllersBySize[val] = _priceControllersBySize[size]!;
                                      // _rawPriceControllersBySize[val] = _rawPriceControllersBySize[size]!;
                                      // _discountControllersBySize[val] = _discountControllersBySize[size]!;
                                      // _sizeControllersBySize[val] = _sizeControllersBySize[size]!;

                                      // _priceControllersBySize.remove(size);
                                      // _rawPriceControllersBySize.remove(size);
                                      // _discountControllersBySize.remove(size);
                                      // _sizeControllersBySize.remove(size);
                                    }

                                    // _sizeControllersBySize[val]!.text = val;
                                  });
                                },
                                validator: (v) => (v == null || v.isEmpty) ? 'سایز را وارد کنید' : null,              
                              ),
                            ),
                            // IconButton(
                            //   icon: const Icon(Icons.update, color: Colors.greenAccent),
                            //   onPressed: () {
                                
                                
                            //   },
                            // ),
                            // IconButton(
                            //   icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            //   onPressed: () {
                                
                            //     mapSize.remove(size);
                            //     _sizeControllersBySize.remove(size);
                            //     list_entry = mapSize.values.expand((e) => e).cast<InventoryItemEntity>().toList();
                            //     widget.entries_change(list_entry);
                            //   },
                            // ),
                          ],
                        ),
                      ),

                    ...stocks.asMap().entries.map((entry) {
                      // var idx = entry.key;
                      var stock = entry.value;
                      // var index = list_entry.indexOf(stock);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color.fromARGB(255, 72, 72, 72)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // رنگ
                            TextFormField(
                              key: ValueKey('${size}_${stocks.indexOf(stock)}'),
                              decoration: const InputDecoration(labelText: 'رنگ'),
                              initialValue: stock.colorControllersBySize.text,//_colorControllersBySize[size]![stocks.indexOf(stock)],
                              onChanged: (val) => setState(() {
                                stock.color = val;
                                stock.colorControllersBySize.text = val;
                                // widget.entries_change(List.from(list_entry)); 
                              }),
                            ),
                            const SizedBox(height: 12),

                            // موجودی‌ها
                            Row(
                              children: [
                                
                                const SizedBox(width: 12),
                                
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("موجودی انبار", style: TextStyle(fontSize: 12)),
                                      Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.grey.shade400),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.remove),
                                              onPressed: () {
                                                setState(() {
                                                  int currentValue = int.tryParse(stock.countControllers.text) ?? 0;
                                                  if (currentValue > 0) {
                                                    currentValue -= 1;
                                                    stock.countControllers.text = currentValue.toString();
                                                    stock.shop_quantity = currentValue;
                                                  }
                                                });
                                              },
                                            ),
                                            Expanded(
                                              child: TextFormField(
                                                key: ValueKey('${size}_${stocks.indexOf(stock)}'),
                                                textAlign: TextAlign.center,
                                                controller: stock.countControllers,//_countControllers[size]![stocks.indexOf(stock)],
                                                keyboardType: const TextInputType.numberWithOptions(decimal: false),
                                                onChanged: (value) {
                                                  final val = int.tryParse(value);
                                                  if (val != null && val >= 0) {
                                                    stock.shop_quantity = val;
                                                    stock.countControllers.text = val.toString();
                                                  }
                                                },
                                                decoration: const InputDecoration(
                                                  border: InputBorder.none,
                                                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.add),
                                              onPressed: () {
                                                setState(() {
                                                  int currentValue = int.tryParse(stock.countControllers.text) ?? 0;
                                                  currentValue += 1;
                                                  stock.countControllers.text = currentValue.toString();
                                                  stock.shop_quantity = currentValue;
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  onPressed: () => _removeEntry(size, stocks.indexOf(stock)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _addEntry(size,  double.tryParse(mapSize[size]?[0].priceControllersBySize.text ?? '') ?? 0.0  ,double.tryParse(mapSize[size]?[0].priceControllersBySize.text ?? '') ?? 0.0),
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('اضافه کردن رنگ'),
                      ),
                    ),

                    const Divider(height: 32, color: Colors.black26),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            // key: ValueKey('${size}_${mapSize[size]?[0].rawPriceControllersBySize?.text??""}'),
                            decoration: const InputDecoration(labelText: 'قیمت خام'),
                            initialValue: mapSize[size]?[0].rawPriceControllersBySize.text,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (value) {
                              setState(() {
                                final list = mapSize[size]!;

                              for (var item in list) {
                                item.raw_price = double.parse(value);
                                item.rawPriceControllersBySize.text = value;
                              }
                              });
                              
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            // key: ValueKey('${size}_${mapSize[size]?[0].priceControllersBySize?.text?? ""}'),
                            decoration: const InputDecoration(labelText: 'قیمت فروش'),
                            initialValue: mapSize[size]?[0].priceControllersBySize.text,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (value) {
                              setState(() {
                                final list = mapSize[size]!;

                                for (var item in list) {
                                  item.price = double.parse(value);
                                  item.priceControllersBySize.text = value;
                                }
                              });
                              
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: ValueKey('${size}_${mapSize[size]?[0].discountControllersBySize?.text??""}'),
                      decoration: const InputDecoration(labelText: 'تخفیف'),
                      controller: mapSize[size]?[0].discountControllersBySize,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ],
                ),
              ),
            );

          }).toList(),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _addEntry("سایز", 0, 0),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('اضافه کردن یک سایز'),
            ),
          ),
        ],
      ),
    ),
  );

  }
}


class AddProductDialog extends StatefulWidget {
  final List<ProductCategoryEntity> categories;
  AddProductDialog({ required this.categories });

  @override
  _AddProductDialogState createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController datejoinedController = TextEditingController();
  // List<InventoryItemEntity>? entries;
  int? selected_category;
  String? status = 'p';
  File? image = null;
  File? imageFile;

  static const Map<String, String> statusChoices = {
    'p': 'نمایش در سایت',
    'd': 'عدم نمایش در سایت',
  };


  Widget _buildTextField(TextEditingController controller, String label,
      [TextInputType keyboardType = TextInputType.text, int maxLines = 1]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    const _chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    Random _rnd = Random();
    String getRandomString(int length) => String.fromCharCodes(Iterable.generate(
        length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

    // double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    DateTime fullDateTime = DateTime.now();
    datejoinedController.text = DateFormat('yyyy-MM-dd HH:mm').format(fullDateTime);

    final media = MediaQuery.of(context);
    return  AlertDialog(
      backgroundColor: Colors.blue[50],
        title: const Text('اضافه کردن محصول'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: screenWidth * 0.85,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Expanded(
                      flex: 2,
                      child: Card(
                        color: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        margin: const EdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const Text("عکس اصلی: "),
                              const SizedBox(width: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:  SingleImage(sendImage: (imageFile) => image = imageFile),

                              ),
                            ],
                          ),
                        ),
                      ),

                    ),

                    const SizedBox(width: 20),

                    Expanded(
                        flex: 3,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Card(
                                color: Colors.white,
                                elevation: 4,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                margin: const EdgeInsets.all(8),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [

                                      const SizedBox(height: 16),
                                      _buildTextField(nameController, 'نام محصول'),
                                      const SizedBox(height: 12),
                                      CategorySelector(current_category : null ,categories: widget.categories, all_parents: " ", setcategoryname: (cat) => {
                                        selected_category = cat
                                      }),
                                      const SizedBox(height: 16),
                                      DropdownButtonFormField<String>(
                                        value: status,
                                        decoration: InputDecoration(
                                          labelText: 'نمایش محصول',
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        items: statusChoices.entries.map((entry) {
                                          return DropdownMenuItem<String>(
                                            value: entry.key,
                                            child: Text(entry.value),
                                          );
                                        }).toList(),
                                        onChanged: (newValue) => status = newValue!,
                                      ),
                                      const SizedBox(height: 16),
                                      _buildTextField(descriptionController, 'توضیحات', TextInputType.multiline),
                                      // InventoryEntry(
                                      //   entries_change : (List<InventoryItemEntity> ent) => {setState(() {
                                      //     entries = ent;
                                      //   })}, delete_entry: (int id) => print(id),
                                      //   current_item: [],),
                                    ],
                                  ),
                                ),
                              )
                            ]
                        )


                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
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
              ProductEntity newproduct = ProductEntity(
                id:null,
                name: nameController.text,
                description: descriptionController.text,
                image: image?.path,
                published: datejoinedController.text,
                status: status,
                slug: getRandomString(10),
                category: selected_category,
              );

              // sl<ProductBloc>().add(SaveProducts(newproduct, entries??[]));
              sl<ProductBloc>().add(SaveProducts(newproduct));
              // setState(() {
              //   _selected.add(false);
              // });

              // print(image);
              setState(() {
                Navigator.of(context).pop();
              });
            },
          ),
        ],
      );
  }
}


class QrCodeShow extends StatefulWidget {
  const QrCodeShow({super.key, this.entries, this.product_name});
  final List<InventoryItemEntity>? entries;
  final String ? product_name;

  @override
  State<QrCodeShow> createState() => _QrCodeShowState();
}

class _QrCodeShowState extends State<QrCodeShow> {
  final GlobalKey _qrKey = GlobalKey();
  InventoryItemEntity? selectedEntry;


  Future<void> _captureAndShareOrSave({required bool saveToGallery,required GlobalKey qrKey}) async {  
    try { 
      RenderRepaintBoundary boundary = qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/qr_temp.png'); 
      await file.writeAsBytes(pngBytes); 
      if (saveToGallery) 
      { 
        if (Platform.isAndroid) 
        { 
          try 
          { 
            await FlutterImageGallerySaver.saveImage(pngBytes);
            
          } catch (e) 
          { 
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.redAccent,
                  duration: const Duration(seconds: 1),
                  content: const Text(
                    "⚠️  عکس ذخیره نشد",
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
          } else if (Platform.isWindows) 
          { 
            // ✅ Windows: Save to desktop 
            final directory = await getApplicationDocumentsDirectory();
            final filePath = "${directory.path}/barcode_${DateTime.now().millisecondsSinceEpoch}.png";
            final file = File(filePath); await file.writeAsBytes(pngBytes);
            // print("Saved to Windows path: $filePath");
          } else { 
            // print("This platform is not supported yet.");
            } 
          } else { 
            await Share.shareXFiles([XFile(file.path)], text: 'بارکد من');
            } 
          } catch (e) { 
            // print("ERROR: $e");
            ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text("خطا: $e")), ); 
          } 
  }

  
  @override
  Widget build(BuildContext context) {
    // double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return 
    
    Column(
      children: [
        DropdownButton<InventoryItemEntity>(
            value: selectedEntry,
            hint: Text("انتخاب کنید"),
            items: widget.entries!.map((entry) {
              return DropdownMenuItem<InventoryItemEntity>(
                value: entry,
                child: Text("${entry.color} / ${entry.size}"),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                
                selectedEntry = val;
                // print("selectedEntry!.barcode : ${selectedEntry!.barcode}");
              });
            },
          ),
        selectedEntry != null ? 
          RepaintBoundary(
            key: _qrKey,
            child: Center(
              child: Container(
                color: Colors.white, 
                width: screenWidth * 0.4,
                child: Row(
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(2.0, 0, 40.0, 0),
                          child: QrImageView(
                            data: selectedEntry!.barcode!,
                            size: screenWidth * 0.175,
                            embeddedImageStyle: const QrEmbeddedImageStyle(
                              size: ui.Size(45, 45),
                            ),
                          ),
                        ),
                        Text(selectedEntry!.barcode!)
                      ],
                    ),
                    SizedBox(width: 20),
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Column(
                        children: [
                          Image.asset("assets/khalij.png", width: screenWidth * 0.125, height: 100),
                          const Text("فروشگاه خلیج فارس", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.fromLTRB(2.0, 0, 2.0, 0),
                            width: screenWidth * 0.15,
                            child: Text(
                              "${widget.product_name} / ${selectedEntry!.color} / ${selectedEntry!.size}",
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            "قیمت : ${selectedEntry!.price} هزار تومان",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    

                  ],
                ),
              ),
            ),
            
          ) : SizedBox(width: 5,),
          const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () =>  _captureAndShareOrSave(saveToGallery: true, qrKey: _qrKey),
                          // onPressed: () =>  _captureAndShareOrSave(saveToGallery: true, qrKey: _qrKey, context: context,),
                          icon: const Icon(Icons.save_alt),
                          label: const Text("ذخیره"),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: () => _captureAndShareOrSave(saveToGallery: false, qrKey: _qrKey),
                          // onPressed: () => _captureAndShareOrSave(saveToGallery: false, qrKey: _qrKey, context: context,),
                          icon: const Icon(Icons.share),
                          label: const Text("اشتراک"),
                        ),
                      ],
                    )
      ],
    ); 
  }
}


class ChangeProductDialog extends StatefulWidget {
  final ProductEntity? row;
  final List<ProductCategoryEntity>? categories;
  final String ? error;
  ChangeProductDialog({ super.key, this.row, this.categories, this.error});

  @override
  _ChangeProductDialogState createState() => _ChangeProductDialogState();
}

class _ChangeProductDialogState extends State<ChangeProductDialog> {
  bool _initialized = false;
  late final ImageEntityProductBloc imageEntityBloc;
  List<ProductImageEntity> productimages = [];
  List<InventoryItemEntity>? entries;
  List<InventoryItemEntity>? new_entries;
  
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  File? image;
  int? selected_category;
  

  Map<String, List<dynamic>> mapSize = {};
  List<int> deleted_entry = [];

  

  static const Map<String, String> statusChoices = {
    'p': 'نمایش در سایت',
    'd': 'عدم نمایش در سایت',
  };

  @override
  void initState() {
    super.initState();
    if (widget.row != null){
      titleController = TextEditingController(text: widget.row!.name!);
      descriptionController = TextEditingController(text: widget.row!.description);

      imageEntityBloc = sl<ImageEntityProductBloc>();

      imageEntityBloc.add(GetImageProduct(widget.row!.id!));
      imageEntityBloc.add(GetInventoryItemProduct(widget.row!.id!));
    }
  }

  Future<void> shareImagesAndText(List<ProductImageEntity> images, String caption) async {
    final tempDir = await getTemporaryDirectory();

    final xFiles = await Future.wait(images.map((img) async {
      final response = await http.get(Uri.parse(img.imageurl!));
      final file = await File('${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg')
          .writeAsBytes(response.bodyBytes);
      return XFile(file.path);
    }));

    Share.shareXFiles(xFiles, text: caption);
  }

  Widget _buildTextField(TextEditingController controller, String label,
      [TextInputType keyboardType = TextInputType.text, int maxLines = 1]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {


    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    String detail_of_product = "" ;
    int total_amount = 0;
    //print(entries);
    
   
    
    return (widget.error != null ||  widget.row == null) ?  const Text("دریافت محصول با خطا روبه رو شد!") : AlertDialog(
      backgroundColor: Colors.blue[50],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                title: const Text(
                  '🛍️ مشخصات محصول',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  child: BlocConsumer<ImageEntityProductBloc, ImageProductsState>(
                    bloc: imageEntityBloc,
                    listener: (ctx, state) {
                      if (state is ImageProductsDone && !_initialized) {
                        setState(() {
                          entries = state.entries;
                          // new_entries = [...?entries];
                          productimages = state.images;
                          _initialized = true;
                        });
                        // if(new_entries != null){
                        //   for (int i = 0; i < new_entries!.length; i++){
                        //     total_amount += new_entries![i].shop_quantity!;
                        //     detail_of_product += "رنگ : ${new_entries![i].color} " " / سایز : ${new_entries![i].size} " " / قیمت : ${new_entries![i].price} " " / موجودی : ${new_entries![i].shop_quantity} عدد \n";
                        //   }
                        //   detail_of_product += "موجودی کل : ${total_amount}";
                        // }
                      }
                    },
                    builder: (ctx, state) {
                        productimages = state.images?? [];
                        entries = state.entries ?? [];
                        new_entries = entries?.map((e) => InventoryItemEntity(
                          id: e.id,
                          color: e.color,
                          size: e.size,
                          price: e.price,
                          raw_price: e.raw_price,
                          shop_quantity: e.shop_quantity,
                          barcode: e.barcode,
                          countControllers: e.countControllers,
                          colorControllersBySize: e.colorControllersBySize,
                          discountControllersBySize: e.discountControllersBySize,
                          priceControllersBySize: e.priceControllersBySize,
                          rawPriceControllersBySize: e.rawPriceControllersBySize,
                          sizeControllersBySize: e.sizeControllersBySize
                        )).toList() ?? [];

                        detail_of_product="";
                        total_amount=0;
                        if(new_entries != null){
                          for (int i = 0; i < new_entries!.length; i++){
                            total_amount += new_entries![i].shop_quantity!;
                            detail_of_product += "رنگ : ${new_entries![i].color} " " / سایز : ${new_entries![i].size} " " / قیمت : ${new_entries![i].price} " " / موجودی : ${new_entries![i].shop_quantity} عدد \n";
                          }
                          detail_of_product += "موجودی کل : ${total_amount}";
                        }
                       
                       
                    return SingleChildScrollView(
                    child: SizedBox(
                      
                      child: 
                          Column(
                           crossAxisAlignment: CrossAxisAlignment.stretch,
                  
                            children: [
                              
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                  
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Card(
                                      color: Colors.white,
                                      elevation: 4,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      margin: const EdgeInsets.all(8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                              children: [
                                                const Text("گالری تصاویر", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                                const SizedBox(height: 12),
                                                (!_initialized || state is ImageProductsLoading) ? const Center(child: CircularProgressIndicator()) : StackImage(
                                                  screenHeight: screenHeight,
                                                  screenWidth: screenWidth / 2.5,
                                                  images: productimages,
                                                  id: widget.row!.id!,
                                                  onImagesUpdated: (newImages) {
                                                    setState(() => productimages = newImages);
                                                  },
                                                ),
                                                const SizedBox(height: 16),
                                                Row(
                                                  children: [
                                                    const Text("عکس اصلی: "),
                                                    const SizedBox(width: 10),
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: widget.row!.image!.isNotEmpty
                                                          ? Image.network("${config.baseUrl}/${widget.row!.image}", width: 80, height: 80)
                                                          : Image.asset("assets/imageholder.jpg", width: 80, height: 80),
                                                    ),
                                                    
                                                      Padding(
                                                        padding: const EdgeInsets.all(16.0),
                                                        child: IconButton(
                                                          
                                                          icon:  Icon(Icons.share, size: 30,),
                                                          onPressed: () {
                                                            if (productimages.isNotEmpty) {
                                                              shareImagesAndText(productimages, "نام محصول : ${widget.row!.name} / توضیحات : ${widget.row!.description} \n موجودی ها : \n ${detail_of_product} ");
                                                            }
                                                          },
                                                        ),
                                                      ),
                              
                                                  ],
                                                ),
                                                Divider(height: 30),
                              
                                                (!_initialized || state is ImageProductsLoading) ? const Center(child: CircularProgressIndicator()) : QrCodeShow(entries : new_entries, product_name: titleController.text,) ,
                              
                                                
                              
                                                const Divider(height: 30),
                                                Container(
                                                  height: screenHeight,
                                                  width: screenWidth / 2.5,
                                                  padding: const EdgeInsets.all(12),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(16),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.1),
                                                        blurRadius: 8,
                                                        offset: Offset(0, 4),
                                                      )
                                                    ],
                                                  ),
                                                  child: SingleChildScrollView(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: detail_of_product
                                                          .split('\n')
                                                          .map((line) {
                                                            final parts = line.split('-');
                                                            final color = parts.length > 0 ? parts[0].trim() : '';
                              
                                                            return Padding(
                                                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                              child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    color,
                                                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
                                                                  ),
                                                                  
                                                                ],
                                                              ),
                                                            );
                                                          })
                                                          .toList(),
                                                    ),
                                                  ),
                                                )
                                              ],
                                            )
                              
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 4,
                                    child: Card(
                                      color: Colors.white,
                                      elevation: 4,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      margin: const EdgeInsets.all(8),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                              children: [
                                                SingleImage(sendImage: (imageFile) => image = imageFile),
                                                const SizedBox(height: 16),
                                                _buildTextField(titleController, 'نام محصول'),
                                                const SizedBox(height: 12),
                                                CategorySelector(
                                                  current_category: widget.row!.category,
                                                  categories: widget.categories!,
                                                  all_parents: widget.row!.all_parents!.join(' > '),
                                                  setcategoryname: (cat) => selected_category = cat,
                                                ),
                                                const SizedBox(height: 16),
                                                DropdownButtonFormField<String>(
                                                  value: widget.row!.status ?? 'p',
                                                  decoration: InputDecoration(
                                                    labelText: 'نمایش محصول',
                                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                                  ),
                                                  items: statusChoices.entries.map((entry) {
                                                    return DropdownMenuItem<String>(
                                                      value: entry.key,
                                                      child: Text(entry.value),
                                                    );
                                                  }).toList(),
                                                  onChanged: (newValue) => widget.row!.status = newValue!,
                                                ),
                                                const SizedBox(height: 16),
                                                _buildTextField(descriptionController, 'توضیحات', TextInputType.multiline),
                                                Container(
                                                  width: screenWidth,
                                                  height: (screenHeight*new_entries!.length+200) ,
                                                  child: (!_initialized || state is ImageProductsLoading) ? const Center(child: CircularProgressIndicator()) : InventoryEntry(
                                                    sharedMap: mapSize,
                                                    // delete_entry: (int id) => deleted_entry.add(id),
                                                    deleted_entry: deleted_entry,
                                                    current_item: new_entries,
                                                                                
                                                  ),
                                                ),
                                              ],
                                            )
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                    ),
                  );
                  }),
                ),
                actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                actions: <Widget>[
                  TextButton.icon(
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('لغو', style: TextStyle(color: Colors.red)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('ذخیره سازی موجودی ها'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      new_entries = mapSize.values.expand((e) => e).cast<InventoryItemEntity>().toList();
                      print("new_entries : ${new_entries}");
                      print("old_items.id : ${entries}");
                      sl<ImageEntityProductBloc>().add(UpdateInventoryItemProducts(new_entries!, entries!, widget.row!.id!, deleted_entry));
                    },
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('ذخیره'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      ProductEntity newproduct = ProductEntity(
                        id: null,
                        name: titleController.text,
                        description: descriptionController.text,
                        image: image?.path,
                        published: widget.row!.published,
                        status: widget.row!.status,
                        slug: widget.row!.slug,
                        category: selected_category ?? widget.row!.category,
                      );
                      sl<ProductDetailBloc>().add(UpdateProduct(newproduct));
                      // Navigator.of(context).pop();
                    },
                  ),
                ],
              );
  }
}




class ProductListWidget extends StatefulWidget {
  const ProductListWidget({super.key});

  @override
  State<ProductListWidget> createState() => _ProductListWidgetState();
}

class _ProductListWidgetState extends State<ProductListWidget> {
  

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return  BlocProvider<ProductBloc>.value(
      value: sl<ProductBloc>()..add(const GetProducts("","")),
      child:Container(
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      margin: EdgeInsets.fromLTRB(screenWidth*0.05, screenHeight*0.05, screenWidth*0.05, screenHeight*0.05),
      
      child: ListTileSelectExample(),));
  }
}



class ListTileSelectExample extends StatefulWidget {
  const ListTileSelectExample({super.key});

  @override
  ListTileSelectExampleState createState() => ListTileSelectExampleState();
}

class ListTileSelectExampleState extends State<ListTileSelectExample> {
  late List<ProductEntity> rows;
  late List<ProductCategoryEntity> categories;
  late List<ProductImageEntity> images;
  bool isSelectionMode = false;
  late int listLength ;
  late List<bool> _selected = [];
  late List<int> _selectedproductid = [];
  bool _selectAll = false;
  
  int? currentPage = 1;
  int? totalPages = 0 ;//(sl<ProductManager>().count??1 / 50).ceil();

  String? searchText = "";
  String? selected_category;
  //for category in buildCategoryList function
  
  

  static const Map<String, String> statusChoices = {
    'p': 'نمایش در سایت',
    'd': 'عدم نمایش در سایت',
  };


  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _selected.clear();
    super.dispose();
  }


  Future<bool> showConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأیید عملیات'),
          content: const Text('آیا مطمئن هستید؟'),
          actions: <Widget>[
            TextButton(
              child: const Text('خیر'),
              onPressed: () {
                Navigator.of(context).pop(false);  
              },
            ),
            TextButton(
              child: const Text('بله'),
              onPressed: () {
                Navigator.of(context).pop(true);  
              },
            ),
          ],
        );
      },
    ) ?? false; 
  }

  // This function is called whenever the text field changes
  void _runFilter(String enteredKeyword) {
    if (enteredKeyword == "" || enteredKeyword.isEmpty) {
      // print("enteredKeyword $enteredKeyword");
      sl<ProductManager>().subject = "";
        currentPage = 1;
 
      
      sl<ProductBloc>().add(GetProducts("", ""));
      // if the search field is empty or only contains white-space, we'll display all users
    } else {
      // print("enteredKeyword in secend if $enteredKeyword");
      sl<ProductManager>().subject = enteredKeyword;
      sl<ProductBloc>().add(GetProducts(enteredKeyword,""));
  
        totalPages = ((sl<ProductManager>().count??1) / 50).ceil();

    }
  }

  void add_product()  {
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddProductDialog(
        categories: categories,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    
    double iconsize = MediaQuery.of(context).size.height*0.035;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height*0.1,
        backgroundColor: Colors.white,
        title: Padding( 
          padding: EdgeInsets.all( MediaQuery.of(context).size.height*0.01), 
          child: const Text(
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              ),
          'لیست محصولات',
          ),),
        leading: Padding(padding: EdgeInsets.fromLTRB(0,0,MediaQuery.of(context).size.height*0.025,0) ,
          child: isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    // print("clear aLL of element");
                    _selectedproductid.clear();
                    isSelectionMode = false;
                  });
                },
              )
            : Icon(Icons.grid_on),),
        actions: <Widget>[Padding(padding: EdgeInsets.fromLTRB(MediaQuery.of(context).size.height*0.02, 0, 0, 0),
          child :
          IconButton(
              icon:  Icon(Icons.add, size: iconsize,),
              onPressed: () {
                add_product();
              },
            ),
            ),

          if (isSelectionMode)
            IconButton(icon: Icon(Icons.delete, size: iconsize,), color: Colors.red,
             onPressed: () async { 
              // print("productid : ${_selectedproductid}");
              bool confirmed = await showConfirmationDialog(context);
                if (confirmed){
                  sl<ProductBloc>().add(DeleteProducts(_selectedproductid));
                }
              }
              
            ),

          if (isSelectionMode)
          Padding(padding: EdgeInsets.fromLTRB(MediaQuery.of(context).size.height*0.020, 0, MediaQuery.of(context).size.height*0.020, 0),
            child :TextButton(
                child: !_selectAll
                    ? const Text(
                        'select all',
                        style: TextStyle(color: Colors.red, fontSize: 15),
                      )
                    : const Text(
                        'unselect all',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                      
                onPressed: () {
                  _selectAll = !_selectAll;
                  setState(() {
                    _selected =
                        List<bool>.generate(listLength, (_) => _selectAll);
                    if (_selectAll){
                      for (int i = 0; i < listLength; i++) {
                        _selectedproductid.add(rows[i].id!);
                      }
                      // print("productid : ${_selectedproductid}");
                    }
                    else{
                      // print("clear aLL of element");
                      _selectedproductid.clear();
                    }
                  });
                }),)
        ],
      ),
      body:_buildbody()
      );
  }

  _buildbody() {
    
    final width = MediaQuery.of(context).size.width * 0.3;
    // print("sl<ProductManager>().count : ${sl<ProductManager>().count} / floor :  ${((sl<ProductManager>().count??1) / 10).ceil()}");
    return Column(
      children: [
        Center(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, 3),
                  blurRadius: 5,
                ),
              ],
              border: Border.all(color: Colors.grey[400]!),
            ),
            child: Padding(
              padding:  EdgeInsets.fromLTRB(width, 10, width, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const SizedBox(height: 12),
                                      // CategorySelector(
                                      //             current_category: null,
                                      //             categories: categories,
                                      //             all_parents: "widget.row.all_parents!.join(' > ')",
                                      //             setcategoryname: (cat) {for(int i = 0 ; i<=categories.length; i++){
                                      //               if(categories[i].id == cat){
                                      //                 selected_category = categories[i].name;
                                      //               }
                                      //             }
                                      //             },
                                      //           ),
                        Expanded(
                          child: TextField(
                            maxLines: null, 
                            onChanged: (value) {
                              searchText = value;
                            },
                            decoration: const InputDecoration(
                              labelText: "نام محصول",
                              contentPadding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                              border: OutlineInputBorder(), 
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            _runFilter(searchText ?? '');
                          },
                          icon: const Icon(Icons.search),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              searchText = '';
                              
                            });
                            _runFilter('');
                          },
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                  
                ],
              ),
            ),
          ),
        )
        ,
        Expanded(
          child: BlocListener<ProductBloc, ProductState>(
            listener: (context, state) {
              if (state is ProductsDone) {
                // print("bloc listener ... ");
                setState(() {
                    totalPages = ((sl<ProductManager>().count??1) / 50).ceil();

                  });
               
              }
            },
            child:BlocBuilder<ProductBloc, ProductState>(
              builder : (_, state){
                // print("the state is rebuilding widget! ");
                if (state is ProductsLoading){
                  // print("bloc builder account loading... ");
                  return const Center(child: CircularProgressIndicator());
                }
                else if (state is ProductsDone){
                  // print("bloc builder product done... ");
          
          
                  // images = state.images!;
                  rows = state.products;
                  categories = state.categories;
                  listLength = state.products.length;

                  
                  

                  if (_selected.isEmpty) {
                    _selected = List<bool>.generate(listLength, (_) => _selectAll);
                  }
                
                  return Container(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          ),
                        child: GridBuilder(
                            categories: categories,
                            // productimages:images,
                            rows: rows,
                            isSelectionMode: isSelectionMode,
                            selectedList: _selected,
                            selectedProductid: _selectedproductid,
                            onSelectionChange: (bool x) {
                              setState(() {
                                isSelectionMode = x;
                              });
                            },
                          ),
                      )  
                    );
                  }
                  else{
                    return const SizedBox();
                  }
                })
              ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: currentPage! > 1
                  ? () {
                      setState(() {
                        currentPage = currentPage! - 1;
                      });
                      sl<ProductBloc>().add(GetProducts("", "$currentPage"));
                    }
                  : null,
              icon: const Icon(Icons.arrow_back, size: 20),
              label: const Text("قبلی"),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade600,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8), // میشه صفر هم گذاشت
                ),
              ),
            ),
            const SizedBox(width: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                "صفحه $currentPage از $totalPages",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 20),
            FilledButton.icon(
              onPressed: currentPage! < totalPages!
                  ? () {
                      setState(() {
                        currentPage = currentPage! + 1;
                      });
                      sl<ProductBloc>().add(GetProducts("", "$currentPage"));
                    }
                  : null,
              icon: const Icon(Icons.arrow_forward, size: 20),
              label: const Text("بعدی"),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade600,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8), // میشه صفر هم گذاشت
                ),
              ),
            ),
          ],
        )

      ],
    );
  }
}


class GridBuilder extends StatefulWidget {
  GridBuilder({
    super.key,
    required this.selectedList,
    required this.isSelectionMode,
    required this.onSelectionChange,
    required this.rows,
    // required this.productimages,
    required this.categories,
    required this.selectedProductid,
  });
  late List<ProductCategoryEntity> categories;
  late List<int> selectedProductid;
  late List<ProductEntity> rows;
  // late List<ProductImageEntity> productimages;
  final bool isSelectionMode;
  final ValueChanged<bool>? onSelectionChange;
  final List<bool> selectedList;

  @override
  GridBuilderState createState() => GridBuilderState();
}

class GridBuilderState extends State<GridBuilder> {
  late ScrollController _scrollController;
  bool isLoading = false;
  


  static const Map<String, String> statusChoices = {
    'p': 'نمایش در سایت',
    'd': 'عدم نمایش در سایت',
  };


  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!isLoading && sl<ProductManager>().nextPageUrl != null) {
        isLoading = true;
        // sl<ProductBloc>().add(LoadMoreProducts(_foundUsers, sl<ProductManager>().subject??""));
      }
    }
  }

  

  void _toggle(int index, int id) {
    if (widget.isSelectionMode) {
      setState(() {
        widget.selectedList[index] = !widget.selectedList[index];
        if (widget.selectedProductid.contains(id)) {
            widget.selectedProductid.remove(id);
          }
          else{
            widget.selectedProductid.add(id);
          }
      });
    }
  }

  void _handleTap(int index, int id) {
    if(widget.isSelectionMode){
      _toggle(index, id);
    }
    else{
      _showDetailsDialog(context, widget.rows[index].name!);
    }
  }

  List<ProductEntity> _foundUsers = [];
  @override
  initState() {
    _scrollController = ScrollController()..addListener(_onScroll);
    _foundUsers = widget.rows;
    
    super.initState();
  }



  Future<void> _showDetailsDialog(BuildContext context, String name) async {
    showDialog(
      
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BlocProvider<ProductDetailBloc>.value(
          value: sl<ProductDetailBloc>()..add(GetProduct(name)),
          child:Container(
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            
            child: 
            BlocListener<ProductDetailBloc, ProductDetailState>(
              listener: (context, state) {
                if (state is ErrorProuctDetailState) {
                  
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
              child:BlocBuilder<ProductDetailBloc, ProductDetailState>(
                builder : (_, state){
                  if (state is ProductDetailLoading){
                    // print("bloc builder order loading... ");
                    return const Center(
                      child: Column(
                        children: [
                          Center(child: CircularProgressIndicator()),
                          Text(
                              "در حال دریافت محصول ...",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    );
                  }
                  else if (state is ProductDetailDone) {
                    ProductEntity row = state.product;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.greenAccent,
                          duration: const Duration(seconds: 1),
                          content: const Text(
                            "محصول دریافت شد",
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
                    return ChangeProductDialog(row: row, categories: widget.categories);
                  }
                  else {
                    // print("state is orderDetail error...");
                    return ChangeProductDialog(row: null, categories: null, error: state.message);
                  }
                }
              )
            ) 
          )
        );
      }
      
    );
  }

  @override
  Widget build(BuildContext context) {
    int size;
    double width = MediaQuery.of(context).size.width ;
    double height = MediaQuery.of(context).size.height ;
    if (width > 800 ){size = 4;}
    else if (width < 400 ){size =  2;}
    else {size = 3;}

    return LayoutBuilder(
      builder: (context, constraints) {
        // double rowHeight = constraints.maxHeight;
        // double rowWidth = constraints.maxWidth;

        return Column(
          children: [
            
            Expanded(
              child: GridView.builder(
                  itemCount: _foundUsers.length,  
                  gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size),
                  itemBuilder: (_, int index) {
                    
                    //print("sl<AccountManager>().nextPageUrl : ${sl<AccountManager>().nextPageUrl}");
                    //print("${index} / ${_foundUsers.length}, $isLoading");
                    // if (index == _foundUsers.length) {
                    //   print("load more ...");
                    //   if (sl<ProductManager>().nextPageUrl == null) return const SizedBox(); 
                    //   isLoading = false;
                    //   return const Center(child: CircularProgressIndicator());
                      
                    // }

                    ProductEntity row = _foundUsers[index];

                    return Container(
                      decoration: BoxDecoration(),
                      height: height,
                      //padding: EdgeInsets.fromLTRB(0, 10,0, 10),
                      child: InkWell(
                        onTap: () => _handleTap(index, row.id!),
                        onLongPress: () {
                          if (!widget.isSelectionMode) {
                            setState(() {
                              widget.selectedList[index] = true;
                              widget.selectedProductid.add(row.id!);
                              
                            });
                            widget.onSelectionChange!(true);
                          }
                        },
                        child: GridTile(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              double rowHeight = constraints.maxHeight;
                              double rowWidth = constraints.maxWidth;
                              return 
                                  Container(
                                    
                                    padding: EdgeInsets.all(rowHeight*0.08),
                                    //height: rowHeight * 2,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: Colors.grey, width:0.25),
                                    ),
                                    child: Table(
                                      columnWidths: const <int, TableColumnWidth>{
                                        0: IntrinsicColumnWidth(),
                                      },
                                      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                                      children: <TableRow>[
                                        // 📸 تصویر محصول
                                        TableRow(
                                          children: <Widget>[
                                            TableCell(
                                              verticalAlignment: TableCellVerticalAlignment.top,
                                              child: SizedBox(
                                              height: rowHeight * 0.60,
                                              child: Stack(
                                                children: [
                                                  
                                                  Positioned.fill(
                                                    child: row.image != null && row.image!.isNotEmpty
                                                        ? Image.network("${config.baseUrl}/${row.image}", fit: BoxFit.cover)
                                                        : Image.asset("assets/imageholder.jpg", fit: BoxFit.cover),
                                                  ),
                                                  
                                                  if (widget.isSelectionMode)
                                                    Positioned(
                                                      top: 4,
                                                      right: 4,
                                                      child: Checkbox(
                                                        value: widget.selectedList[index],
                                                        onChanged: (bool? x) {
                                                          _toggle(index, row.id!);
                                                        },
                                                      ),
                                                    ),
                                                ],
                                            ),))
                                            
                                            
                                          ],
                                        ),
                                        
                                        
                                        TableRow(
                                          children: <Widget>[
                                            ConstrainedBox(
                                              constraints: BoxConstraints(
                                                maxWidth: rowWidth,
                                              ),
                                              child: Container(
                                                padding: EdgeInsets.all(rowWidth * 0.001),
                                                color: Colors.white,
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min, 
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    
                                                    Center(
                                                      child: Text(
                                                        row.name ?? '',
                                                        style: TextStyle(
                                                          fontSize: MediaQuery.of(context).size.width < 600 ? 10.0 : 12.0,
                                                          fontWeight: FontWeight.w800,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4),
                                                    Center(
                                                      child: Text(
                                                        "${row.price} تومان",
                                                        style: TextStyle(
                                                          fontSize: MediaQuery.of(context).size.width < 600 ? 8.0 : 10.0,
                                                          fontWeight: FontWeight.w600,
                                                          decoration: row.is_available == false
                                                              ? TextDecoration.lineThrough
                                                              : TextDecoration.none,
                                                          decorationColor: Colors.red,
                                                          decorationThickness: 2.0, 
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4),
                                                    Center(
                                                      child: Text(
                                                        row.is_available == true ? 'موجود' : 'ناموجود',
                                                        style: TextStyle(
                                                          color: row.is_available == true ? Colors.green[700] : Colors.red[700],
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: MediaQuery.of(context).size.width < 600 ? 8.0 : 10.0,
                                                        ),
                                                      ),
                                                    ),
                                                    
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      
                                      ],
                                    )
                                  
                                  );
                                  
                                
                            },
                          ),
                        ),
                      ),
                    );
                  }),
            ),
            
          ],
        );
      }
    );
  }
}
