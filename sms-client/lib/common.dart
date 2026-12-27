import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

DatabaseReference db(String p) => FirebaseDatabase.instance.ref(p);
String get uid => FirebaseAuth.instance.currentUser!.uid;
String digits(String s) => s.replaceAll(RegExp(r'\D'), '');

Future<void> run(Widget home) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MaterialApp(
    title: 'الظل . IT',
    builder: (_, c) => Directionality(textDirection: TextDirection.rtl, child: c!),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (_, s) => s.data == null ? const Login() : home,
    ),
  ));
}

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Widget field(TextEditingController c, String label, {bool hide = false}) =>
    TextField(controller: c, obscureText: hide, decoration: InputDecoration(labelText: label));

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController(), pass = TextEditingController();
  Future<void> go(bool create) async {
    final a = FirebaseAuth.instance;
    try {
      create
          ? await a.createUserWithEmailAndPassword(email: email.text.trim(), password: pass.text)
          : await a.signInWithEmailAndPassword(email: email.text.trim(), password: pass.text);
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الظل . IT - تسجيل الدخول')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          field(email, 'البريد'),
          field(pass, 'كلمة المرور', hide: true),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => go(false), child: const Text('دخول')),
          TextButton(onPressed: () => go(true), child: const Text('حساب جديد')),
        ]),
      );
}
