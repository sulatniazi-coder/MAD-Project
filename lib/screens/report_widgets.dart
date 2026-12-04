import 'package:flutter/material.dart';
import '../main.dart';
import '../models/report.dart';

const List<String> kCategories = [
  'Personal Items',
  'Documents',
  'Electronics',
  'Clothing',
  'Accessories',
  'Study Items',
  'Other',
];

Color typeColor(String type) => type == 'Lost' ? primaryColor : foundColor;

class ReportTile extends StatelessWidget {
  final Report report;
  final VoidCallback onTap;
  const ReportTile({super.key, required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = typeColor(report.type);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Hero(
          tag: 'report-${report.id}',
          child: CircleAvatar(
            backgroundColor: c.withOpacity(0.12),
            child: Icon(
                report.type == 'Lost'
                    ? Icons.search_off
                    : Icons.inventory_2_outlined,
                color: c),
          ),
        ),
        title: Text(report.title,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration:
                    report.resolved ? TextDecoration.lineThrough : null)),
        subtitle: Text(
            '${report.type} • ${report.category}\n${report.location} • ${formatDate(report.date)}'),
        isThreeLine: true,
        trailing: report.resolved
            ? const Chip(
                label: Text('Resolved', style: TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact)
            : const Icon(Icons.arrow_forward_ios, size: 14),
      ),
    );
  }
}
