import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const LoginApp());
}

class LoginApp extends StatelessWidget {
  const LoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login Lab',
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String user = '';
  String code = '';
  String message = '';
  bool busy = false;

  Future<void> login() async {
    if (busy) return;

    final u = user.trim();
    final c = code.trim();

    if (u.isEmpty || c.isEmpty) {
      setState(() {
        message = 'Fill both fields';
      });
      return;
    }

    setState(() {
      busy = true;
      message = '';
    });

    String result;

    try {
      final url = Uri.parse(
    'https://nargesghazanfari05-oss.github.io/flutter-login-demo/demo.json',
    );

      final res = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        throw Exception('Server error');
      }

      final data =
          jsonDecode(utf8.decode(res.bodyBytes))
              as Map<String, dynamic>;

      if (data['username'] is! String ||
          data['code'] is! String ||
          data['name'] is! String) {
        throw FormatException('Invalid JSON data');
      }

      if (u == data['username'] && c == data['code']) {
        result = 'Welcome ${data['name']}';
      } else {
        result = 'Invalid input';
      }
    } catch (e) {
      result = 'Cannot load demo data. Retry.';
    }

    if (!mounted) return;

    setState(() {
      busy = false;
      message = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Lab'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 70,
                color: Colors.blue,
              ),

              const SizedBox(height: 25),

              TextField(
                enabled: !busy,
                onChanged: (v) => user = v,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                enabled: !busy,
                obscureText: true,
                onChanged: (v) => code = v,
                decoration: const InputDecoration(
                  labelText: 'Demo code',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: busy ? null : login,
                  child: const Text('Login'),
                ),
              ),

              const SizedBox(height: 20),

              if (busy)
                const CircularProgressIndicator(),

              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
