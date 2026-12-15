class BudgetItem {
  final int? id;
  final String category;
  final double monthlyLimit;
  final String monthYear; // e.g., '2025-05'

  BudgetItem({
    this.id,
    required this.category,
    required this.monthlyLimit,
    required this.monthYear,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'monthlyLimit': monthlyLimit,
      'monthYear': monthYear,
    };
  }

  factory BudgetItem.fromMap(Map<String, dynamic> map) {
    return BudgetItem(
      id: map['id'] as int?,
      category: map['category'] as String,
      monthlyLimit: (map['monthlyLimit'] as num).toDouble(),
      monthYear: map['monthYear'] as String,
    );
  }

  BudgetItem copyWith({
    int? id,
    String? category,
    double? monthlyLimit,
    String? monthYear,
  }) {
    return BudgetItem(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      monthYear: monthYear ?? this.monthYear,
    );
  }
}
