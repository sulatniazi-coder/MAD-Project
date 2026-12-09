import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../main.dart';
import '../models/report.dart';
import 'auth_screens.dart';
import 'report_detail_screen.dart';
import 'report_form_screen.dart';
import 'report_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  final _db = DatabaseHelper.instance;
  int _tab = 0;
  bool _loading = true;
  List<Report> _all = [];
  String _query = '';
  String _filter = 'All'; // All / Lost / Found

  String get _name => (_db.currentUser?['name'] ?? 'User') as String;
  String get _email => (_db.currentUser?['email'] ?? '') as String;
  List<Report> get _mine => _all.where((r) => r.ownerEmail == _email).toList();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final reports = await _db.getReports();
    if (!mounted) return;
    setState(() {
      _all = reports;
      _loading = false;
    });
  }

  Future<void> _openForm(String type) async {
    final saved =
        await Navigator.push<bool>(context, slideRoute(ReportFormScreen(type: type)));
    if (saved == true) _load();
  }

  Future<void> _openDetail(Report r) async {
    final changed =
        await Navigator.push<bool>(context, slideRoute(ReportDetailScreen(report: r)));
    if (changed == true) _load();
  }

  List<Report> _filtered() {
    return _all.where((r) {
      final matchesType = _filter == 'All' || r.type == _filter;
      final q = _query.toLowerCase();
      final matchesText = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q) ||
          r.location.toLowerCase().contains(q);
      return matchesType && matchesText;
    }).toList();
  }

  Future<void> _logout() async {
    await _db.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, slideRoute(const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_homePage(), _browsePage(), _myReportsPage(), _profilePage()];
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.travel_explore),
          SizedBox(width: 8),
          Text('FindIt', style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        actions: [
          IconButton(
              tooltip: 'Refresh',
              onPressed: _load,
              icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(
                      key: ValueKey(_tab), child: pages[_tab]),
                ),
        ),
      ),
      floatingActionButton: _tab == 2
          ? FloatingActionButton.extended(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              onPressed: () => _openForm('Lost'),
              icon: const Icon(Icons.add),
              label: const Text('New report'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryColor,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Browse'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: 'My Reports'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  // ---------- HOME ----------
  Widget _homePage() {
    final lost = _all.where((r) => r.type == 'Lost' && !r.resolved).length;
    final found = _all.where((r) => r.type == 'Found' && !r.resolved).length;
    final resolved = _all.where((r) => r.resolved).length;
    final recent = _all.take(3).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [primaryColor, Color(0xFF6685F0)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.waving_hand, size: 34, color: Colors.white),
                const SizedBox(height: 12),
                Text('Welcome, $_name!',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text(
                    'Lost something or found an item? '
                    'FindIt helps connect people with their belongings.',
                    style: TextStyle(color: Colors.white, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            _stat('Lost', lost, primaryColor),
            _stat('Found', found, foundColor),
            _stat('Resolved', resolved, Colors.orange),
          ]),
          const SizedBox(height: 24),
          const Text('What would you like to do?',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _featureCard('Report Lost', 'I lost an item',
                    Icons.search_off, const Color(0xFFEAF0FF), primaryColor,
                    () => _openForm('Lost'))),
            const SizedBox(width: 12),
            Expanded(
                child: _featureCard(
                    'Report Found',
                    'I found an item',
                    Icons.inventory_2_outlined,
                    const Color(0xFFE6F7EF),
                    foundColor,
                    () => _openForm('Found'))),
          ]),
          const SizedBox(height: 24),
          const Text('Recent reports',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            const Card(
                child: ListTile(
                    leading: Icon(Icons.info_outline, color: primaryColor),
                    title: Text('No reports yet'),
                    subtitle: Text('Be the first to report an item.')))
          else
            ...recent.map((r) => ReportTile(report: r, onTap: () => _openDetail(r))),
        ],
      ),
    );
  }

  Widget _stat(String label, int n, Color color) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(children: [
              Text('$n',
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      );

  Widget _featureCard(String title, String subtitle, IconData icon, Color bg,
      Color iconColor, VoidCallback onTap) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
          child: Column(children: [
            CircleAvatar(
                radius: 27,
                backgroundColor: bg,
                child: Icon(icon, color: iconColor, size: 28)),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ]),
        ),
      ),
    );
  }

  // ---------- BROWSE ----------
  Widget _browsePage() {
    final items = _filtered();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
                hintText: 'Search by name, category or location',
                prefixIcon: Icon(Icons.search)),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ['All', 'Lost', 'Found']
              .map((f) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ))
              .toList(),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('No matching reports found.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, i) => ReportTile(
                      report: items[i], onTap: () => _openDetail(items[i])),
                ),
        ),
      ],
    );
  }

  // ---------- MY REPORTS ----------
  Widget _myReportsPage() {
    final mine = _mine;
    if (mine.isEmpty) {
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
            'No saved reports yet.\nTap "New report" to create a lost or found report.',
            textAlign: TextAlign.center),
      ));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      itemCount: mine.length,
      itemBuilder: (_, i) {
        final r = mine[i];
        return Dismissible(
          key: ValueKey(r.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
                color: Colors.red, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) async {
            await _db.deleteReport(r.id);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('"${r.title}" deleted'),
              action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () async {
                    await _db.addReport(r);
                    _load();
                  }),
            ));
            _load();
          },
          child: ReportTile(report: r, onTap: () => _openDetail(r)),
        );
      },
    );
  }

  // ---------- PROFILE ----------
  Widget _profilePage() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
            radius: 45,
            backgroundColor: Color(0xFFEAF0FF),
            child: Icon(Icons.person, size: 50, color: primaryColor)),
        const SizedBox(height: 16),
        Center(
            child: Text(_name,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold))),
        Center(child: Text(_email)),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.assignment_outlined),
            title: const Text('My reports'),
            trailing: Text('${_mine.length}'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: const Text('Resolved'),
            trailing: Text('${_mine.where((r) => r.resolved).length}'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: _logout,
          ),
        ),
      ],
    );
  }
}
