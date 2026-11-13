class Report {
  final String id;
  final String type; // 'Lost' or 'Found'
  final String title;
  final String category;
  final String description;
  final String location;
  final String ownerEmail;
  final String ownerName;
  final DateTime date;
  final bool resolved;

  const Report({
    required this.id,
    required this.type,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    required this.ownerEmail,
    required this.ownerName,
    required this.date,
    this.resolved = false,
  });

  Report copyWith({
    String? title,
    String? category,
    String? description,
    String? location,
    DateTime? date,
    bool? resolved,
  }) {
    return Report(
      id: id,
      type: type,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      ownerEmail: ownerEmail,
      ownerName: ownerName,
      date: date ?? this.date,
      resolved: resolved ?? this.resolved,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'title': title,
        'category': category,
        'description': description,
        'location': location,
        'ownerEmail': ownerEmail,
        'ownerName': ownerName,
        'date': date.toIso8601String(),
        'resolved': resolved,
      };

  factory Report.fromMap(Map<String, dynamic> m) => Report(
        id: m['id'] as String,
        type: m['type'] as String,
        title: m['title'] as String,
        category: m['category'] as String,
        description: m['description'] as String,
        location: m['location'] as String,
        ownerEmail: m['ownerEmail'] as String,
        ownerName: (m['ownerName'] ?? 'User') as String,
        date: DateTime.parse(m['date'] as String),
        resolved: (m['resolved'] ?? false) as bool,
      );
}

String formatDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
