import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<String?> getAccessToken() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return (prefs.getString('accessToken'));
  }
  catch (e) {
    print("Error while getting access token: $e");
    return ("");
  }
}

Future<void> saveAccessToken(String token) async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', token);
  }
  catch (e) {
    print("Error while saving access token: $e");
  }
}

Future<String?> getRefreshToken() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return (prefs.getString('refreshToken'));
  }
  catch (e) {
    print("Error while getting refresh token: $e");
    return ("");
  }
}

Future<int> refreshTokenAndRetry() async {
    try{
      String domain = await getDomain();
      var response = await http.post(
        Uri.parse('$domain/auth/jwt/refresh/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'refresh': (await getRefreshToken())!,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        await saveAccessToken(data['access']);
        return 0;
      } else {
        return -1;
      }
    }
    catch(e) {
      print("Error while getting new access token: $e");
      return -1;
    }
  }
  
Future<http.Response> sendRequestWithToken(String url) async {
    late String accessToken ;
    try{
      accessToken = (await getAccessToken())!;
    }
    catch(e) {
      print("Error while request with token: $e");
    }

    return await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'JWT $accessToken',
      },
    );
  }

Future<String?> checkCode(String reference_code) async {
    String? res;
    
    try {
      while(true)
      {
        String domain = await getDomain();
        var response = await sendRequestWithToken('$domain/account/acc_detail/$reference_code');
        
        if (response.statusCode == 404) {
          res = 'فاقد معرف';
          break;
        } 
        else if (response.statusCode == 200) {
          final parsed = json.decode(utf8.decode(response.bodyBytes));
          
          res = parsed["name"]; 
          
          break;
        }
        if (refreshTokenAndRetry() == -1)
        {
            print('Failed to get. Status code: ${response}');
            res = 'Error';
            break;
        } 
        else {
          print(response.statusCode);
          
          res = 'خطا در ارتباط با سرور';
          
          break;
        }
      }
    } catch (e) {
      res = 'خطای شبکه';
      
    } 
    return res!;
  }

Future<dynamic> get_user(String id) async {
    dynamic res;
    
    try {
      while(true)
      {
        String domain = await getDomain();
        var response = await sendRequestWithToken('$domain/account/acc_detail_id/$id');
        if (response.statusCode == 404) {
          res = '!کاربری یافت نشد';
          break;
        } 
        else if (response.statusCode == 200) {
          final parsed = json.decode(utf8.decode(response.bodyBytes));
          
          res = parsed; 
          
          break;
        }
        if (refreshTokenAndRetry() == -1)
        {
            print('Failed to get. Status code: ${response}');
            res = 'Error';
            break;
        } 
        else {
          
          res = 'خطا در ارتباط با سرور';
          
          break;
        }
      }
    } catch (e) {
      res = 'خطای شبکه';
      
    } 
    return res!;
  }


Future<Uint8List?> getOrderProducts(String id) async {
  Uint8List? res;
  
  try {
    while (true) {
      String domain = await getDomain();
      String? accessToken = await getAccessToken();
      

      final uri = Uri.parse('$domain/store/orders/order_product/?order_id=$id');
      
      var response = await http.get(
        uri,
        headers: {
          'Authorization': 'JWT $accessToken',
        },
      );

      if (response.statusCode == 404) {
        break;
      } 
      else if (response.statusCode == 500) {
        break;
      }
      else if (response.statusCode == 200) {
        res = response.bodyBytes;
        break;
      } 
      else {
        int tokenRefreshResult = await refreshTokenAndRetry();
        if (tokenRefreshResult == -1) {
          print('Failed to refresh token. Status code: ${response.statusCode}');
          break;
        }
      }
    }
  } catch (e) {
    print('خطای شبکه: $e');
  }

  return res;
}


Future<Uint8List?> getProductInfo(String id) async {
  Uint8List? res;
  try {
    while(true){
      String domain = await getDomain();
      var response = await sendRequestWithToken('$domain/store/products/detail/$id');
      if (response.statusCode == 200) {
        //map data to grid or listtile card
        print('Products: ${utf8.decode(response.bodyBytes)} finished');
        res = response.bodyBytes;
        break;
      } 
      else if (response.statusCode == 500){
        print("internal server error 500");
        break;
      }
      else if (response.statusCode == 404){
        print("product not found 404");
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

Future<String> getDomain() async {
  try {
    final SharedPreferences Host = await SharedPreferences.getInstance();
    return (Host.getString('host'))!;
  }
  catch (e) {
    print("Error while getting refresh token: $e");
    return ("");
  }
}