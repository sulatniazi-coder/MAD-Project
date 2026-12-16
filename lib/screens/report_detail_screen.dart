import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../main.dart';
import '../models/report.dart';
import 'report_form_screen.dart';
import 'report_widgets.dart';

class ReportDetailScreen extends StatefulWidget {
  final Report report;
  const ReportDetailScreen({super.key, required this.report});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late Report _report = widget.report;
  bool _changed = false;

  bool get _isOwner =>
      _report.ownerEmail == DatabaseHelper.instance.currentUser?['email'];

  Future<void> _toggleResolved() async {
    final updated = _report.copyWith(resolved: !_report.resolved);
    await DatabaseHelper.instance.updateReport(updated);
    if (!mounted) return;
    setState(() {
      _report = updated;
      _changed = true;
    });
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      slideRoute(ReportFormScreen(type: _report.type, existing: _report)),
    );
    if (saved == true) {
      final all = await DatabaseHelper.instance.getReports();
      if (!mounted) return;
      setState(() {
        _report = all.firstWhere((r) => r.id == _report.id);
        _changed = true;
      });
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete report?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseHelper.instance.deleteReport(_report.id);
    if (mounted) Navigator.pop(context, true);
  }

  Widget _row(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(value,
            style: const TextStyle(fontSize: 16, color: Colors.black87)),
      );

  @override
  Widget build(BuildContext context) {
    final c = typeColor(_report.type);
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: Scaffold(
        appBar: AppBar(title: Text('${_report.type} Item')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Hero(
                tag: 'report-${_report.id}',
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: c.withOpacity(0.12),
                  child: Icon(
                      _report.type == 'Lost'
                          ? Icons.search_off
                          : Icons.inventory_2_outlined,
                      size: 44,
                      color: c),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(_report.title,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            if (_report.resolved)
              const Center(
                  child: Chip(
                      label: Text('Resolved'),
                      avatar: Icon(Icons.check_circle, size: 18))),
            const SizedBox(height: 12),
            Card(
              child: Column(children: [
                _row(Icons.category_outlined, 'Category', _report.category),
                _row(Icons.description_outlined, 'Description',
                    _report.description),
                _row(Icons.location_on_outlined, 'Location', _report.location),
                _row(Icons.calendar_today_outlined, 'Date',
                    formatDate(_report.date)),
                _row(Icons.person_outline, 'Reported by', _report.ownerName),
              ]),
            ),
            const SizedBox(height: 16),
            if (_isOwner) ...[
              ElevatedButton.icon(
                onPressed: _toggleResolved,
                icon: Icon(_report.resolved ? Icons.undo : Icons.check),
                label: Text(_report.resolved ? 'Reopen' : 'Mark as resolved'),
              ),
              OutlinedButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit')),
              TextButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete')),
            ] else
              Card(
                child: ListTile(
                  leading: const Icon(Icons.mail_outline, color: primaryColor),
                  title: const Text('Contact the reporter'),
                  subtitle: Text(_report.ownerEmail),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
