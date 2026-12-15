import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/transaction.dart';
import '../models/budget.dart';

class SavingsGoal {
  final int? id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final String? icon;

  SavingsGoal({
    this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'icon': icon,
    };
  }

  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      id: map['id'] as int?,
      title: map['title'] as String,
      targetAmount: (map['targetAmount'] as num).toDouble(),
      currentAmount: (map['currentAmount'] as num).toDouble(),
      icon: map['icon'] as String?,
    );
  }

  SavingsGoal copyWith({
    int? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    String? icon,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      icon: icon ?? this.icon,
    );
  }
}

class FinanceRepository with ChangeNotifier {
  static final FinanceRepository instance =
  FinanceRepository._internal();

  FinanceRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get _userId {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Please login first.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _transactionsRef =>
      _firestore.collection('users').doc(_userId).collection('transactions');

  CollectionReference<Map<String, dynamic>> get _budgetsRef =>
      _firestore.collection('users').doc(_userId).collection('budgets');

  CollectionReference<Map<String, dynamic>> get _savingsGoalsRef =>
      _firestore.collection('users').doc(_userId).collection('savingsGoals');

  int _newId() {
    return DateTime.now().microsecondsSinceEpoch;
  }

  // TRANSACTIONS

  Future<int> insertTransaction(FinanceTransaction tx) async {
    final newId = tx.id ?? _newId();

    final newTx = tx.copyWith(id: newId);

    await _transactionsRef.doc(newId.toString()).set(newTx.toMap());

    notifyListeners();
    return newId;
  }

  Future<List<FinanceTransaction>> getTransactions() async {
    final snapshot = await _transactionsRef
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return FinanceTransaction.fromMap(doc.data());
    }).toList();
  }

  Future<int> updateTransaction(FinanceTransaction tx) async {
    if (tx.id == null) return 0;

    await _transactionsRef
        .doc(tx.id.toString())
        .set(tx.toMap());

    notifyListeners();
    return 1;
  }

  Future<int> deleteTransaction(int id) async {
    final doc = _transactionsRef.doc(id.toString());
    final snapshot = await doc.get();

    if (!snapshot.exists) return 0;

    await doc.delete();

    notifyListeners();
    return 1;
  }

  // BUDGETS

  Future<int> upsertBudget(BudgetItem budget) async {
    final existing = await _budgetsRef
        .where('category', isEqualTo: budget.category)
        .where('monthYear', isEqualTo: budget.monthYear)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      final updated = budget.copyWith(
        id: (doc.data()['id'] as num?)?.toInt(),
      );

      await doc.reference.set(updated.toMap());

      notifyListeners();
      return updated.id ?? 1;
    }

    final newId = budget.id ?? _newId();
    final newBudget = budget.copyWith(id: newId);

    await _budgetsRef.doc(newId.toString()).set(newBudget.toMap());

    notifyListeners();
    return newId;
  }

  Future<List<BudgetItem>> getBudgets(String monthYear) async {
    final snapshot = await _budgetsRef
        .where('monthYear', isEqualTo: monthYear)
        .get();

    return snapshot.docs.map((doc) {
      return BudgetItem.fromMap(doc.data());
    }).toList();
  }

  // SAVINGS GOALS

  Future<int> insertSavingsGoal(SavingsGoal goal) async {
    final newId = goal.id ?? _newId();
    final newGoal = goal.copyWith(id: newId);

    await _savingsGoalsRef.doc(newId.toString()).set(newGoal.toMap());

    notifyListeners();
    return newId;
  }

  Future<List<SavingsGoal>> getSavingsGoals() async {
    final snapshot = await _savingsGoalsRef.get();

    return snapshot.docs.map((doc) {
      return SavingsGoal.fromMap(doc.data());
    }).toList();
  }

  Future<int> updateSavingsGoal(SavingsGoal goal) async {
    if (goal.id == null) return 0;

    final doc = _savingsGoalsRef.doc(goal.id.toString());
    final snapshot = await doc.get();

    if (!snapshot.exists) return 0;

    await doc.set(goal.toMap());

    notifyListeners();
    return 1;
  }

  Future<int> deleteSavingsGoal(int id) async {
    final doc = _savingsGoalsRef.doc(id.toString());
    final snapshot = await doc.get();

    if (!snapshot.exists) return 0;

    await doc.delete();

    notifyListeners();
    return 1;
  }

  // CLEAR USER DATA

  Future<void> clearAllData() async {
    final collections = [
      _transactionsRef,
      _budgetsRef,
      _savingsGoalsRef,
    ];

    for (final collection in collections) {
      final snapshot = await collection.get();

      for (var i = 0; i < snapshot.docs.length; i += 500) {
        final batch = _firestore.batch();
        final end = (i + 500 < snapshot.docs.length)
            ? i + 500
            : snapshot.docs.length;

        for (final doc in snapshot.docs.sublist(i, end)) {
          batch.delete(doc.reference);
        }

        await batch.commit();
      }
    }

    notifyListeners();
  }
}

class MemoryStore extends FinanceRepository {
  static final MemoryStore instance = MemoryStore._internal();

  MemoryStore._internal() : super._internal();
}

class AppDatabase extends FinanceRepository {
  static final AppDatabase instance = AppDatabase._internal();

  AppDatabase._internal() : super._internal();
}