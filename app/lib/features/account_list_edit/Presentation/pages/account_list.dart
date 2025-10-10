import 'dart:math';

import 'package:app/features/account_list_edit/Data/models/account.dart';
import 'package:app/features/account_list_edit/Domain/usecase/get_reference.dart';
import 'package:app/features/account_list_edit/Domain/usecase/add_account.dart';
import 'package:app/features/account_list_edit/Presentation/bloc/account/local/bloc/account_bloc.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/features/account_list_edit/Domain/entities/account.dart';
import 'package:intl/intl.dart';


// class CodeCheckForm extends StatefulWidget {
//   CodeCheckForm({
//     super.key,
//     required this.change_controller_text

//   });
//   final Function(String, String) change_controller_text;
//   @override
//   _CodeCheckFormState createState() => _CodeCheckFormState();
// }

// class _CodeCheckFormState extends State<CodeCheckForm> {
//   final TextEditingController _codeController = TextEditingController();
//   String? _errorMessage;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();  
    
//   }
  
//   Future<void> get_name(String ref) async {

//     setState(() {
//       _isLoading = true;
//     });

//     String? reference_name;
   
//     reference_name = await sl<GetReferencetUseCase>().call(params: ref);
//     setState(() {
//       _isLoading = false;
//       widget.change_controller_text(_codeController.text, reference_name!);
//       _codeController.text = reference_name;
//       _errorMessage = null;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {

//     return Container(
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: <Widget>[
//             TextField(
//                 controller: _codeController,
//                 decoration: const InputDecoration(labelText: 'کد معرف را وارد کنید'),
//               ),
//             const SizedBox(height: 10),  
//             ElevatedButton(
//               onPressed: _isLoading ? null : () => get_name(_codeController.text),
//               child: _isLoading
//                   ? CircularProgressIndicator(
//                       color: Colors.white,
//                     )
//                   : const Text('بررسی کد'),
//             ),
//             const SizedBox(height: 10),
//             if (_errorMessage != null)
//               Text(
//                 _errorMessage!,
//                 style: const TextStyle(color: Colors.red),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }


class AccountListWidget extends StatefulWidget {
  const AccountListWidget({super.key});

  @override
  State<AccountListWidget> createState() => _AccountListWidgetState();
}

class _AccountListWidgetState extends State<AccountListWidget> {

  Key _widgetKey = UniqueKey();  // Define a key

  void _rebuildCompletely() {
    setState(() {
      _widgetKey = UniqueKey();  // Change the key to force a rebuild
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return BlocProvider<AccountBloc>.value(
    value: sl<AccountBloc>()..add(const GetAccounts("")),
      child:
      Container(
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      margin: EdgeInsets.fromLTRB(screenWidth*0.05, screenHeight*0.05, screenWidth*0.05, screenHeight*0.05),
      
      child: ListTileSelectExample(onRebuildParent: _rebuildCompletely,)));
  }
}



class ListTileSelectExample extends StatefulWidget {
  const ListTileSelectExample({super.key, required this.onRebuildParent});
  final VoidCallback onRebuildParent;

  @override
  ListTileSelectExampleState createState() => ListTileSelectExampleState();
}

class ListTileSelectExampleState extends State<ListTileSelectExample> {
  late List<AccountEntitiy> rows;
  bool isSelectionMode = false;
  late int listLength ;
  late List<bool> _selected = [];
  late List<int> _selectedaccounttid = [];
  bool _selectAll = false;
  Key key = UniqueKey();

  void rebuildWidget() {
    setState(() {
      key = UniqueKey();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    //sl<AccountBloc>().add(const GetAccounts());
  }

  @override
  void initState() {
    super.initState();   
  }

  void _runFilter(String enteredKeyword) {
    if (enteredKeyword == "" || enteredKeyword.isEmpty) {
      sl<AccountManager>().phoneNumber = "";
      sl<AccountBloc>().add(GetAccounts(enteredKeyword));
      // if the search field is empty or only contains white-space, we'll display all users
    } else {
      sl<AccountManager>().phoneNumber = enteredKeyword;
      sl<AccountBloc>().add(GetAccounts(enteredKeyword));
    }
    
  }

  void add_account() {
    TextEditingController nameController = TextEditingController();
    TextEditingController datejoinedController = TextEditingController();
    TextEditingController phonenumberController = TextEditingController();
    DateTime fullDateTime = DateTime.now();
    datejoinedController.text = DateFormat('yyyy-MM-dd HH:mm').format(fullDateTime);
    String? reference_code;
    String? reference_name;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('اضافه کردن کاربر'),
          content: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    image: const DecorationImage(
                      image: AssetImage('assets/imageholder.jpg'),
                    ),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      width: 0.1,
                      color: Colors.grey,
                    ),
                  ),
                ),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'نام و نام خانوادگی'),
                ),
                TextField(
                  controller: datejoinedController,
                  decoration: const InputDecoration(
                    labelText: 'تاریخ عضویت',
                  ),
                  readOnly: true,
                  
                ),
                TextField(
                  controller: phonenumberController,
                  decoration: const InputDecoration(labelText: 'شماره تماس'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  
                // CodeCheckForm(change_controller_text: (String code, String name) => {setState(() {
                //   reference_code = code;
                //   reference_name = name;
                // })},
                // )

            ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('لغو'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('ذخیره'),
              onPressed: () async {
                

                AccountEntitiy newacc = AccountEntitiy(
                  id:null,
                  name: nameController.text, 
                  date_joined: datejoinedController.text, 
                  phone_number: phonenumberController.text, 
                  score: 0, 
                  reference_code: reference_code ?? '',
                  reference_name: reference_name ?? '',
                  is_deleted: false,
                  is_updated: true,
                );


                await sl<AddAccountUseCase>().call(params: newacc);
                sl<AccountBloc>().add(SaveAccounts(newacc));
                setState(() {
                  _selected.add(false);  
                });
                
                Navigator.of(context).pop();
                
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteAccounts() async {
     showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('حذف کردن محصول'),
            content: const Text('آیا حذف محصولات انتخاب شده اطمینان دارید؟'),
            actions: <Widget>[
            TextButton(
              child: const Text('لغو'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('ذخیره'),
              onPressed: () async {
                for (var i in _selectedaccounttid){
                  print(i);
                  // sl<DeleteLocalAccountUseCase>().call(params: i);
                  sl<AccountBloc>().add(DeleteAccounts(i));
                }
                setState(() {
                  Navigator.of(context).pop();
                  _selected.removeLast();  
                });
                
                isSelectionMode = false;
                //widget.onRebuildParent();
              },
            ),
          ]
        );
        }
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.of(context).size.height*0.1,
        backgroundColor: Colors.white,
        title: const Text(
          'لیست کاربران',
        ),
        leading: 
          isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    print("clear aLL of element");
                    _selectedaccounttid.clear();
                    isSelectionMode = false;
                  });
                },
              )
            : Icon(Icons.list),
        actions: <Widget>[
          IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                add_account();
              },
            ),

          if (isSelectionMode)
            IconButton(icon: const Icon(Icons.delete), color: Colors.red,
             onPressed: () async { 
              print("account id : ${_selectedaccounttid}");
              await deleteAccounts();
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
                      _selectedaccounttid.clear();
                      for (int i = 0; i < listLength; i++) {
                        _selectedaccounttid.add(rows[i].id!);
                      }
                      print("account id : ${_selectedaccounttid}");
                    }
                    else{
                      print("clear aLL of element");
                      _selectedaccounttid.clear();
                    }
                  });
                }),
        ],
      ),
      body:_buildbody()
    );
  }
  
  _buildbody() {
    
    return 
      Column(
        children: [
          Center(
              child: Container(
                //width: 300, // Fixed width for the entire container
                height: MediaQuery.of(context).size.height * 0.15,
                //margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 0),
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
                          labelText: "نام کاربر",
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
            child:BlocListener<AccountBloc, AccountState>(
            listener: (context, state) {
              if (state is AccountsDone) {
                print("bloc listener ... ");
                
              }
            },
            child:BlocBuilder<AccountBloc,AccountState>(
            builder : (_, state){
              print("the state is rebuilding widget! ");
              if (state is AccountsLoading){
                print("bloc builder account loading... ");
                return const Center(child: CircularProgressIndicator());
              }
              else if (state is AccountsDone) {
                print("bloc builder account done... ");
                rows = state.accounts!;
                listLength = state.accounts!.length;

                // Only initialize _selected if it's empty
                if (_selected.isEmpty) {
                  _selected = List<bool>.generate(listLength, (_) => _selectAll);
                }
                
                
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    ),
                  child: ListBuilder(
                      key: key,
                      selectedAccountid: _selectedaccounttid,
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
              return const SizedBox();
            },
          ))
          )
        ],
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
    required this.selectedAccountid
  });
  final Key key;
  late List<int> selectedAccountid;
  final List<AccountEntitiy> rows;
  late bool isSelectionMode;
  final List<bool> selectedList;
  final ValueChanged<bool>? onSelectionChange;

  @override
  State<ListBuilder> createState() => _ListBuilderState();
}

class _ListBuilderState extends State<ListBuilder> {
  late ScrollController _scrollController;
  bool isLoading = false;

  void _toggle(int index, int id) {
    if (widget.isSelectionMode) {
      setState(() {
        widget.selectedList[index] = !widget.selectedList[index];
        if (widget.selectedAccountid.contains(id)) {
            widget.selectedAccountid.remove(id);
          }
          else{
            widget.selectedAccountid.add(id);
          }
      });
    }
  }

  
  

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!isLoading && sl<AccountManager>().nextPageUrl != null) {
        isLoading = true;
        sl<AccountBloc>().add(LoadMoreAccounts(_foundUsers, sl<AccountManager>().nextPageUrl!, sl<AccountManager>().phoneNumber??""));
      }
    }
  }

  List<AccountEntitiy> _foundUsers = [];

  @override
  initState() {
    _scrollController = ScrollController()..addListener(_onScroll);
    _foundUsers = widget.rows;
    super.initState();
  }

  // This function is called whenever the text field changes
  

  void _showDetailsDialog(BuildContext context, AccountEntitiy row) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        TextEditingController titleController = TextEditingController(text: row.name);
        TextEditingController phonenumberController = TextEditingController(text: row.phone_number);
        TextEditingController referenceController = TextEditingController(text: row.reference_name);
        TextEditingController scoreController = TextEditingController(text: row.score.toString());
        

        return AlertDialog(
          title: Text('ویرایش کاربر'),
          content: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(labelText: 'نام'),
                ),
                TextField(
                  controller: phonenumberController,
                  decoration: InputDecoration(labelText: 'شماره تلفن'),
                ),
                TextField(
                  controller: scoreController,
                  decoration: InputDecoration(labelText: 'امتیاز'),
                ),
                TextField(
                  controller: referenceController,
                  decoration: InputDecoration(labelText: 'معرف'),
                ),
                // CodeCheckForm(change_controller_text: (String code, String name) => {setState(() {
                //   reference_code = code;
                //   reference_name = name;
                // })}),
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
                setState(() {
                  row.name = titleController.text;
                  row.phone_number = phonenumberController.text;
                  row.score = double.parse(scoreController.text);
                  // if (reference_code != null) {
                  //   row.reference_code = reference_code;
                  //   print("new : reference_code =  $reference_code");
                  // }
                });
                sl<AccountBloc>().add(UpdateAccounts(row));
                
                
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _handleTap(int index, int id) {
    if (widget.isSelectionMode) {
      _toggle(index, id);
    } else {
      _showDetailsDialog(context, widget.rows[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double rowHeight = constraints.maxHeight;
        double rowWidth = constraints.maxWidth;
        return Column(
          children: [
            // Header Row
            Container(
              height: rowHeight*0.12,
              color: Colors.grey[300],
              child: ListTile(
                title: Row(
                  children: <Widget>[
                    SizedBox(width: rowWidth*0.1,child: const Text('تصویر')),
                    SizedBox(width: rowWidth*0.2,child: const Text('نام ')),
                    SizedBox(width: rowWidth*0.2,child: const Text('شماره تماس')),
                    SizedBox(width: rowWidth*0.1,child: const Text('امتیاز')),
                    //SizedBox(width: rowWidth*0.2,child: const Text('معرف')),
                    SizedBox(width: rowWidth*0.2,child: const Text('کد کاربر')),
                  ],
                ),
              ),
            ),
            // ListView inside Expanded to handle scrolling
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount:_foundUsers.length + (isLoading ? 1 : 0),
                itemBuilder: (_, int index) {
                  //print("sl<AccountManager>().nextPageUrl : ${sl<AccountManager>().nextPageUrl}");
                  //print("${index} / ${_foundUsers.length}, $isLoading");
                  if (index == _foundUsers.length) {
                    print("load more ...");
                    if (sl<AccountManager>().nextPageUrl == null) return const SizedBox(); 
                    isLoading = false;
                    return const Center(child: CircularProgressIndicator());
                    
                  }

                  AccountEntitiy row = _foundUsers[index];
                  return ListTile(
                    onTap: () => _handleTap(index, row.id!),
                    onLongPress: () {
                      if (!widget.isSelectionMode) {
                        widget.isSelectionMode = true;
                      }
                      setState(() {
                        widget.selectedList[index] = true;
                        widget.selectedAccountid.add(row.id!);
                      });
                      widget.onSelectionChange!(true);
                      print("Selection Mode: ${widget.isSelectionMode}");
                      print("Selected List: ${widget.selectedList}");
                    },
                    trailing: widget.isSelectionMode
                        ? Checkbox(
                            value: widget.selectedList[index],
                            onChanged: (bool? x) => {_toggle(index, row.id!), print("Selection Mode: ${widget.isSelectionMode}")}
                          )
                        : const SizedBox.shrink(),
                    title: Row(
                      children: <Widget>[
                        Container(
                          width: rowWidth*0.075,
                          height: rowHeight*0.1,
                          decoration: BoxDecoration(
                            image: const DecorationImage(
                              image: AssetImage('assets/imageholder.jpg'), 
                              fit: BoxFit.fitHeight,
                            ),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              width: 0.01,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        SizedBox(width: rowWidth*0.025),
                        SizedBox(width: rowWidth*0.2 ,child: Text(row.name!)),
                        SizedBox(width: rowWidth*0.2 ,child: Text(row.phone_number!)),
                        SizedBox(width: rowWidth*0.1 ,child: Text(row.score.toString())),
                        //Container(width: rowWidth*0.2 ,child: Text(row.reference_name!)),
                        SizedBox(width: rowWidth*0.2 ,child: Text(row.discount_code!)),
                      ],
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

