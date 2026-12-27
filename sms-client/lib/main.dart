import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'common.dart';

void main() => run(const Client());

class Client extends StatefulWidget {
  const Client({super.key});
  @override
  State<Client> createState() => _ClientState();
}

class _ClientState extends State<Client> {
  final gate = TextEditingController(), to = TextEditingController(), body = TextEditingController();
  String? device;
  DatabaseReference? last;

  Future<void> connectByPhone() async {
    final s = await db('phones/${digits(gate.text)}').get();
    if (!mounted) return;
    if (!s.exists) return toast(context, 'لا توجد بوابة مفعّلة بهذا الرقم');
    setState(() => device = s.value as String);
  }

  Future<void> send() async {
    if (to.text.trim().isEmpty || body.text.isEmpty) return;
    final ref = db('queue/$device').push();
    try {
      await ref.set({
        'to': to.text.trim(), 'body': body.text, 'from': uid,
        'status': 'queued', 'createdAt': ServerValue.timestamp,
      });
      setState(() => last = ref);
    } catch (e) {
      if (mounted) toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الظل . IT - العميل')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          field(gate, 'رقم هاتف البوابة'),
          FilledButton(onPressed: connectByPhone, child: const Text('ربط')),
          if (device != null) ...[
            field(to, 'رقم المستلم'),
            field(body, 'نص الرسالة'),
            FilledButton(onPressed: send, child: const Text('إرسال')),
          ],
          if (last != null)
            StreamBuilder(
              key: ValueKey(last!.key),
              stream: last!.child('status').onValue,
              builder: (_, s) => Text('الحالة: ${s.data?.snapshot.value ?? '...'}'),
            ),
        ]),
      );
}
