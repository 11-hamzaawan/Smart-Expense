import 'package:flutter_test/flutter_test.dart';
import 'package:pennywise/models/transaction.dart';
import 'package:pennywise/models/budget.dart';

void main() {
  group('PennyWise Model Tests', () {
    test('Transaction model test', () {
      final transaction = FinanceTransaction(
        title: 'Test Income',
        amount: 1000.0,
        date: DateTime(2026, 12, 15),
        category: 'Salary',
        type: 'income',
      );

      expect(transaction.title, 'Test Income');
      expect(transaction.amount, 1000.0);
      expect(transaction.category, 'Salary');
      expect(transaction.type, 'income');
    });

    test('Budget model test', () {
      final budget = BudgetItem(
        category: 'Food',
        monthlyLimit: 5000.0,
        monthYear: '2026-12',
      );

      expect(budget.category, 'Food');
      expect(budget.monthlyLimit, 5000.0);
      expect(budget.monthYear, '2026-12');
    });
  });
}