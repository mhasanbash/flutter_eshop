import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/product.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:carousel_slider/carousel_controller.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:carousel_slider/carousel_options.dart';

import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

import 'package:app/functions/token_function.dart';
 
Future<File?> _pickImage() async {
  File? _image;
  try{
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _image = File(pickedFile.path);
      print(pickedFile.path);
      
    }
  } 
  catch(e) {
    print((e));
  }
  return _image;
  }

Future<Uint8List?> _fetchProducts() async {
  Uint8List? res;
  try {
    while(true){
      String domain = await getDomain();
      var response = await sendRequestWithToken('$domain/store/products/');
      if (response.statusCode == 200) {
        //map data to grid or listtile card
        print('Products: ${utf8.decode(response.bodyBytes)}');
        res = response.bodyBytes;
        break;
      } 
      else {
        if (refreshTokenAndRetry() == -1)
        {
          //Navigator.pushReplacementNamed(context, '/');
          break;
        }
      }
    }
  }
  catch(e) {
    print("Error while fetching data: $e");
  }
  return res;
}

Future<void> sendProductInfo(ProductRow product, String url) async {
    while(true)
    {
      print(product.slug);
      String domain = await getDomain();
      String accessToken = (await getAccessToken())!;
      var response = await http.put(
        Uri.parse('$domain/store/products/' + url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'JWT $accessToken',
        },
        body: jsonEncode({
          'subject': product.name,
          'description': product.description,
          
          'price': product.price.toString(),
          'discount': product.takhfif.toString(),
          'category': product.category
        }),
      );

      if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          print('result has been successfully recived: ${data}');
          break;
        } 
        else {
          if (refreshTokenAndRetry() == -1)
          {
            break;
          }
        }
    }
  }

Future<void> addProductRequest(ProductRow product, File image) async {
 
    while(true)
    {
      String domain = await getDomain();
      String accessToken = (await getAccessToken())!;
      final uri = Uri.parse('$domain/store/products/create');
      var request = http.MultipartRequest('POST', uri)
        ..fields['subject'] = product.name
        ..fields['slug'] = product.slug
        ..fields['description'] = product.description
        ..fields['status'] = product.status
        ..fields['price'] = product.price.toString()
        ..fields['Discount'] = product.takhfif.toString();

      // Add each category ID as a separate field
      for (var categoryId in product.category) {
        request.fields['category'] = categoryId.toString();
      }

      request.files.add(await http.MultipartFile.fromPath(
        'image',
        image.path,
        contentType: MediaType('image', 'jpeg'),
      ));

      request.headers['Authorization'] = 'JWT $accessToken';

      var response = await request.send();
      if (response.statusCode == 201) {
        print('product uploaded successfully.');
        break;
      } 
      else {
        if (refreshTokenAndRetry() == -1)
        {
          break;
        }
        print('Failed to uplod . Status code: ${response}');
      }
    }

}

Future<Uint8List?> _fetchCategories() async {
  Uint8List? res;
  try {
    while(true){
      String domain = await getDomain();
      var response = await sendRequestWithToken('$domain/store/category/');
      if (response.statusCode == 200) {
        //map data to grid or listtile card
        print('Products: ${utf8.decode(response.bodyBytes)}');
        res = response.bodyBytes;
        break;
      } 
      else {
        if (refreshTokenAndRetry() == -1)
        {
          //Navigator.pushReplacementNamed(context, '/');
          break;
        }
      }
    }
  }
  catch(e) {
    print("Error while fetching data: $e");
  }
  return res;
}

Future<void> _deleteproducts(List<int> productsidlist) async {
  try {
    while(true)
    {
      String domain = await getDomain();
      String accessToken = (await getAccessToken())!;
      final uri = Uri.parse('$domain/store/products/delete');
      var request = http.MultipartRequest('POST', uri);

      // Add each category ID as a separate field
      var ids = productsidlist.map((id) => id.toString()).toList();
      request.fields['ids'] = ids.join(',');
      // Print the joined IDs for debugging
      print(ids.join(','));

      request.headers['Authorization'] = 'JWT $accessToken';

      var response = await request.send();
      if (response.statusCode == 200) {
        print('product delete successfully.');
        break;
      } 
      else if (response.statusCode == 404){
        print('product not found!');
        break;
      }
      else {
        if (refreshTokenAndRetry() == -1)
        {
          break;
        }
        print('Failed to delete . Status code: ${response.statusCode}');
      }
    }
  }
  catch(e) {
    print("Error while deleting data: $e");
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      margin: EdgeInsets.fromLTRB(screenWidth*0.05, screenHeight*0.05, screenWidth*0.05, screenHeight*0.05),
      
      child: ListTileSelectExample(),);
  }
}


class StackImage extends StatefulWidget {

  const StackImage({
    super.key,
    required this.screenHeight,
    required this.screenWidth,
    required this.images,
    required this.delete,
    required this.add
  });

  final double screenHeight;
  final double screenWidth;
  final List<ProductImage> images;
  final Future<bool> Function(int) delete;
  final Future<bool> Function() add;

  @override
  State<StackImage> createState() => _StackImageState();
}

class _StackImageState extends State<StackImage> {
  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Stack(
        children: [
          Image.asset("assets/imageholder.jpg",width: widget.screenWidth*0.25, height: widget.screenHeight*0.5),
          Positioned(
            bottom: 10,
            right: 10,
            child: IconButton(
              icon: Icon(Icons.add, color: Colors.blue),
              onPressed: () async {
                
                bool success = await widget.add();
                if (success) {
                setState(() {
                    print("image successfuly uploded");
                  });}
              },
            ),
          ),
        ],
      );
    }
    else {
      return CarouselSlider.builder(
        itemCount: widget.images.length,
        options: CarouselOptions(
          height: widget.screenHeight * 0.5,
          aspectRatio: 16 / 9,
          enlargeCenterPage: true,
          //enableInfiniteScroll: true,
        ),
        
        itemBuilder: (BuildContext context, int index, int realIndex) {
          final image = widget.images[index];
          return Stack(
            children: [
              Image.network(
                image.imageurl,
                fit: BoxFit.cover,
                width: widget.screenWidth * 0.8,
              ),
              Positioned(
                bottom: 10,
                right: 60,
                child: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    bool success = await widget.delete(image.id);
                    
                    if (success) {
                    setState(() {
                        widget.images.removeAt(index);
                      });}
                  },
                ),
              ),
              Positioned(
                bottom: 10,
                right: 10,
                child: IconButton(
                  icon: Icon(Icons.add, color: Colors.blue),
                  onPressed: () async {
                    
                    bool success = await widget.add();
                    if (success) {
                    setState(() {
                        print("image successfuly uploded");
                      });}
                  },
                ),
              ),
            ],
          );
        },
      );
    }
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
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(icon: const Icon(Icons.image), onPressed: () async {imageFile = (await _pickImage())!;await widget.sendImage(imageFile!); setState(() {
          
        });}, ),
        ((imageFile) != null ?  Image.file(imageFile!, width: 100, height: 100) : Text("غکسی بارگزاری نشده!")),
      ],
    );
  }
}


class CategorySelector extends StatefulWidget {
  const CategorySelector({super.key, required this.getcategory});

  final Function(int) getcategory;

  @override
  _CategorySelectorState createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  late List<ProductCategory> categories = [ProductCategory(id: 1, name: 'Electronics')];
  

  Future<void> initialize() async {
    final res = (await _fetchCategories())!;
    final parsed = json.decode(utf8.decode(res)).cast<Map<String, dynamic>>();
    categories = parsed.map<ProductCategory>((json) => ProductCategory.fromJson(json)).toList();
    setState(() {
      
      
    });
    
  }
  
  @override
  void initState() {
    super.initState();
    initialize();
  }

  ProductCategory? selectedCategory;
  ProductCategory? selectedSubCategory;

  @override
  Widget build(BuildContext context) {
    return
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DropdownButton<ProductCategory>(
              hint: Text('Select Category'),
              value: selectedCategory,
              onChanged: (ProductCategory? newCategory) {
                setState(() {
                  selectedCategory = newCategory;
                  selectedSubCategory = null; 
                });
              },
              items: categories
                  .where((category) => category.parentId == null)
                  .map<DropdownMenuItem<ProductCategory>>((ProductCategory category) {
                return DropdownMenuItem<ProductCategory>(
                  value: category,
                  child: Text(category.name),
                );
              }).toList(),
            ),
            if (selectedCategory != null)
              DropdownButton<ProductCategory>(
                hint: Text('Select Subcategory'),
                value: selectedSubCategory,
                onChanged: (ProductCategory? newSubCategory) {
                  setState(() {
                    selectedSubCategory = newSubCategory;
                    widget.getcategory(selectedSubCategory!.id);
                  });
                },
                items: categories
                    .where((category) => category.parentId == selectedCategory!.id)
                    .map<DropdownMenuItem<ProductCategory>>((ProductCategory subCategory) {
                  return DropdownMenuItem<ProductCategory>(
                    value: subCategory,
                    child: Text(subCategory.name),
                  );
                }).toList(),
              ),
            SizedBox(height: 20),
            Text(
              selectedSubCategory != null
                  ? 'دسته بندی انتخاب شده: ${selectedSubCategory!.name}'
                  : 'هیچ دسته بندی انتخاب نشده است!',
            ),
          ],
        ),
      );
  }
}


class ListTileSelectExample extends StatefulWidget {
  const ListTileSelectExample({super.key});

  @override
  ListTileSelectExampleState createState() => ListTileSelectExampleState();
}

class ListTileSelectExampleState extends State<ListTileSelectExample> {
  late List<ProductRow> rows= [ProductRow(name: "lebas", price: 20.0, takhfif: 5.0, count:1, category: []), ProductRow(name: "lebas2", price: 24.0, takhfif: 3.0, count:1, category: []), ProductRow(name: "lebas3", price: 31.0, takhfif: 6.2, count:1, category: [])];
 
  bool isSelectionMode = false;
  late int listLength = rows.length;
  late List<bool> _selected;
  late List<int> _selectedproductid = [];
  bool _selectAll = false;
  bool _isLoading = true;
  

  void add_product(){
    const _chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    Random _rnd = Random();
    String getRandomString(int length) => String.fromCharCodes(Iterable.generate(
        length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

    showDialog(
      context: context,
      builder: (BuildContext context) {
        TextEditingController nameController = TextEditingController();
        TextEditingController descriptionController = TextEditingController();
        TextEditingController priceController = TextEditingController();
        TextEditingController takhfifController = TextEditingController();
        TextEditingController countController = TextEditingController();
        int? categoryId;
        File? image;

        return AlertDialog(
          title: const Text('اضافه کردن محصول'),
          content: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                SingleImage(sendImage: (imageFile) => image= imageFile,),
                CategorySelector(getcategory: (id) => categoryId = id,),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: 'نام محصول'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(labelText: 'توضیحات محصول'),
                ),
                TextField(
                  controller: priceController,
                  decoration: InputDecoration(labelText: 'قیمت محصول'),
                ),
                TextField(
                  controller: takhfifController,
                  decoration: InputDecoration(labelText: 'تخفیف'),
                ),
                TextField(
                  controller: countController,
                  decoration: InputDecoration(labelText: 'تعداد'),
                ),
              ],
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
                
                ProductRow newproduct = ProductRow(name: nameController.text, description: descriptionController.text, price: double.parse(priceController.text), takhfif: double.parse(takhfifController.text),count: int.parse(countController.text), category: [categoryId], status: 'p', slug: getRandomString(10));
                //await sendProductInfo(newproduct ,"create");
                await addProductRequest(newproduct, image!);
                setState(() {
                  Navigator.of(context).pop();
                });
                initializeSelection();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    initializeSelection();
  }

  Future<void> initializeSelection() async {
    final res = (await _fetchProducts())!;
    final parsed = json.decode(utf8.decode(res)).cast<Map<String, dynamic>>();
    List<ProductRow> products = parsed.map<ProductRow>((json) => ProductRow.fromJson(json)).toList();
    
    setState(() {
      rows = products;
      _isLoading = false;
    });
    _selected = List<bool>.generate(listLength, (_) => false);
  }

  Future<void> deleteProducts() async {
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
                await _deleteproducts(_selectedproductid);
                setState(() {
                  Navigator.of(context).pop();
                });
                initializeSelection();
              },
            ),
          ]
        );
        }
      );
  }

  @override
  void dispose() {
    _selected.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double iconsize = MediaQuery.of(context).size.height*0.035;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height*0.1,
        backgroundColor: Colors.white,
        title: Padding( 
          child: Text(
          'لیست محصولات',
          ), 
          padding: EdgeInsets.all( MediaQuery.of(context).size.height*0.01),),
        leading: Padding(padding: EdgeInsets.fromLTRB(0,0,MediaQuery.of(context).size.height*0.025,0) ,
          child: isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    print("clear aLL of element");
                    _selectedproductid.clear();
                    isSelectionMode = false;
                  });
                  initializeSelection();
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
            ),),

          if (isSelectionMode)
            IconButton(icon: Icon(Icons.delete, size: iconsize,), color: Colors.red,
             onPressed: () { 
              print("productid : ${_selectedproductid}");
              deleteProducts();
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
                        _selectedproductid.add(rows[i].id);
                      }
                      print("productid : ${_selectedproductid}");
                    }
                    else{
                      print("clear aLL of element");
                      _selectedproductid.clear();
                    }
                  });
                }),)
        ],
      ),
      body:Container(
        decoration: BoxDecoration(color: Colors.white),

        child: _isLoading
          ?Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                color: Colors.white,
                ),
              child: GridBuilder(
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
            
      ));
  }
}


class GridBuilder extends StatefulWidget {
  GridBuilder({
    super.key,
    required this.selectedList,
    required this.isSelectionMode,
    required this.onSelectionChange,
    required this.rows,
    required this.selectedProductid
  });

  late List<int> selectedProductid;
  late List<ProductRow> rows;
  final bool isSelectionMode;
  final ValueChanged<bool>? onSelectionChange;
  final List<bool> selectedList;

  @override
  GridBuilderState createState() => GridBuilderState();
}

class GridBuilderState extends State<GridBuilder> {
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
  
  Future<bool> _deleteimagebyid(int id) async {
    print("in delete function!");
    bool success = false;

    // Wait for user interaction with the dialog
    bool? userConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('حذف عکس'),
          content: Text("آیا می‌خواهید عکس حذف شود؟"),
          actions: <Widget>[
            TextButton(
              child: Text('لغو'),
              onPressed: () {
                Navigator.of(context).pop(false); // Return false if cancelled
              },
            ),
            TextButton(
              child: Text('ذخیره'),
              onPressed: () {
                Navigator.of(context).pop(true); // Return true if confirmed
              },
            ),
          ],
        );
      },
    );

    // Check if the user confirmed the delete action
    if (userConfirmed == true) {
      try {
        String domain = await getDomain();
        String accessToken = (await getAccessToken())!;
        var response = await http.post(
          Uri.parse('$domain/store/products/images/delete'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': 'JWT $accessToken',
          },
          body: jsonEncode(<String, String>{
            'image_id': id.toString(),
          }),
        );
        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          print('Image has been successfully deleted: $data');
          success = true;
        } else {
          print('Failed to delete image. Status code: ${response.statusCode}');
        }
      } catch (e) {
        print('Error deleting image: $e');
      }
    }
    return success;
  }

  Future<void> _getProductPictures(int id, List<ProductImage> images) async {
    while(true)
    {
      String accessToken = (await getAccessToken())!;
      String domain = await getDomain();
      var response = await http.post(
        Uri.parse('$domain/store/products/images/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'JWT $accessToken',
        },
        body: jsonEncode(<String, String>{
          'product_id': id.toString(),
        }),
      );

      if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          print('image has been successfully recived: ${data}');
          final parsed = json.decode(utf8.decode(response.bodyBytes)).cast<Map<String, dynamic>>();

          images.clear();
          images.addAll(parsed.map<ProductImage>((json) => ProductImage.fromJson(json)).toList());
          

          break;
        } 
        else {
          if (refreshTokenAndRetry() == -1)
          {
            Navigator.pushReplacementNamed(context, '/');
            break;
          }
        }
    }
  }

  Future<bool> _addProductImage(File image, int productId) async{
    bool success = false;
    while(true)
    {
      String accessToken = (await getAccessToken())!;
      String domain = await getDomain();
      final uri = Uri.parse('$domain/store/products/images/upload');
      var request = http.MultipartRequest('POST', uri)
        ..fields['product'] = productId.toString() // ارسال ID محصول
        ..fields['alt_text'] = 'Some alt text' // توضیحات تصویر
        ..files.add(await http.MultipartFile.fromPath(
          'image',
          image.path,
          contentType: MediaType('image', 'jpeg'),
        ))
        ..headers['Authorization'] = 'JWT $accessToken';

      var response = await request.send();
      if (response.statusCode == 201) {
        print('Image uploaded successfully.');
        success = true;
        break;
      } 
      else {
        if (refreshTokenAndRetry() == -1)
        {
          Navigator.pushReplacementNamed(context, '/');
          break;
        }
        print('Failed to upload image. Status code: ${response.statusCode}');
      }
    }

    return success;
  }

  Future<void> _showDetailsDialog(BuildContext context, ProductRow row) async {
    List<ProductImage> images = [];
    await _getProductPictures(row.id, images);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        

        double screenHeight = MediaQuery.of(context).size.height;
        double screenWidth = MediaQuery.of(context).size.width;

        TextEditingController titleController = TextEditingController(text: row.name);
        TextEditingController priceController = TextEditingController(text: (row.price).toString());
        TextEditingController discountController = TextEditingController(text: (row.takhfif).toString());
        TextEditingController descriptionController = TextEditingController(text: row.description);

        return AlertDialog(
          title: Text('مشخصات محصولات'),
          content: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                Container(
                  width: screenWidth*0.5,
                  height: screenHeight*0.5,
                  child: StackImage(screenHeight: screenHeight, screenWidth: screenWidth, images: images, 
                      delete: (id) async {
                        return await _deleteimagebyid(id);
                      }, 
                      add: () async {
                        File image = (await _pickImage())!;
                        bool state = await _addProductImage(image, row.id);
                        await _getProductPictures(row.id, images);
                        return state;
                      }
                    )
                ),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(labelText: 'نام محصول'),
                ),
                TextField(
                  controller: priceController,
                  decoration: InputDecoration(labelText: 'قیمت'),
                ),
                TextField(
                  controller: discountController,
                  decoration: InputDecoration(labelText: 'تخفیف'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(labelText: 'جزئیات'),
                  maxLines: null, 
                  minLines: 3, 
                  expands: false,
                ),
              ],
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
              onPressed: () async{
                ProductRow newproduct = ProductRow(name: titleController.text, description: descriptionController.text, category: row.category, price: double.parse(priceController.text) , takhfif: double.parse(discountController.text), slug: row.slug);
                await sendProductInfo(newproduct, "update/"+row.slug);

                final res = (await _fetchProducts())!;
                final parsed = json.decode(utf8.decode(res)).cast<Map<String, dynamic>>();
                List<ProductRow> products = parsed.map<ProductRow>((json) => ProductRow.fromJson(json)).toList();
                

                setState(() {
                  widget.rows = products;
                  print("end of sending product info");
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _handleTap(int index, int id) {
    if(widget.isSelectionMode){
      _toggle(index, id);
    }
    else{
      _showDetailsDialog(context, widget.rows[index]);
    }
  }

  List<ProductRow> _foundUsers = [];
  @override
  initState() {

    _foundUsers = widget.rows;
    super.initState();
  }

  // This function is called whenever the text field changes
  void _runFilter(String enteredKeyword) {
    List<ProductRow> results = [];
    if (enteredKeyword.isEmpty) {
      // if the search field is empty or only contains white-space, we'll display all users
      results = widget.rows;
    } else {
      results = widget.rows
          .where((row) =>
          row.name.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
        print(results);
      // we use the toLowerCase() method to make it case-insensitive
    }
    setState(() {
      _foundUsers = results;
    });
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
        double rowHeight = constraints.maxHeight;
        double rowWidth = constraints.maxWidth;

        return Column(
          children: [
            Center(
              child: Container(
                //width: 300, // Fixed width for the entire container
                height: rowHeight * 0.15,
                margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 0),
                decoration: BoxDecoration(
                  color: Colors.grey[300], // Rounded corners
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0), // Uniform padding
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 250, // Max width for the TextField
                      ),
                      child: TextField(
                        onChanged: (value) => _runFilter(value),
                        decoration: const InputDecoration(
                          labelText: "نام محصول یا دسته بندی",
                          suffixIcon: Icon(Icons.search),
                          contentPadding: EdgeInsets.symmetric(vertical: 8.0), // Padding inside the TextField
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                  itemCount: _foundUsers.length,  
                  gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size),
                  itemBuilder: (_, int index) {
                    ProductRow row = _foundUsers[index];
                    return Container(
                      decoration: BoxDecoration(),
                      height: height,
                      //padding: EdgeInsets.fromLTRB(0, 10,0, 10),
                      child: InkWell(
                        onTap: () => _handleTap(index, row.id),
                        onLongPress: () {
                          if (!widget.isSelectionMode) {
                            setState(() {
                              widget.selectedList[index] = true;
                              widget.selectedProductid.add(row.id);
                              
                            });
                            widget.onSelectionChange!(true);
                          }
                        },
                        child: GridTile(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              double rowHeight = constraints.maxHeight;
                              double rowWidth = constraints.maxWidth;
                              return Container(
                                
                                padding: EdgeInsets.all(rowHeight*0.08),
                                //height: rowHeight * 2,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey, width:0.25),
                                ),
                                child: Table(
                                  //border: TableBorder.symmetric(inside: BorderSide(width: 0.05, color: Colors.grey)),
                                  columnWidths: const <int, TableColumnWidth>{
                                    0: IntrinsicColumnWidth(),
                                  },
                                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                                  children: <TableRow>[
                                    TableRow(
                                      children: <Widget>[
                                        TableCell(
                                          verticalAlignment: TableCellVerticalAlignment.top,
                                          child: Container(
                                            height: rowHeight * 0.60,
                                            child: Image.network(row.image), 
                                          ),
                                        ),
                                      ],
                                    ),
                                    TableRow(
                                      children: <Widget>[
                                         ConstrainedBox(
                                          constraints: BoxConstraints(maxWidth: rowWidth, maxHeight: rowHeight), 
                                          child: Container(
                                            padding: EdgeInsets.fromLTRB(0, rowHeight*0.05, 0, rowHeight*0.03),
                                            height: rowHeight * 0.20,
                                            color: Colors.white,
                                            child: Column(
                                              children: [
                                                Text(
                                                  row.name,
                                                  style: TextStyle(
                                                    fontSize: MediaQuery.of(context).size.width < 800 ? 10.0 : 14.0, // تنظیم اندازه متن بر اساس عرض صفحه
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                                Text(
                                                  '${row.price} تومان',
                                                  style: TextStyle(
                                                    fontSize: MediaQuery.of(context).size.width < 800 ? 10.0 : 14.0, 
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                                if (widget.isSelectionMode)
                                                  Checkbox(
                                                    onChanged: (bool? x) { 
                                                      _toggle(index, row.id);
                                                      },
                                                    value: widget.selectedList[index],
                                                  )
                                              ],
                                            ),
                                          ),
                                        ),
                                        
                                      ],
                                    ),
                                  ],
                                ),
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


