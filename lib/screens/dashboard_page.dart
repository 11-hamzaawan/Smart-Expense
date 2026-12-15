import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../core/database.dart';
import '../models/transaction.dart';
import '../widgets/common.dart';
import 'transaction_form.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback? onViewAll;

  const DashboardPage({Key? key, this.onViewAll}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<FinanceTransaction> _transactions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final txs = await FinanceRepository.instance.getTransactions();
    if (mounted) {
      setState(() {
        _transactions = txs;
        _isLoading = false;
      });
    }
  }

  Future<void> _navigateToAddTransaction({String? type}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionForm(initialType: type),
      ),
    );
    if (result == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalIncome = 0;
    double totalExpense = 0;

    for (var tx in _transactions) {
      if (tx.type == 'income') {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }
    double balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.account_balance_wallet_rounded, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'PennyWise',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
            ),
          ],
        ),
        actions: [
          // Dark/Light Theme Toggle Switcher on Home Page
          ValueListenableBuilder<bool>(
            valueListenable: darkModeNotifier,
            builder: (context, isDark, child) {
              return IconButton(
                tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => RotationTransition(turns: anim, child: child),
                  child: Icon(
                    isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                    key: ValueKey<bool>(isDark),
                    color: isDark ? PWColors.gold : Colors.white,
                  ),
                ),
                onPressed: () async {
                  final newValue = !isDark;
                  darkModeNotifier.value = newValue;
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('dark_mode', newValue);
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadData,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  // Humanized Header Card
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [PWColors.forest, Color(0xFF1B5E4A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: PWColors.forest.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'TOTAL BALANCE',
                              style: TextStyle(
                                color: PWColors.sage,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Active Account',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ValueListenableBuilder<String>(
                          valueListenable: currencyNotifier,
                          builder: (context, symbol, child) {
                            return Text(
                              PWFormatters.money(balance),
                              style: TextStyle(
                                color: balance < 0 ? PWColors.coral : PWColors.paper,
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildInfoItem(
                                'Total Income',
                                PWFormatters.money(totalIncome),
                                Icons.arrow_downward_rounded,
                                Colors.greenAccent,
                              ),
                              Container(height: 28, width: 1, color: Colors.white24),
                              _buildInfoItem(
                                'Total Expenses',
                                PWFormatters.money(totalExpense),
                                Icons.arrow_upward_rounded,
                                PWColors.coral,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Quick Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _navigateToAddTransaction(type: 'income'),
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                          label: const Text('Add Income', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _navigateToAddTransaction(type: 'expense'),
                          icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
                          label: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: PWColors.coral,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Section Title & View All
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Activity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          if (widget.onViewAll != null) {
                            widget.onViewAll!();
                          } else if (_transactions.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('No transactions to view yet!')),
                            );
                          } else {
                            _navigateToAddTransaction();
                          }
                        },
                        icon: const Icon(Icons.chevron_right_rounded, size: 18),
                        label: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  _transactions.isEmpty
                      ? const EmptyStateCard(
                          title: 'No Transactions Recorded',
                          subtitle: 'Tap Add Income or Add Expense to log your first record.',
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _transactions.length > 5 ? 5 : _transactions.length,
                          itemBuilder: (context, index) {
                            final tx = _transactions[index];
                            return TransactionTile(
                              transaction: tx,
                              onTap: () async {
                                final res = await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TransactionForm(transaction: tx),
                                  ),
                                );
                                if (res == true) _loadData();
                              },
                              onDelete: () async {
                                if (tx.id != null) {
                                  await FinanceRepository.instance.deleteTransaction(tx.id!);
                                  _loadData();
                                }
                              },
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoItem(String label, String amount, IconData icon, Color color) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: PWColors.sage, fontSize: 11, fontWeight: FontWeight.w500),
            ),
            Text(
              amount,
              style: const TextStyle(
                color: PWColors.paper,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
