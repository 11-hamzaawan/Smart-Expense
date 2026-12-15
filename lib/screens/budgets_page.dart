import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/database.dart';
import '../models/budget.dart';
import '../models/transaction.dart';
import '../widgets/common.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  final String _currentMonthYear = DateFormat('yyyy-MM').format(DateTime.now());
  List<BudgetItem> _budgets = [];
  List<FinanceTransaction> _transactions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final budgets = await FinanceRepository.instance.getBudgets(_currentMonthYear);
    final txs = await FinanceRepository.instance.getTransactions();
    if (mounted) {
      setState(() {
        _budgets = budgets;
        _transactions = txs;
        _isLoading = false;
      });
    }
  }

  void _showAddEditBudgetDialog({BudgetItem? item}) {
    final limitController = TextEditingController(text: item?.monthlyLimit != null ? item!.monthlyLimit.toString() : '');
    String selectedCategory = item?.category ?? PWCategory.expenseCategories.first;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Set Category Budget' : 'Edit Budget'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: PWCategory.expenseCategories.map((cat) {
                      return DropdownMenuItem(value: cat, child: Text(cat));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<String>(
                    valueListenable: currencyNotifier,
                    builder: (context, symbol, child) {
                      return TextField(
                        controller: limitController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Monthly Limit ($symbol)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final limit = double.tryParse(limitController.text.trim()) ?? 0.0;
                if (limit > 0) {
                  final budgetItem = BudgetItem(
                    id: item?.id,
                    category: selectedCategory,
                    monthlyLimit: limit,
                    monthYear: _currentMonthYear,
                  );
                  await FinanceRepository.instance.upsertBudget(budgetItem);
                  if (mounted) Navigator.of(context).pop();
                  _loadData();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: PWColors.forest, foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Map<String, double> spentMap = {};
    for (var tx in _transactions) {
      if (tx.type == 'expense') {
        final txMonthYear = DateFormat('yyyy-MM').format(tx.date);
        if (txMonthYear == _currentMonthYear) {
          spentMap[tx.category] = (spentMap[tx.category] ?? 0) + tx.amount;
        }
      }
    }

    double totalBudgetLimit = _budgets.fold(0.0, (sum, b) => sum + b.monthlyLimit);
    double totalSpent = spentMap.values.fold(0.0, (sum, val) => sum + val);

    return ValueListenableBuilder<String>(
      valueListenable: currencyNotifier,
      builder: (context, symbol, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Budgets (${PWFormatters.monthName(DateTime.parse('$_currentMonthYear-01'))})', style: const TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: PWColors.forest,
            foregroundColor: PWColors.paper,
            actions: [
              IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: () => _showAddEditBudgetDialog(),
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [PWColors.forest, PWColors.muted],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Monthly Budget',
                              style: TextStyle(color: PWColors.sage, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  PWFormatters.money(totalSpent),
                                  style: const TextStyle(color: PWColors.paper, fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Limit: ${PWFormatters.money(totalBudgetLimit)}',
                                  style: const TextStyle(color: PWColors.cream, fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: totalBudgetLimit > 0 ? (totalSpent / totalBudgetLimit).clamp(0.0, 1.0) : 0.0,
                              backgroundColor: PWColors.paper.withOpacity(0.2),
                              color: totalSpent > totalBudgetLimit ? PWColors.coral : PWColors.gold,
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Category Budgets',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: PWColors.ink),
                      ),
                      const SizedBox(height: 12),
                      _budgets.isEmpty
                          ? const EmptyStateCard(
                              title: 'No Budgets Set',
                              subtitle: 'Tap the + button to set category spending limits.',
                              icon: Icons.account_balance_wallet_rounded,
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _budgets.length,
                              itemBuilder: (context, index) {
                                final budget = _budgets[index];
                                final spent = spentMap[budget.category] ?? 0.0;
                                final ratio = budget.monthlyLimit > 0 ? spent / budget.monthlyLimit : 0.0;
                                final color = PWCategory.getColor(budget.category);
                                final isOver = spent > budget.monthlyLimit;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(PWCategory.getIcon(budget.category), color: color, size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                budget.category,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                            ],
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, size: 18),
                                            onPressed: () => _showAddEditBudgetDialog(item: budget),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Spent: ${PWFormatters.money(spent)}',
                                            style: TextStyle(
                                              color: isOver ? PWColors.coral : Colors.grey.shade700,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            'Limit: ${PWFormatters.money(budget.monthlyLimit)}',
                                            style: TextStyle(color: Colors.grey.shade600),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: ratio.clamp(0.0, 1.0),
                                        backgroundColor: color.withOpacity(0.15),
                                        color: isOver ? PWColors.coral : color,
                                        minHeight: 8,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
