class Validators {
  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
  
  static String? positiveNumber(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    
    final parsed = double.tryParse(value);
    if (parsed == null) {
      return 'Please enter a valid number';
    }
    
    if (parsed <= 0) {
      return '$fieldName must be greater than 0';
    }
    
    return null;
  }
  
  static String? nonNegativeNumber(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    
    final parsed = double.tryParse(value);
    if (parsed == null) {
      return 'Please enter a valid number';
    }
    
    if (parsed < 0) {
      return '$fieldName cannot be negative';
    }
    
    return null;
  }
  
  static String? maxAmount(String? value, double max, [String fieldName = 'Amount']) {
    final baseError = positiveNumber(value, fieldName);
    if (baseError != null) return baseError;
    
    final parsed = double.parse(value!);
    if (parsed > max) {
      return '$fieldName cannot exceed ₹${max.toStringAsFixed(2)}';
    }
    
    return null;
  }
  
  static String? minLength(String? value, int minLength, [String fieldName = 'This field']) {
    if (value == null || value.length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }
  
  static String? uhid(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Patient ID (UHID) is required';
    }
    
    if (value.length < 4) {
      return 'Invalid UHID format';
    }
    
    return null;
  }
}
