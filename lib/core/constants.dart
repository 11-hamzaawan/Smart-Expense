import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(false);
final ValueNotifier<String> currencyNotifier = ValueNotifier<String>('Rs. ');

class PWColors {
  static const Color forest = Color(0xFF0F382C);
  static const Color forestDark = Color(0xFF08211A);
  static const Color muted = Color(0xFF537367);
  static const Color coral = Color(0xFFD9534F);
  static const Color gold = Color(0xFFD99B26);
  static const Color sage = Color(0xFF7AA897);
  static const Color cream = Color(0xFFF9F7F2);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1C2D27);
  
  static const Color darkBackground = Color(0xFF0D1814);
  static const Color darkSurface = Color(0xFF162620);
}

class PWFormatters {
  static String money(double amount) {
    final symbol = currencyNotifier.value;
    final formatter = NumberFormat.currency(symbol: symbol, decimalDigits: 2);
    return formatter.format(amount);
  }

  static String dateLabel(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String monthName(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }
}

class PWCategory {
  static const List<String> expenseCategories = [
    'Food',
    'Meat & Grocery',
    'Shopping',
    'Bills',
    'Education',
    'Medical',
    'Transport',
    'Housing',
    'Entertainment',
    'Other'
  ];

  static const List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Other'
  ];

  static const List<String> transferCategories = [
    'Transfer',
    'Savings',
    'Bank Transfer',
    'Other'
  ];

  static IconData getIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'meat & grocery':
        return Icons.restaurant_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'education':
        return Icons.school_rounded;
      case 'medical':
        return Icons.medical_services_rounded;
      case 'transport':
        return Icons.directions_car_rounded;
      case 'housing':
        return Icons.home_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'transfer':
      case 'bank transfer':
        return Icons.swap_horiz_rounded;
      case 'savings':
        return Icons.account_balance_wallet_rounded;
      case 'salary':
        return Icons.account_balance_wallet_rounded;
      case 'freelance':
        return Icons.work_rounded;
      case 'investment':
        return Icons.trending_up_rounded;
      case 'gift':
        return Icons.card_giftcard_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  static Color getColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'meat & grocery':
        return PWColors.coral;
      case 'shopping':
        return Colors.purple;
      case 'bills':
        return Colors.blueAccent;
      case 'education':
        return Colors.indigo;
      case 'medical':
        return Colors.redAccent;
      case 'transport':
        return PWColors.gold;
      case 'housing':
        return PWColors.forest;
      case 'entertainment':
        return PWColors.sage;
      case 'transfer':
      case 'bank transfer':
      case 'savings':
        return PWColors.muted;
      case 'salary':
        return PWColors.forest;
      case 'freelance':
        return PWColors.sage;
      case 'investment':
        return PWColors.gold;
      case 'gift':
        return Colors.pinkAccent;
      default:
        return PWColors.muted;
    }
  }
}
