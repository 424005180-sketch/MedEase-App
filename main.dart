import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const teal = Color(0xFF0E7467);
const mint = Color(0xFF4FD1B8);
const blue = Color(0xFF3B4BF0);
const glass = Color(0x33FFFFFF);

void main() => runApp(const MedEaseApp());

class MedEaseApp extends StatelessWidget {
  const MedEaseApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: Store.dark,
        builder: (_, dark, __) => MaterialApp(
          title: 'MedEase',
          debugShowCheckedModeBanner: false,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(useMaterial3: true, colorSchemeSeed: teal),
          darkTheme: ThemeData(useMaterial3: true, colorSchemeSeed: teal, brightness: Brightness.dark),
          home: const LoginScreen(),
        ),
      );
}

// ---------- Data + local storage ----------
class Appt {
  String id, doctor, specialty;
  DateTime when;
  Appt(this.id, this.doctor, this.specialty, this.when);
  Map<String, dynamic> toJson() => {'id': id, 'doctor': doctor, 'specialty': specialty, 'when': when.toIso8601String()};
  factory Appt.fromJson(Map<String, dynamic> j) => Appt(j['id'], j['doctor'], j['specialty'], DateTime.parse(j['when']));
}

String fmtDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${m[d.month - 1]} ${d.day}, ${d.year}';
}

String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String fmt(DateTime d) => '${fmtDate(d)}, ${fmtTime(d)}';

class Store {
  static final appts = ValueNotifier<List<Appt>>([]);
  static final favs = ValueNotifier<Set<String>>({});
  static final metrics = ValueNotifier<Map<String, String>>({'hr': '72', 'steps': '8420', 'sleep': '7.5'});
  static final notifs = ValueNotifier<List<String>>(['Welcome to MedEase!', 'Remember to drink water today.']);
  static final userName = ValueNotifier<String>('Guest');
  static final dark = ValueNotifier<bool>(false);

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('appts');
    if (raw != null) appts.value = (jsonDecode(raw) as List).map((e) => Appt.fromJson(e)).toList();
    favs.value = (p.getStringList('favs') ?? []).toSet();
    final m = p.getString('metrics');
    if (m != null) metrics.value = Map<String, String>.from(jsonDecode(m));
    userName.value = p.getString('name') ?? 'Guest';
    dark.value = p.getBool('dark') ?? false;
  }

  static Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('appts', jsonEncode(appts.value.map((a) => a.toJson()).toList()));
    await p.setStringList('favs', favs.value.toList());
    await p.setString('metrics', jsonEncode(metrics.value));
    await p.setString('name', userName.value);
    await p.setBool('dark', dark.value);
  }

  static void upsert(Appt a) {
    final l = [...appts.value];
    final i = l.indexWhere((x) => x.id == a.id);
    if (i >= 0) {
      l[i] = a;
    } else {
      l.add(a);
      notifs.value = ['Booked: ${a.doctor} on ${fmt(a.when)}', ...notifs.value];
    }
    l.sort((x, y) => x.when.compareTo(y.when));
    appts.value = l;
    save();
  }

  static void remove(String id) {
    appts.value = appts.value.where((a) => a.id != id).toList();
    save();
  }
}

const doctors = [
  ['Dr. James Wilson', 'Cardiology'],
  ['Dr. Maria Santos', 'Pediatrics'],
  ['Dr. Ethan Cruz', 'Dermatology'],
  ['Dr. Anna Reyes', 'General Medicine'],
  ['Dr. Luis Tan', 'Neurology'],
];
const pharmacy = [
  ['Paracetamol 500mg', 'Pain and fever relief'],
  ['Amoxicillin 500mg', 'Antibiotic'],
  ['Vitamin C 500mg', 'Immune support'],
  ['Cetirizine 10mg', 'Allergy relief'],
  ['Oral rehydration salts', 'Hydration'],
];
const labs = [
  ['Complete Blood Count', 'Blood test'],
  ['Lipid Profile', 'Cholesterol check'],
  ['Urinalysis', 'Urine test'],
  ['Fasting Blood Sugar', 'Diabetes screening'],
  ['Chest X-ray', 'Imaging'],
];

// ---------- Helpers ----------
void snack(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Future<bool> confirm(BuildContext c, String title, String msg, String yes) async =>
    await showDialog<bool>(
        context: c,
        builder: (ctx) => AlertDialog(title: Text(title), content: Text(msg), actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
            ])) ??
    false;

// Add / edit appointment dialog (doctor dropdown, date picker, time picker)
Future<void> bookDialog(BuildContext context, {Appt? existing, String? doctor, String? specialty}) async {
  String who = existing?.doctor ?? doctor ?? doctors.first[0];
  final spec = existing?.specialty ?? specialty;
  DateTime d = existing?.when ?? DateTime.now().add(const Duration(days: 1));
  final isDoctor = doctors.any((x) => x[0] == who);
  await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, set) => AlertDialog(
                title: Text(existing == null ? 'New appointment' : 'Edit appointment'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (isDoctor)
                    DropdownButtonFormField<String>(
                        value: who,
                        decoration: const InputDecoration(labelText: 'Doctor'),
                        items: doctors.map((x) => DropdownMenuItem(value: x[0], child: Text(x[0]))).toList(),
                        onChanged: (v) => set(() => who = v!))
                  else
                    ListTile(leading: const Icon(Icons.local_hospital_outlined), title: Text(who), subtitle: Text(spec ?? '')),
                  ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(fmtDate(d)),
                      onTap: () async {
                        final x = await showDatePicker(
                            context: ctx,
                            initialDate: d.isBefore(DateTime.now()) ? DateTime.now() : d,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)));
                        if (x != null) set(() => d = DateTime(x.year, x.month, x.day, d.hour, d.minute));
                      }),
                  ListTile(
                      leading: const Icon(Icons.access_time),
                      title: Text(fmtTime(d)),
                      onTap: () async {
                        final x = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(d));
                        if (x != null) set(() => d = DateTime(d.year, d.month, d.day, x.hour, x.minute));
                      }),
                ]),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () {
                        final s = isDoctor ? doctors.firstWhere((x) => x[0] == who)[1] : (spec ?? 'Service');
                        Store.upsert(Appt(existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(), who, s, d));
                        Navigator.pop(ctx);
                        snack(context, existing == null ? 'Appointment booked' : 'Appointment updated');
                      },
                      child: const Text('Save')),
                ],
              )));
}

// ---------- Login ----------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true, _busy = false;

  InputDecoration _dec(String hint, IconData icon, [Widget? suffix]) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 18),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        errorStyle: const TextStyle(color: Color(0xFFFFD6D6), fontWeight: FontWeight.w600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await Store.load();
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Store.userName.value = _user.text.trim();
    Store.save();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Shell()));
  }

  void _forgot() {
    final c = TextEditingController();
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('Reset password'),
              content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Email address')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                    onPressed: () {
                      if (!c.text.contains('@')) return snack(ctx, 'Enter a valid email');
                      Navigator.pop(ctx);
                      snack(context, 'Reset link sent to ${c.text.trim()}');
                    },
                    child: const Text('Send link')),
              ],
            ));
  }

  void _register() {
    final c = TextEditingController();
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('Create account'),
              content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Full name')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                    onPressed: () {
                      if (c.text.trim().isEmpty) return snack(ctx, 'Enter your name');
                      _user.text = c.text.trim();
                      Navigator.pop(ctx);
                      snack(context, 'Account created. Enter a password to log in.');
                    },
                    child: const Text('Create')),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: teal,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Form(
              key: _form,
              child: Column(children: [
                const CircleAvatar(radius: 36, backgroundColor: Color(0xFFE0E0E0), child: Icon(Icons.bolt, size: 44, color: Colors.amber)),
                const SizedBox(height: 6),
                const Text('MEDEASE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 28),
                TextFormField(controller: _user, decoration: _dec('Username', Icons.mail_outline), validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your username' : null),
                const SizedBox(height: 14),
                TextFormField(
                    controller: _pass,
                    obscureText: _hide,
                    decoration: _dec('Password', Icons.lock_outline, IconButton(icon: Icon(_hide ? Icons.visibility_off : Icons.visibility, size: 18), onPressed: () => setState(() => _hide = !_hide))),
                    validator: (v) => (v == null || v.length < 4) ? 'Password needs at least 4 characters' : null),
                Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _forgot, child: const Text('Forgot password?', style: TextStyle(color: Colors.white)))),
                SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: blue),
                        onPressed: _busy ? null : _login,
                        child: _busy ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('LOG IN'))),
                const SizedBox(height: 10),
                SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2A35C8)), onPressed: _register, child: const Text('SIGN IN'))),
              ]),
            ),
          ),
        ),
      );
}

// ---------- Shell with bottom navigation ----------
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  void _go(int i) => setState(() => _i = i);
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _i, children: [
          HomePage(onTab: _go),
          const ExplorePage(),
          const CalendarPage(),
          const ChatPage(),
          ProfilePage(onTab: _go),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
            NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'Calendar'),
            NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      );
}

// ---------- Home ----------
class HomePage extends StatefulWidget {
  final ValueChanged<int> onTab;
  const HomePage({super.key, required this.onTab});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tip = 0;
  static const tips = [
    'Small steps today, a healthier tomorrow. Take a 10-minute walk outside to boost your mood.',
    'Drink a glass of water before each meal to stay hydrated.',
    'Aim for 7 to 8 hours of sleep. Keep a regular bedtime.',
  ];

  Widget _card({required Widget child, EdgeInsets pad = const EdgeInsets.all(14), VoidCallback? onTap}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Material(
            color: glass,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: Padding(padding: pad, child: SizedBox(width: double.infinity, child: child)))),
      );

  Widget _title(String t) => Padding(padding: const EdgeInsets.only(top: 20, bottom: 8), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)));

  Widget _action(IconData i, String l, VoidCallback f) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: _card(pad: const EdgeInsets.symmetric(vertical: 12), onTap: f, child: Column(children: [Icon(i, color: Colors.white), const SizedBox(height: 4), Text(l, style: const TextStyle(fontSize: 11))]))));

  Widget _metric(String key, IconData i, String unit, String label) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: ValueListenableBuilder<Map<String, String>>(
              valueListenable: Store.metrics,
              builder: (_, m, __) => _card(
                  onTap: () => _editMetric(key, label),
                  child: Column(children: [
                    Icon(i, color: Colors.white),
                    Text('${m[key]} $unit', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(label, style: const TextStyle(fontSize: 10, color: Colors.white70)),
                  ])))));

  void _editMetric(String key, String label) {
    final c = TextEditingController(text: Store.metrics.value[key]);
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: Text('Update $label'),
              content: TextField(controller: c, autofocus: true, keyboardType: TextInputType.number),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                    onPressed: () {
                      if (double.tryParse(c.text) == null) return snack(ctx, 'Enter a number');
                      Store.metrics.value = {...Store.metrics.value, key: c.text.trim()};
                      Store.save();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save')),
              ],
            ));
  }

  void _notifs() => showModalBottomSheet(
      context: context,
      builder: (_) => ValueListenableBuilder<List<String>>(
          valueListenable: Store.notifs,
          builder: (ctx, l, __) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
                  ListTile(title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)), trailing: TextButton(onPressed: () => Store.notifs.value = [], child: const Text('Clear all'))),
                  if (l.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('You are all caught up'))),
                  ...l.map((n) => ListTile(leading: const Icon(Icons.notifications_active_outlined), title: Text(n))),
                ]),
              )));

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [teal, mint])),
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              const CircleAvatar(radius: 14, backgroundColor: Colors.red, child: Icon(Icons.bolt, size: 16, color: Colors.amber)),
              const SizedBox(width: 8),
              const Text('MEDEASE', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              const Spacer(),
              ValueListenableBuilder<List<String>>(
                  valueListenable: Store.notifs,
                  builder: (_, l, __) => IconButton(onPressed: _notifs, icon: Badge(isLabelVisible: l.isNotEmpty, label: Text('${l.length}'), child: const Icon(Icons.notifications_none, color: Colors.white)))),
              GestureDetector(onTap: () => widget.onTab(4), child: const CircleAvatar(radius: 14, child: Icon(Icons.person, size: 16))),
            ]),
            const SizedBox(height: 16),
            _card(
                onTap: () => showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Daily Wellness Tip'), content: Text(tips[_tip]), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))])),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.favorite_border, size: 16),
                    const SizedBox(width: 6),
                    const Text('Daily Wellness Tip', style: TextStyle(fontSize: 12)),
                    const Spacer(),
                    InkWell(onTap: () => setState(() => _tip = (_tip + 1) % tips.length), child: const Icon(Icons.refresh, size: 18)),
                  ]),
                  const SizedBox(height: 10),
                  Text('"${tips[_tip]}"', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  const Text('Read more  →', style: TextStyle(fontSize: 12)),
                ])),
            const SizedBox(height: 8),
            _card(pad: const EdgeInsets.all(12), onTap: () => widget.onTab(1), child: const Row(children: [Icon(Icons.search, size: 18), SizedBox(width: 8), Text('Search doctors, services...')])),
            _title('Quick Actions'),
            Row(children: [
              _action(Icons.medical_services_outlined, 'Doctors', () => widget.onTab(1)),
              _action(Icons.medication_outlined, 'Pharmacy', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ServicePage('Pharmacy', pharmacy)))),
              _action(Icons.water_drop_outlined, 'Lab Tests', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ServicePage('Lab Tests', labs)))),
              _action(Icons.calendar_today_outlined, 'Appointments', () => widget.onTab(2)),
            ]),
            _title('Upcoming Appointments'),
            ValueListenableBuilder<List<Appt>>(
                valueListenable: Store.appts,
                builder: (_, list, __) => list.isEmpty
                    ? _card(onTap: () => widget.onTab(1), child: const Text('No appointments yet. Tap here to book one.'))
                    : Column(
                        children: list
                            .take(3)
                            .map((a) => _card(
                                onTap: () => widget.onTab(2),
                                pad: const EdgeInsets.all(4),
                                child: ListTile(
                                    leading: const CircleAvatar(child: Icon(Icons.person)),
                                    title: Text(a.doctor, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: Text('${a.specialty}\n${fmt(a.when)}'),
                                    isThreeLine: true,
                                    trailing: const Icon(Icons.chevron_right))))
                            .toList())),
            _title('Health Metrics (tap to update)'),
            Row(children: [
              _metric('hr', Icons.favorite_border, 'bpm', 'Heart Rate'),
              _metric('steps', Icons.directions_walk, '', 'Steps'),
              _metric('sleep', Icons.nightlight_outlined, 'hrs', 'Sleep'),
            ]),
          ]),
        ),
      );
}

// ---------- Pharmacy / Lab Tests ----------
class ServicePage extends StatefulWidget {
  final String title;
  final List<List<String>> items;
  const ServicePage(this.title, this.items, {super.key});
  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final r = widget.items.where((x) => '${x[0]} ${x[1]}'.toLowerCase().contains(_q.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: TextField(onChanged: (v) => setState(() => _q = v), decoration: InputDecoration(hintText: 'Search ${widget.title.toLowerCase()}', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))))),
        Expanded(
            child: r.isEmpty
                ? const Center(child: Text('Nothing matches your search'))
                : ListView(
                    children: r
                        .map((x) => ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.medical_information_outlined)),
                            title: Text(x[0]),
                            subtitle: Text(x[1]),
                            trailing: FilledButton(onPressed: () => bookDialog(context, doctor: x[0], specialty: widget.title), child: const Text('Schedule'))))
                        .toList())),
      ]),
    );
  }
}

// ---------- Explore (search, filter, favorites, details) ----------
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _q = '', _spec = 'All';
  static const specs = ['All', 'Cardiology', 'Pediatrics', 'Dermatology', 'General Medicine', 'Neurology'];

  void _details(List<String> d) => showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const CircleAvatar(radius: 28, child: Icon(Icons.person, size: 28)), const SizedBox(width: 14), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d[0], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(d[1])])]),
            const SizedBox(height: 14),
            const Text('Available Monday to Friday, 9:00 AM to 5:00 PM'),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () { Navigator.pop(ctx); bookDialog(context, doctor: d[0], specialty: d[1]); }, child: const Text('Book appointment'))),
          ])));

  @override
  Widget build(BuildContext context) {
    final r = doctors.where((d) => (_spec == 'All' || d[1] == _spec) && '${d[0]} ${d[1]}'.toLowerCase().contains(_q.toLowerCase())).toList();
    return SafeArea(
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: TextField(onChanged: (v) => setState(() => _q = v), decoration: InputDecoration(hintText: 'Search doctors or specialty', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))))),
        SizedBox(
            height: 44,
            child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: specs.map((s) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text(s), selected: _spec == s, onSelected: (_) => setState(() => _spec = s)))).toList())),
        Expanded(
            child: r.isEmpty
                ? const Center(child: Text('No doctors match your search'))
                : ValueListenableBuilder<Set<String>>(
                    valueListenable: Store.favs,
                    builder: (_, favs, __) => ListView(
                        children: r.map((d) {
                      final fav = favs.contains(d[0]);
                      return ListTile(
                        onTap: () => _details(d),
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(d[0]),
                        subtitle: Text(d[1]),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                              icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.red : null),
                              onPressed: () {
                                final s = {...favs};
                                fav ? s.remove(d[0]) : s.add(d[0]);
                                Store.favs.value = s;
                                Store.save();
                              }),
                          FilledButton(onPressed: () => bookDialog(context, doctor: d[0], specialty: d[1]), child: const Text('Book')),
                        ]),
                      );
                    }).toList()))),
      ]),
    );
  }
}

// ---------- Calendar (add / edit / delete) ----------
class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My Appointments')),
        floatingActionButton: FloatingActionButton.extended(onPressed: () => bookDialog(context), icon: const Icon(Icons.add), label: const Text('Add')),
        body: ValueListenableBuilder<List<Appt>>(
            valueListenable: Store.appts,
            builder: (_, list, __) => list.isEmpty
                ? const Center(child: Text('No appointments yet. Tap Add to schedule one.'))
                : ListView(
                    children: list
                        .map((a) => Dismissible(
                              key: ValueKey(a.id),
                              direction: DismissDirection.endToStart,
                              background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)),
                              confirmDismiss: (_) => confirm(context, 'Cancel appointment?', '${a.doctor} on ${fmt(a.when)}', 'Delete'),
                              onDismissed: (_) { Store.remove(a.id); snack(context, 'Appointment deleted'); },
                              child: ListTile(
                                  leading: const CircleAvatar(child: Icon(Icons.event)),
                                  title: Text(a.doctor),
                                  subtitle: Text('${a.specialty} • ${fmt(a.when)}'),
                                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                    IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => bookDialog(context, existing: a)),
                                    IconButton(
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () async {
                                          if (await confirm(context, 'Cancel appointment?', '${a.doctor} on ${fmt(a.when)}', 'Delete')) {
                                            Store.remove(a.id);
                                            if (context.mounted) snack(context, 'Appointment deleted');
                                          }
                                        }),
                                  ])),
                            ))
                        .toList())),
      );
}

// ---------- Chat ----------
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _c = TextEditingController();
  final List<(String, bool)> _msgs = [('Hello! How can we help you today?', false)];
  bool _typing = false;

  String _reply(String m) {
    final t = m.toLowerCase();
    if (t.contains('book') || t.contains('appointment')) return 'You can book from the Explore tab. Tap a doctor, then Book appointment.';
    if (t.contains('hour') || t.contains('open')) return 'Our clinics are open Monday to Saturday, 8:00 AM to 6:00 PM.';
    if (t.contains('doctor')) return 'A doctor will reply shortly. For emergencies, call your local emergency number.';
    return 'Thanks for your message. A care team member will get back to you soon.';
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    setState(() { _msgs.add((text.trim(), true)); _typing = true; });
    _c.clear();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() { _msgs.add((_reply(text), false)); _typing = false; });
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Column(children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('Chat with MedEase Care', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          Expanded(
              child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _msgs.length + (_typing ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (_typing && i == 0) return const Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.all(8), child: Text('Typing...')));
                    final m = _msgs[_msgs.length - 1 - (i - (_typing ? 1 : 0))];
                    return Align(
                        alignment: m.$2 ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(12),
                            constraints: const BoxConstraints(maxWidth: 280),
                            decoration: BoxDecoration(color: m.$2 ? mint : Colors.grey.withOpacity(0.25), borderRadius: BorderRadius.circular(14)),
                            child: Text(m.$1, style: TextStyle(color: m.$2 ? Colors.black : null))));
                  })),
          SizedBox(
              height: 44,
              child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: ['Book an appointment', 'Opening hours', 'Talk to a doctor'].map((s) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ActionChip(label: Text(s), onPressed: () => _send(s)))).toList())),
          Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(child: TextField(controller: _c, onSubmitted: _send, decoration: const InputDecoration(hintText: 'Type a message', border: OutlineInputBorder()))),
                IconButton(onPressed: () => _send(_c.text), icon: const Icon(Icons.send)),
              ])),
        ]),
      );
}

// ---------- Profile ----------
class ProfilePage extends StatefulWidget {
  final ValueChanged<int> onTab;
  const ProfilePage({super.key, required this.onTab});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _remind = true;

  void _rename() {
    final c = TextEditingController(text: Store.userName.value);
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('Edit name'),
              content: TextField(controller: c, autofocus: true),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                    onPressed: () {
                      if (c.text.trim().isEmpty) return snack(ctx, 'Name cannot be empty');
                      Store.userName.value = c.text.trim();
                      Store.save();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save')),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const SizedBox(height: 16),
          const Center(child: CircleAvatar(radius: 44, child: Icon(Icons.person, size: 44))),
          const SizedBox(height: 12),
          ValueListenableBuilder<String>(
              valueListenable: Store.userName,
              builder: (_, n, __) => Center(child: TextButton.icon(onPressed: _rename, icon: const Icon(Icons.edit, size: 16), label: Text(n, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))))),
          const SizedBox(height: 16),
          ValueListenableBuilder<List<Appt>>(
              valueListenable: Store.appts,
              builder: (_, l, __) => ListTile(leading: const Icon(Icons.event), title: const Text('My appointments'), subtitle: Text('${l.length} scheduled'), trailing: const Icon(Icons.chevron_right), onTap: () => widget.onTab(2))),
          SwitchListTile(secondary: const Icon(Icons.alarm), title: const Text('Appointment reminders'), value: _remind, onChanged: (v) { setState(() => _remind = v); snack(context, v ? 'Reminders on' : 'Reminders off'); }),
          ValueListenableBuilder<bool>(
              valueListenable: Store.dark,
              builder: (_, d, __) => SwitchListTile(secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Dark mode'), value: d, onChanged: (v) { Store.dark.value = v; Store.save(); })),
          const Divider(),
          ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () async {
                if (await confirm(context, 'Log out?', 'You can log back in anytime. Your appointments stay saved.', 'Log out') && context.mounted) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                }
              }),
        ]),
      );
}