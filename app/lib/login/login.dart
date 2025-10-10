import 'dart:ui';

import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_launcher_icons/xml_templates.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

ConfigService config = sl<ConfigService>();

class LoginDetail {
  LoginDetail(this.username, this.password, this.ip);
  String? username;
  String? password;
  String? ip;
}

Future<void> saveAccessToken(String token) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('accessToken', token);
}
Future<void> saveRefreshToken(String token) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('refreshToken', token);
}


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phonenumberController = TextEditingController(text: sl<LoginDetail>().username);
  final TextEditingController _passwordController = TextEditingController(text: sl<LoginDetail>().password);
  final TextEditingController _ipController = TextEditingController(text: sl<LoginDetail>().ip);
  bool isloading = false;

  void _login() async {
    final String phone_number = _phonenumberController.text;
    final String password = _passwordController.text;
    final String ip = _ipController.text;
    
    config.setBaseUrl(ip);
    var response;
    try{
      setState(() {
        isloading = true;
      });
      response = await http.post(
        Uri.parse('${config.baseUrl}/auth/jwt/create/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'phone_number': phone_number,
          'password': password,
        }),
      );
    }
    catch(e){
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('خطا در ورود!'),
          content: const Text('اتصال به سرور برقرار نیست!', style: TextStyle(color: Color.fromRGBO(255, 0, 0, 0.612)),),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); 
              },
              child: const Text('باشه!'),
            ),
          ],
        ),
      );
      setState(() {
        isloading = false;
      });
    }

    
    print(response);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      print('Access Token: ${data['access']}');
      saveAccessToken(data['access']);
      saveRefreshToken(data['refresh']);
      Navigator.pushReplacementNamed(context, '/home'); 
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('خطا در ورود!'),
          content: const Text('شماره تلفن یا رمز عبور اشتباه است!'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(); 
              },
              child: const Text('باشه!'),
            ),
          ],
        ),
      );
    }
    setState(() {
      isloading = false;
    });
  }

  @override
 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Text(
                'فروشگاه خلیج فارس',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0288D1),
                ),
              ),
              const SizedBox(height: 40),
              
              _buildGlassCard(
                child: TextField(
                  controller: _phonenumberController,
                  decoration: const InputDecoration(
                    hintText: 'شماره تلفن',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.phone, color: Color(0xFF0288D1)),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(height: 20),
              
              _buildGlassCard(
                child: TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    hintText: 'رمز عبور',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF0288D1)),
                  ),
                  obscureText: true,
                ),
              ),
              const SizedBox(height: 20),

              // _buildGlassCard(
              //     child: TextField(
              //       controller: _ipController,
              //       decoration: const InputDecoration(
              //         hintText: 'آدرس IP',
              //         border: InputBorder.none,
              //         prefixIcon: Icon(Icons.wifi, color: Color(0xFF0288D1)),
              //       ),
              //       keyboardType: TextInputType.text,
              //     ),
              //   ),
              // const SizedBox(height: 30),
              
              isloading ? const Center(child: CircularProgressIndicator(color: const Color(0xFF29B6F6)),) : _buildGlassCard(
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _login,
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFF29B6F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        'ورود',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
               const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

}




