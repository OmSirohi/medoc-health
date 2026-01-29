import 'package:intl/intl.dart';

class Formatters {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );
  
  static final _dateFormat = DateFormat('dd MMM yyyy');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final _shortDateFormat = DateFormat('dd/MM/yyyy');
  
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }
  
  static String date(DateTime date) {
    return _dateFormat.format(date);
  }
  
  static String dateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }
  
  static String shortDate(DateTime date) {
    return _shortDateFormat.format(date);
  }
  
  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 7) {
      return _dateFormat.format(dateTime);
    } else if (difference.inDays > 1) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inHours > 1) {
      return '${difference.inHours} hours ago';
    } else if (difference.inHours == 1) {
      return '1 hour ago';
    } else if (difference.inMinutes > 1) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
  
  static String claimIdShort(String claimId) {
    if (claimId.length > 8) {
      return claimId.substring(0, 8).toUpperCase();
    }
    return claimId.toUpperCase();
  }
}
