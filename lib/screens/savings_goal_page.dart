import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/database.dart';
import '../widgets/common.dart';

class SavingsGoalPage extends StatefulWidget {
  const SavingsGoalPage({Key? key}) : super(key: key);

  @override
  State<SavingsGoalPage> createState() => _SavingsGoalPageState();
}

class _SavingsGoalPageState extends State<SavingsGoalPage> {
  List<SavingsGoal> _goals = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final goals = await FinanceRepository.instance.getSavingsGoals();
    if (mounted) {
      setState(() {
        _goals = goals;
        _isLoading = false;
      });
    }
  }

  void _showAddEditGoalDialog({SavingsGoal? goal}) {
    final titleController = TextEditingController(text: goal?.title ?? '');
    final targetController = TextEditingController(
      text: goal?.targetAmount != null ? goal!.targetAmount.toString() : '',
    );
    final currentController = TextEditingController(
      text: goal?.currentAmount != null ? goal!.currentAmount.toString() : '0',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(goal == null ? 'New Savings Goal' : 'Edit Savings Goal'),
          content: ValueListenableBuilder<String>(
            valueListenable: currencyNotifier,
            builder: (context, symbol, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Goal Title',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: targetController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Target Amount ($symbol)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: currentController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Current Saved ($symbol)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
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
                final title = titleController.text.trim();
                final target = double.tryParse(targetController.text.trim()) ?? 0.0;
                final current = double.tryParse(currentController.text.trim()) ?? 0.0;

                if (title.isNotEmpty && target > 0) {
                  final newGoal = SavingsGoal(
                    id: goal?.id,
                    title: title,
                    targetAmount: target,
                    currentAmount: current,
                  );
                  if (goal == null) {
                    await FinanceRepository.instance.insertSavingsGoal(newGoal);
                  } else {
                    await FinanceRepository.instance.updateSavingsGoal(newGoal);
                  }
                  if (mounted) Navigator.of(context).pop();
                  _loadGoals();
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

  void _showDepositDialog(SavingsGoal goal) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Funds to ${goal.title}'),
          content: ValueListenableBuilder<String>(
            valueListenable: currencyNotifier,
            builder: (context, symbol, child) {
              return TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Deposit Amount ($symbol)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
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
                final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                if (amount > 0) {
                  final updated = goal.copyWith(currentAmount: goal.currentAmount + amount);
                  await FinanceRepository.instance.updateSavingsGoal(updated);
                  if (mounted) Navigator.of(context).pop();
                  _loadGoals();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
              child: const Text('Deposit'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: currencyNotifier,
      builder: (context, symbol, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Savings Goals', style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: PWColors.forest,
            foregroundColor: PWColors.paper,
            actions: [
              IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: () => _showAddEditGoalDialog(),
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadGoals,
                  child: _goals.isEmpty
                      ? const EmptyStateCard(
                          title: 'No Savings Goals',
                          subtitle: 'Set a goal like a vacation or emergency fund.',
                          icon: Icons.account_balance_wallet_rounded,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _goals.length,
                          itemBuilder: (context, index) {
                            final goal = _goals[index];
                            final progress = goal.targetAmount > 0 ? (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0) : 0.0;
                            final isComplete = goal.currentAmount >= goal.targetAmount;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 8,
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
                                          CircleAvatar(
                                            backgroundColor: PWColors.gold.withOpacity(0.2),
                                            child: const Icon(Icons.account_balance_wallet_rounded, color: PWColors.gold),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            goal.title,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                          ),
                                        ],
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (val) {
                                          if (val == 'edit') {
                                            _showAddEditGoalDialog(goal: goal);
                                          } else if (val == 'delete') {
                                            if (goal.id != null) {
                                              FinanceRepository.instance.deleteSavingsGoal(goal.id!);
                                              _loadGoals();
                                            }
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(value: 'edit', child: Text('Edit Goal')),
                                          const PopupMenuItem(value: 'delete', child: Text('Delete Goal')),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Saved: ${PWFormatters.money(goal.currentAmount)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isComplete ? Colors.green.shade700 : PWColors.forest,
                                        ),
                                      ),
                                      Text(
                                        'Target: ${PWFormatters.money(goal.targetAmount)}',
                                        style: TextStyle(color: Colors.grey.shade600),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: PWColors.sage.withOpacity(0.2),
                                    color: isComplete ? Colors.green : PWColors.gold,
                                    minHeight: 10,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _showDepositDialog(goal),
                                      icon: const Icon(Icons.add_rounded, size: 18),
                                      label: const Text('Deposit Money'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: PWColors.forest.withOpacity(0.1),
                                        foregroundColor: PWColors.forest,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
        );
      },
    );
  }
}
