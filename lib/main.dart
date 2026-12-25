import 'dart:convert';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:xml/xml.dart';

// Only this account can upload menus. Change it in firestore.rules too.
const managerEmail = 'harikrishnakb336@gmail.com';

// Google's TEST banner. Use your own ad unit ID only for the public release.
const bannerId = 'ca-app-pub-3940256099942544/6300978111';

const meals = ['Breakfast', 'Lunch', 'Snacks', 'Dinner'];
// Today's choice closes at this hour (24-hour clock).
const cutoff = {'Breakfast': 7, 'Lunch': 10, 'Snacks': 14, 'Dinner': 17};
const dayNames = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCkTjwu8_zFrjRELbQfsMTtU0RC9GnVci8',
      appId: '1:282361821812:android:8c34ecd0fadba7af42ef21',
      messagingSenderId: '282361821812',
      projectId: 'skiporeat',
    ),
  );
  MobileAds.instance.initialize();
  runApp(MaterialApp(
    title: 'SkipOrEat',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6C63FF), brightness: Brightness.dark),
    home: const AuthGate(),
  ));
}

String dateKey(DateTime d) => d.toIso8601String().substring(0, 10);

// ---------- Glass design ----------

class GlassPage extends StatelessWidget {
  const GlassPage({super.key, required this.title, required this.children,
      this.actions, this.banner = false});
  final bool banner;
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBodyBehindAppBar: true,
        bottomNavigationBar: banner ? const AdBanner() : null,
        appBar: AppBar(
            title: Text(title),
            backgroundColor: Colors.transparent,
            actions: actions),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E1B4B), Color(0xFF5B21B6), Color(0xFF0F766E)],
            ),
          ),
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              for (var i = 0; i < children.length; i++)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 350 + i * 90),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(
                        offset: Offset(0, 30 * (1 - v)), child: child),
                  ),
                  child: children[i],
                ),
            ]),
          ),
        ),
      );
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0x22FFFFFF),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0x44FFFFFF)),
              ),
              child: child,
            ),
          ),
        ),
      );
}

// Shrinks while touched and springs back.
class Press extends StatefulWidget {
  const Press({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: down ? 0.93 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: widget.child,
        ),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.selected = false, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : const Color(0x22FFFFFF),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? const Color(0xFF3B0764) : Colors.white)),
        ),
      );
}

const heading = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  late final BannerAd ad;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    ad = BannerAd(
      adUnitId: bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => loaded = true);
        },
        onAdFailedToLoad: (failed, error) => failed.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded
      ? SafeArea(
          child: SizedBox(height: 50, child: Center(
              child: SizedBox(width: 320, height: 50, child: AdWidget(ad: ad)))))
      : const SizedBox.shrink();
}

// ---------- Login ----------

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          final user = snap.data;
          if (user == null) return const RolePage();
          if (user.email?.toLowerCase() != managerEmail) {
            return const StudentPage();
          }
          return user.emailVerified ? const ManagerPage() : const VerifyPage();
        },
      );
}

class RolePage extends StatelessWidget {
  const RolePage({super.key});

  Widget choice(BuildContext context, String emoji, String role) => Press(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => LoginPage(role: role))),
        child: Glass(
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            Text(role, style: heading),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => GlassPage(title: 'SkipOrEat', children: [
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text('Who are you?',
                textAlign: TextAlign.center, style: heading)),
        choice(context, '🎓', 'Student'),
        choice(context, '🧑‍🍳', 'Manager'),
      ]);
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.role});
  final String role;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  String message = '';
  bool busy = false;

  Future<void> submit(bool signUp) async {
    final mail = email.text.trim().toLowerCase();
    if (widget.role == 'Manager' && mail != managerEmail) {
      setState(() => message = 'Not a manager account');
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    final navigator = Navigator.of(context);
    try {
      final auth = FirebaseAuth.instance;
      if (signUp) {
        final result = await auth.createUserWithEmailAndPassword(
            email: mail, password: password.text);
        if (mail == managerEmail) await result.user?.sendEmailVerification();
      } else {
        await auth.signInWithEmailAndPassword(
            email: mail, password: password.text);
      }
      navigator.popUntil((r) => r.isFirst);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          message = e.message ?? e.code;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      GlassPage(title: '${widget.role} login', children: [
        Glass(
          child: Column(children: [
            TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Password (6 or more characters)')),
            const SizedBox(height: 20),
            if (busy)
              const CircularProgressIndicator()
            else
              Wrap(spacing: 12, runSpacing: 12, children: [
                Pill('Log in', selected: true, onTap: () => submit(false)),
                Pill('Sign up', onTap: () => submit(true)),
              ]),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(color: Color(0xFFFDE68A))),
          ]),
        ),
      ]);
}

class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});

  @override
  Widget build(BuildContext context) =>
      GlassPage(title: 'Verify email', actions: const [LogoutButton()], children: [
        const Glass(
            child: Text(
                'Open the link we emailed you (check Spam), then tap below.')),
        Pill("I've verified", selected: true, onTap: () async {
          await FirebaseAuth.instance.currentUser?.reload();
          await FirebaseAuth.instance.currentUser?.getIdToken(true);
        }),
        const SizedBox(height: 12),
        Pill('Send the email again',
            onTap: () =>
                FirebaseAuth.instance.currentUser?.sendEmailVerification()),
      ]);
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () => FirebaseAuth.instance.signOut());
}

final menuStream =
    FirebaseFirestore.instance.collection('menus').doc('current').snapshots;

String dishes(Map<String, dynamic>? menu, DateTime date, String meal) {
  final days = menu?['days'] as List?;
  if (days == null) return 'Menu not uploaded yet';
  return (days[date.weekday - 1] as Map)[meal] as String? ?? '-';
}

// ---------- Student ----------

class StudentPage extends StatefulWidget {
  const StudentPage({super.key});

  @override
  State<StudentPage> createState() => _StudentPageState();
}

class _StudentPageState extends State<StudentPage> {
  int offset = 0; // 0 = today, 1 = tomorrow

  Future<void> save(DocumentReference doc, String date, String field,
      String meal, Object value) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await doc.set({
        'date': date,
        'uid': FirebaseAuth.instance.currentUser!.uid,
        field: {meal: value},
      }, SetOptions(merge: true));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Not saved: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + offset);
    final key = dateKey(date);
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc =
        FirebaseFirestore.instance.collection('responses').doc('${key}_$uid');

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: menuStream(),
      builder: (context, menu) => StreamBuilder(
        stream: doc.snapshots(),
        builder: (context, mine) {
          final data = mine.data?.data();
          return GlassPage(
              banner: true,
              title: dayNames[date.weekday - 1],
              actions: const [LogoutButton()],
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Wrap(spacing: 10, children: [
                    Pill('Today',
                        selected: offset == 0,
                        onTap: () => setState(() => offset = 0)),
                    Pill('Tomorrow',
                        selected: offset == 1,
                        onTap: () => setState(() => offset = 1)),
                  ]),
                ),
                if (menu.hasError || mine.hasError)
                  Glass(child: Text('Error: ${menu.error ?? mine.error}')),
                for (final meal in meals)
                  card(meal, menu.data?.data(), data, date, doc, now),
              ]);
        },
      ),
    );
  }

  Widget card(String meal, Map<String, dynamic>? menu,
      Map<String, dynamic>? data, DateTime date, DocumentReference doc,
      DateTime now) {
    final choice = (data?['choices'] as Map?)?[meal];
    final stars = (data?['stars'] as Map?)?[meal] as int? ?? 0;
    final closed = offset == 0 && now.hour >= cutoff[meal]!;
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(meal, style: heading),
        const SizedBox(height: 6),
        Text(dishes(menu, date, meal)),
        const SizedBox(height: 14),
        Wrap(spacing: 10, children: [
          for (final option in ['Eating', 'Skipping'])
            Opacity(
              opacity: closed ? 0.5 : 1,
              child: Pill(option,
                  selected: choice == option,
                  onTap: closed
                      ? null
                      : () => save(doc, dateKey(date), 'choices', meal, option)),
            ),
        ]),
        if (closed)
          const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text('Closed for today')),
        if (offset == 0)
          Row(children: [
            for (var i = 1; i <= 5; i++)
              Press(
                onTap: () => save(doc, dateKey(date), 'stars', meal, i),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(i <= stars ? Icons.star : Icons.star_border,
                      color: const Color(0xFFFDE047)),
                ),
              ),
          ]),
      ]),
    );
  }
}

// ---------- Manager ----------

// Reads the weekly sheet: columns A to G are Monday to Sunday, and column A
// has the headings BREAK FAST, LUNCH, SNACKS and DINNER.
List<Map<String, String>> readMenu(List<int> bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);
  XmlDocument open(String name) => XmlDocument.parse(
      utf8.decode(zip.findFile(name)!.content as List<int>));
  final shared = zip.findFile('xl/sharedStrings.xml') == null
      ? <String>[]
      : open('xl/sharedStrings.xml')
          .findAllElements('si')
          .map((e) => e.innerText)
          .toList();
  const headings = {
    'BREAK FAST': 'Breakfast',
    'BREAKFAST': 'Breakfast',
    'LUNCH': 'Lunch',
    'SNACKS': 'Snacks',
    'DINNER': 'Dinner',
  };
  final week = List.generate(
      7, (_) => {for (final m in meals) m: <String>{}});
  String? meal;
  for (final row in open('xl/worksheets/sheet1.xml').findAllElements('row')) {
    final cells = List.filled(7, '');
    for (final c in row.findElements('c')) {
      final column = c.getAttribute('r')!.codeUnitAt(0) - 65;
      if (column > 6) continue;
      var text = c.innerText;
      if (c.getAttribute('t') == 's') text = shared[int.parse(text)];
      cells[column] = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    }
    final first = headings[cells[0].toUpperCase()];
    if (first != null) {
      meal = first;
      continue;
    }
    if (meal == null) continue;
    for (var d = 0; d < 7; d++) {
      if (cells[d].isNotEmpty) week[d][meal]!.add(cells[d]);
    }
  }
  if (meal == null) throw 'No meal headings found in the first sheet';
  return [
    for (final day in week)
      {for (final m in meals) m: day[m]!.join(', ')}
  ];
}

class ManagerPage extends StatefulWidget {
  const ManagerPage({super.key});

  @override
  State<ManagerPage> createState() => _ManagerPageState();
}

class _ManagerPageState extends State<ManagerPage> {
  int offset = 0;
  String status = '';

  Future<void> upload() async {
    try {
      const type = XTypeGroup(label: 'Excel', extensions: [
        'xlsx'
      ], mimeTypes: [
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
      ]);
      final file = await openFile(acceptedTypeGroups: [type]);
      if (file == null) return;
      setState(() => status = 'Uploading...');
      final days = readMenu(await file.readAsBytes());
      await FirebaseFirestore.instance
          .collection('menus')
          .doc('current')
          .set({'days': days, 'updated': FieldValue.serverTimestamp()});
      if (mounted) setState(() => status = 'Menu uploaded ✅');
    } catch (e) {
      if (mounted) setState(() => status = 'Upload failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + offset);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: menuStream(),
      builder: (context, menu) => StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('responses')
            .where('date', isEqualTo: dateKey(date))
            .snapshots(),
        builder: (context, answers) {
          final docs = answers.data?.docs.map((d) => d.data()).toList() ?? [];
          return GlassPage(
              title: 'Manager',
              actions: const [LogoutButton()],
              children: [
                Glass(
                  child: Column(children: [
                    Pill('Upload weekly menu (.xlsx)',
                        selected: true, onTap: upload),
                    if (status.isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(status)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Wrap(spacing: 10, children: [
                    Pill('Today',
                        selected: offset == 0,
                        onTap: () => setState(() => offset = 0)),
                    Pill('Tomorrow',
                        selected: offset == 1,
                        onTap: () => setState(() => offset = 1)),
                  ]),
                ),
                if (menu.hasError || answers.hasError)
                  Glass(child: Text('Error: ${menu.error ?? answers.error}')),
                for (final meal in meals)
                  summary(meal, menu.data?.data(), docs, date),
              ]);
        },
      ),
    );
  }

  Widget summary(String meal, Map<String, dynamic>? menu,
      List<Map<String, dynamic>> docs, DateTime date) {
    int count(String option) =>
        docs.where((d) => (d['choices'] as Map?)?[meal] == option).length;
    final stars =
        docs.map((d) => (d['stars'] as Map?)?[meal]).whereType<int>().toList();
    final rating = stars.isEmpty
        ? 'No ratings yet'
        : '★ ${(stars.reduce((a, b) => a + b) / stars.length).toStringAsFixed(1)}';
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(meal, style: heading),
        Text(dishes(menu, date, meal)),
        const SizedBox(height: 10),
        Text('${count('Eating')} eating  •  ${count('Skipping')} skipping',
            style: heading),
        Text(rating),
      ]),
    );
  }
}
