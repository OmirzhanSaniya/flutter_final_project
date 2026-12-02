import 'expense_category.dart';

// One payment inside one trip. Immutable, const, copyWith,
// fromJson / toJson round-trip — the same rules as Trip (R13 / R14).
class Expense {
  const Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  final String id; // MockAPI ids are strings; '' = not saved yet
  final String tripId; // the link to the collection item (Trip.id)
  final String title;
  final double amount; // USD, like the trip's budget; read as num
  final ExpenseCategory category;
  final DateTime date;
  final String? note; // optional

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'] as String,
    // MockAPI may send the id we stored as a number or as a string.
    tripId: '${json['tripId']}',
    title: json['title'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: ExpenseCategory.fromName(json['category'] as String?),
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String?,
  );

  /// The server assigns the id, so a new expense is sent without one.
  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'tripId': tripId,
    'title': title,
    'amount': amount,
    'category': category.name,
    'date': date.toIso8601String().substring(0, 10),
    'note': note,
  };

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
  }) => Expense(
    id: id ?? this.id,
    tripId: tripId,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    date: date ?? this.date,
    note: note ?? this.note,
  );

  @override
  bool operator ==(Object other) => other is Expense && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Expense($id $title $amount)';
}
