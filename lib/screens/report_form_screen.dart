import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../main.dart';
import '../models/report.dart';
import 'report_widgets.dart';

/// Create a new report, or edit [existing].
class ReportFormScreen extends StatefulWidget {
  final String type;
  final Report? existing;
  const ReportFormScreen({super.key, required this.type, this.existing});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;
  late String _category;
  late DateTime _date;
  bool _saving = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _title = TextEditingController(text: r?.title ?? '');
    _description = TextEditingController(text: r?.description ?? '');
    _location = TextEditingController(text: r?.location ?? '');
    _category = r?.category ?? kCategories.first;
    _date = r?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final db = DatabaseHelper.instance;
    try {
      if (_editing) {
        await db.updateReport(widget.existing!.copyWith(
          title: _title.text.trim(),
          category: _category,
          description: _description.text.trim(),
          location: _location.text.trim(),
          date: _date,
        ));
      } else {
        await db.addReport(Report(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          type: widget.type,
          title: _title.text.trim(),
          category: _category,
          description: _description.text.trim(),
          location: _location.text.trim(),
          ownerEmail: db.currentUser!['email'] as String,
          ownerName: db.currentUser!['name'] as String,
          date: _date,
        ));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_editing ? 'Report updated' : 'Report saved')));
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.type.toLowerCase();
    return Scaffold(
      appBar: AppBar(
          title: Text(_editing ? 'Edit Report' : 'Report ${widget.type} Item')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(_editing ? 'Update your report' : 'Report a $label item',
                  style: const TextStyle(
                      fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Provide details to help identify the item.'),
              const SizedBox(height: 22),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                    labelText: 'Item Name',
                    prefixIcon: Icon(Icons.inventory_2_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter the item name'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_outlined)),
                items: kCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a description'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter the location'
                    : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                      labelText: 'Date ${widget.type.toLowerCase()}',
                      prefixIcon: const Icon(Icons.calendar_today_outlined)),
                  child: Text(formatDate(_date)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(_editing ? 'Save Changes' : 'Submit Report'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
