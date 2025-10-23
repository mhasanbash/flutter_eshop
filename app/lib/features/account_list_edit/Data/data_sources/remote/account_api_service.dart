import 'dart:convert';

import 'package:app/core/constants/constants.dart';
import 'package:app/features/account_list_edit/Data/models/account.dart';
import 'package:app/features/account_list_edit/Data/models/chat.dart';
import 'package:app/injection_container.dart';
import 'package:dio/dio.dart';
import 'package:app/functions/token_function.dart';

String baseURL = sl<ConfigService>().baseUrl;

class AccountApiService {
  
  String? accessToken;
  final Dio api;

  AccountApiService(this.api);

  Future<void> addTokenToRequest() async {
    accessToken = await getAccessToken();

    api.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add the access token to the request header
          if (!options.path.contains('http')) {
            options.path = '$baseURL${options.path}';
          }
          options.headers['Authorization'] = 'JWT $accessToken';
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            // If a 401 response is received, refresh the access token
            
            await refreshToken();
            accessToken = await getAccessToken();
            print('new access token : $accessToken');
            // Update the request header with the new access token
            e.requestOptions.headers['Authorization'] = 'JWT $accessToken';

            // Repeat the request with the updated header
            return handler.resolve(await api.fetch(e.requestOptions));
          }
          return handler.next(e);
        },
      ),
    );
  }


  Future<bool> refreshToken() async {
    final refreshToken = await getRefreshToken();
    final response = await api
        .post('/auth/jwt/refresh/', data: {'refresh': refreshToken});

    if (response.statusCode == 200) {
      print('new access token ${response.data.toString()}');
      var data = jsonDecode(response.data);
      await saveAccessToken(data['access'].toString());
      return true;
    } else {
      // refresh token is wrong
      accessToken = null;
      //go to login
      return false;
    }
  }


  Future<List<AccountModel>> fetchAccounts(List<String> params) async {
    await addTokenToRequest();
    
    try {
      
      final response;
      
      if(params[1] == ""){
        response = await api.get('/account/acc_list/', queryParameters: {'search': params[0]});
      }
      else{
        //response = await api.get('/account/acc_list/', queryParameters: {'search': params[0], 'page':params[1]});
        String finalUrl = "/account/acc_list/?${Uri.parse(params[1]).query}";
        response = await api.get(finalUrl);
      }

      
      
      if (response.statusCode == 200) {

        final List<dynamic> data = response.data["results"];

        sl<AccountManager>().nextPageUrl = response.data["next"];

        print("data success fully get it from /account/acc_list/");
        return (data.map((json) => AccountModel.fromJson(json)).toList());
      } else {
        throw Exception('Failed to load accounts');
      }
    } catch (e) {
      print('Error fetching accounts: $e');
      rethrow;
    }
  }


  Future<void> addAccountsRequest(AccountModel acc) async {
    await addTokenToRequest();
    try {
      final response = await api.post('/account/acc_create/', data: {'name': acc.name, 'date_joined' : acc.date_joined , 'reference_code': acc.reference_code ,'phone_number': acc.phone_number, 'score':acc.score.toString()});

      if (response.statusCode == 201) {
      print(response.data.toString());
      } else {
        print("faild to update server in /account/acc_update/");
      }
    } catch (e) {
      print('Error fetching accounts: $e');
    }
  }


  Future<String> getRefrenceNameRequest(String code) async {

    await addTokenToRequest();
    try {
      
      final response = await api.get('/account/acc_detail/$code');

      
      if (response.statusCode == 200) {
        print("data success fully get it from /account/last_update/");
        final data = response.data['name']; 
        return data.toString();

      } else {
        throw Exception('Failed to load accounts from /account/last_update/');
      }
    } catch (e) {
      print('Error fetching accounts: $e');
      return "faild";
    }
  }


  Future<void> updateAccountsRequest(AccountModel acc) async {
    
    await addTokenToRequest();
    //print("name: ${acc.name} - phone_number:${acc.phone_number} - score:${acc.score} - reference_code:${acc.reference_code}");
    try {
      final response = await api.put('/account/acc_update/${acc.id}', data: {'name': acc.name, 'phone_number': acc.phone_number, 'score':acc.score.toString(), 'reference_code': acc.reference_code});

      if (response.statusCode == 200) {
      print(response.data.toString());
      } else {
        print("faild to update server in /account/acc_update/");
      }
    } catch (e) {
      print('Error fetching accounts: $e');
    }
  }


  Future<void> deleteAccountsRequest(int id) async {
    await addTokenToRequest();
    try {
      final response = await api.post('/account/acc_delete/', data: {'id': id});

      if (response.statusCode == 201) {
      print(response.data.toString());
      } else {
        print("faild to update server in /account/acc_update/");
      }
    } catch (e) {
      print('Error fetching accounts: $e');
    }
  }

  
  Future<AccountModel?> getaAccountRequest(String phoneNumber) async {
    await addTokenToRequest();
    
    try {
      
      final response = await api.get('/account/acc_detail_phonenumber/$phoneNumber/',options: Options(
        validateStatus: (status) {
          return status != null && status >= 200 && status <= 404;
        },
      ),);

      
      if (response.statusCode == 200) {
        final data = response.data;
        print(data[0]);
        print("data success fully get it from /account/acc_detail_phonenumber/$phoneNumber/");
        return AccountModel.fromJson(data[0]);
      } 
      else if (response.statusCode == 404) {
        return null;
      }
      else {
        throw Exception('Failed to load accounts');
      }
    } catch (e) {
      print('Error fetching accounts: $e');
      rethrow;
    }
  }

  Future<List<ChatModel>?> getChatsRequest() async {
    await addTokenToRequest();
    
    try {
      
      final response = await api.get('/chat/chat_list/',options: Options(
        validateStatus: (status) {
          return status != null && status >= 200 && status <= 404;
        },
      ),);

      
      if (response.statusCode == 200) {
        final data = response.data;
        print(data);
        print("data success fully get it from /chat/chat_list/");
        if (data is List) {
          final chats = data
              .map((item) => ChatModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();

          return chats;
        } else {
          print("⚠️ Unexpected data format: $data");
          return [];
        }
      } 
      else if (response.statusCode == 404) {
        return null;
      }
      else {
        throw Exception('Failed to load chats');
      }
    } catch (e) {
      print('Error fetching chats: $e');
      rethrow;
    }
  }

  Future<List<MessageModel>?> getMessagesRequest(int user_id) async {
    await addTokenToRequest();
    
    try {
      
      final response = await api.get('/chat/msg_list_user/$user_id',options: Options(
        validateStatus: (status) {
          return status != null && status >= 200 && status <= 404;
        },
      ),);

      
      if (response.statusCode == 200) {
        final data = response.data;
        print(data);
        print("data success fully get it from /chat/msg_list_user/$user_id");
        if (data is List) {
          final chats = data
              .map((item) => MessageModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();

          return chats;
        } else {
          print("⚠️ Unexpected data format: $data");
          return [];
        }
      } 
      else if (response.statusCode == 404) {
        return null;
      }
      else {
        throw Exception('Failed to load msgs');
      }
    } catch (e) {
      print('Error fetching msgs: $e');
      rethrow;
    }
  }

}



 
