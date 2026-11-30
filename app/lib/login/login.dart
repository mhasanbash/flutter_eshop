import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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
  static const Duration _requestTimeout = Duration(seconds: 60);

  final TextEditingController _phonenumberController =
      TextEditingController(text: sl<LoginDetail>().username);
  final TextEditingController _passwordController =
      TextEditingController(text: sl<LoginDetail>().password);
  bool isloading = false;

  Future<void> _login() async {
    if (isloading) {
      return;
    }

    final String phoneNumber = _phonenumberController.text.trim();
    final String password = _passwordController.text;

    if (phoneNumber.isEmpty) {
      await _showLoginError('شماره تلفن را وارد کنید.');
      return;
    }
    if (password.isEmpty) {
      await _showLoginError('رمز عبور را وارد کنید.');
      return;
    }

    // The host field is hidden in the UI. Empty input keeps the configured
    // server instead of turning the base URL into a broken value.
    config.setBaseUrl(sl<LoginDetail>().ip!);

    setState(() {
      isloading = true;
    });

    try {
      final http.Response response = await http
          .post(
            Uri.parse('${config.baseUrl}/auth/jwt/create/'),
            headers: const <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              'phone_number': phoneNumber,
              'password': password,
            }),
          )
          .timeout(_requestTimeout);

      if (!mounted) {
        return;
      }
      await _handleLoginResponse(response);
    } on TimeoutException {
      await _showLoginError(
        'سرور در زمان مقرر پاسخ نداد.',
        detail: 'آدرس سرور: ${config.baseUrl}/auth/jwt/create/\n'
            'زمان انتظار: ${_requestTimeout.inSeconds} ثانیه',
      );
    } on HandshakeException catch (error) {
      await _showLoginError(
        'اتصال امن (HTTPS) با سرور برقرار نشد.',
        detail: 'آدرس سرور: ${config.baseUrl}/auth/jwt/create/ \n${_short(error.toString())}',
      );
    } on SocketException catch (error) {
      await _showLoginError(
        'اتصال به سرور برقرار نیست.',
        detail: 'آدرس سرور: ${config.baseUrl}/auth/jwt/create/ \n${_short(error.toString())}',
      );
    } on http.ClientException catch (error) {
      await _showLoginError(
        'اتصال به سرور برقرار نیست.',
        detail: 'آدرس سرور: ${config.baseUrl}/auth/jwt/create/ \n${_short(error.message)}',
      );
    } on FormatException catch (error) {
      await _showLoginError(
        'آدرس سرور یا پاسخ آن قابل خواندن نیست.',
        detail: 'آدرس سرور: ${config.baseUrl}/auth/jwt/create/ \n${_short(error.message)}',
      );
    } catch (error) {
      await _showLoginError(
        'خطای غیرمنتظره در ارتباط با سرور رخ داد.',
        detail: 'آدرس سرور: ${config.baseUrl}/auth/jwt/create/ \n${_short(error.toString())}',
      );
    } finally {
      if (mounted) {
        setState(() {
          isloading = false;
        });
      }
    }
  }

  Future<void> _handleLoginResponse(http.Response response) async {
    final int status = response.statusCode;
    // Django often returns JSON without a charset; decode explicitly as UTF-8
    // so Persian validation messages are not garbled.
    final String body = utf8.decode(response.bodyBytes, allowMalformed: true);
    final String? serverMessage = _extractServerMessage(body);

    if (status >= 200 && status < 300) {
      final Map<String, dynamic>? data = _decodeJsonObject(body);
      final Object? access = data?['access'];
      final Object? refresh = data?['refresh'];

      if (access is! String || access.isEmpty) {
        await _showLoginError(
          'پاسخ سرور برای ورود کامل نیست.',
          detail: 'توکن دسترسی در پاسخ سرور وجود ندارد.\n'
              'آدرس سرور: ${config.baseUrl}',
          statusCode: status,
        );
        return;
      }

      try {
        await saveAccessToken(access);
        if (refresh is String && refresh.isNotEmpty) {
          await saveRefreshToken(refresh);
        }
      } catch (error) {
        await _showLoginError(
          'ذخیره اطلاعات ورود روی دستگاه ناموفق بود.',
          detail: _short(error.toString()),
        );
        return;
      }

      if (!mounted) {
        return;
      }
      Navigator.pushReplacementNamed(context, '/home');
      return;
    }

    if (status == 400 || status == 422) {
      await _showLoginError(
        'اطلاعات ورود پذیرفته نشد.',
        detail: serverMessage,
        statusCode: status,
      );
      return;
    }
    if (status == 401) {
      await _showLoginError(
        'شماره تلفن یا رمز عبور اشتباه است.',
        detail: serverMessage,
        statusCode: status,
      );
      return;
    }
    if (status == 403) {
      await _showLoginError(
        'دسترسی به این سرور مجاز نیست.',
        detail: serverMessage,
        statusCode: status,
      );
      return;
    }
    if (status == 404) {
      await _showLoginError(
        'مسیر ورود در سرور پیدا نشد.',
        detail: serverMessage ?? 'آدرس سرور: ${config.baseUrl}',
        statusCode: status,
      );
      return;
    }
    if (status == 429) {
      await _showLoginError(
        'تعداد تلاش‌های ورود بیش از حد مجاز است.',
        detail: serverMessage ?? 'کمی بعد دوباره تلاش کنید.',
        statusCode: status,
      );
      return;
    }
    if (status >= 500) {
      await _showLoginError(
        'سرور در حال حاضر پاسخ درست نمی‌دهد.',
        detail: serverMessage,
        statusCode: status,
      );
      return;
    }

    await _showLoginError(
      'ورود ناموفق بود.',
      detail: serverMessage,
      statusCode: status,
    );
  }

  Future<void> _showLoginError(
    String message, {
    String? detail,
    int? statusCode,
  }) async {
    if (!mounted) {
      return;
    }

    final String trimmedDetail = (detail ?? '').trim();
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('خطا در ورود'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              message,
              style: const TextStyle(
                color: Color(0xFFC62828),
                fontWeight: FontWeight.bold,
              ),
            ),
            if (trimmedDetail.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              const Text(
                'جزئیات:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              SelectableText(
                _limit(trimmedDetail, 800),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
            if (statusCode != null) ...<Widget>[
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  'HTTP $statusCode',
                  style: const TextStyle(fontSize: 11, color: Colors.black38),
                ),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('باشه'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic>? _decodeJsonObject(String body) {
    try {
      final Object? decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // The caller shows a readable error for a malformed response.
    }
    return null;
  }

  String? _extractServerMessage(String body) {
    final String raw = body.trim();
    if (raw.isEmpty) {
      return null;
    }

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map) {
        final List<String> messages = <String>[];
        for (final MapEntry<dynamic, dynamic> entry in decoded.entries) {
          final Object? value = entry.value;
          final String label = entry.key == 'detail' ? '' : '${entry.key}: ';
          if (value is List) {
            for (final Object? item in value) {
              messages.add('$label$item');
            }
          } else if (value != null) {
            messages.add('$label$value');
          }
        }
        if (messages.isNotEmpty) {
          return messages.join('\n');
        }
      } else if (decoded is String && decoded.isNotEmpty) {
        return decoded;
      }
    } on FormatException {
      // Not JSON; fall through to a short plain-text excerpt.
    }

    if (raw.startsWith('<')) {
      return null;
    }
    final String plain = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    return plain.isEmpty ? null : plain;
  }

  String _short(String value) {
    return _limit(value.replaceAll(RegExp(r'\s+'), ' ').trim(), 400);
  }

  String _limit(String value, int maxLength) {
    if (value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength)}…';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: <Widget>[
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
                    prefixIcon:
                        Icon(Icons.lock_outline, color: Color(0xFF0288D1)),
                  ),
                  obscureText: true,
                ),
              ),
              const SizedBox(height: 20),
              isloading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF29B6F6)),
                    )
                  : _buildGlassCard(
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
