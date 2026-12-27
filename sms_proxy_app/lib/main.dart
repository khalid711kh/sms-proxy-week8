import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'common.dart';

const sms = MethodChannel('com.sms_proxy/sms');
const adminWhatsApp = '967780649029'; // رقم المشرف

void main() => run(const Gateway());

class Gateway extends StatefulWidget {
  const Gateway({super.key});
  @override
  State<Gateway> createState() => _GatewayState();
}

class _GatewayState extends State<Gateway> {
  final phone = TextEditingController();
  final log = <String>[];
  bool approved = false;
  int taps = 0;
  Future<void> chain = Future.value();
  final subs = [];

  @override
  void initState() {
    super.initState();
    sms.invokeMethod('init');
    subs.add(db('devices/$uid/approved').onValue.listen((e) {
      final ok = e.snapshot.value == true;
      if (ok && !approved) listen();
      setState(() => approved = ok);
    }));
  }

  void listen() {
    subs.add(db('queue/$uid').orderByChild('status').equalTo('queued').onChildAdded.listen((e) {
      chain = chain.then((_) => process(e.snapshot.ref)).catchError((x) => add('خطأ: $x'));
    }));
  }

  Future<void> process(DatabaseReference ref) async {
    final claim = await ref.runTransaction((v) {
      if (v == null) return Transaction.success(v);
      final m = Map<String, dynamic>.from(v as Map);
      if (m['status'] != 'queued') return Transaction.abort();
      m['status'] = 'processing';
      m['updatedAt'] = ServerValue.timestamp;
      return Transaction.success(m);
    }, applyLocally: false);
    if (!claim.committed || claim.snapshot.value == null) return;
    final m = claim.snapshot.value as Map;
    try {
      await sms.invokeMethod('send', {'to': m['to'], 'body': m['body']})
          .timeout(const Duration(seconds: 60));
      await ref.update({'status': 'sent', 'updatedAt': ServerValue.timestamp});
      add('أُرسلت إلى ${m['to']}');
    } catch (x) {
      await ref.update({'status': 'failed', 'error': '$x', 'updatedAt': ServerValue.timestamp});
      add('فشلت: $x');
    }
  }

  void add(String s) {
    if (mounted) setState(() => log.insert(0, s));
  }

  Future<void> activate() async {
    final p = digits(phone.text);
    if (p.isEmpty) return;
    await db('device_requests/$uid').set({'phone': p, 'createdAt': ServerValue.timestamp});
    await launchUrl(
        Uri.parse('https://wa.me/$adminWhatsApp?text=${Uri.encodeComponent('طلب تفعيل\nالهاتف: $p\nالمعرف: $uid')}'),
        mode: LaunchMode.externalApplication);
  }

  Future<void> secret() async {
    if (++taps < 5) return;
    taps = 0;
    final a = await db('admins/$uid').get();
    if (a.value == true && mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const Admin()));
    }
  }

  @override
  void dispose() {
    for (final s in subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: GestureDetector(onTap: secret, child: const Text('الظل . IT - البوابة')),
          actions: [IconButton(onPressed: FirebaseAuth.instance.signOut, icon: const Icon(Icons.logout))],
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(approved ? 'الجهاز مفعّل، بانتظار الرسائل' : 'الجهاز غير مفعّل'),
          if (!approved) ...[
            field(phone, 'رقم هاتف البوابة'),
            FilledButton(onPressed: activate, child: const Text('طلب التفعيل عبر واتساب')),
          ],
          for (final l in log) ListTile(title: Text(l)),
        ]),
      );
}

class Admin extends StatelessWidget {
  const Admin({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المشرف')),
        body: StreamBuilder(
          stream: db('device_requests').onValue,
          builder: (_, s) {
            final m = (s.data?.snapshot.value as Map?) ?? {};
            return ListView(children: [
              for (final e in m.entries)
                ListTile(
                  title: Text('${e.value['phone']}'),
                  subtitle: Text('${e.key}'),
                  trailing: FilledButton(
                    child: const Text('موافقة'),
                    onPressed: () => db('/').update({
                      'devices/${e.key}': {'approved': true, 'phone': e.value['phone']},
                      'phones/${e.value['phone']}': e.key,
                      'device_requests/${e.key}': null,
                    }),
                  ),
                ),
            ]);
          },
        ),
      );
}
