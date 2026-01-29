class BillCategories {
  static const List<String> categories = [
    'Accommodation',
    'ICU',
    'Surgery',
    'Consultation',
    'Pharmacy',
    'Diagnostics',
    'Lab Tests',
    'Radiology',
    'Anesthesia',
    'Nursing',
    'Emergency',
    'Physiotherapy',
    'Ambulance',
    'Maternity',
    'Pediatric',
    'Dental',
    'Ophthalmology',
    'Cardiology',
    'Orthopedic',
    'Other',
  ];
  
  static String getIcon(String category) {
    switch (category.toLowerCase()) {
      case 'accommodation':
        return '🏥';
      case 'icu':
        return '🚨';
      case 'surgery':
        return '⚕️';
      case 'consultation':
        return '👨‍⚕️';
      case 'pharmacy':
        return '💊';
      case 'diagnostics':
        return '🔬';
      case 'lab tests':
        return '🧪';
      case 'radiology':
        return '📷';
      case 'anesthesia':
        return '💉';
      case 'nursing':
        return '👩‍⚕️';
      case 'emergency':
        return '🚑';
      case 'physiotherapy':
        return '🏃';
      case 'ambulance':
        return '🚐';
      case 'maternity':
        return '👶';
      case 'pediatric':
        return '🧒';
      case 'dental':
        return '🦷';
      case 'ophthalmology':
        return '👁️';
      case 'cardiology':
        return '❤️';
      case 'orthopedic':
        return '🦴';
      default:
        return '📋';
    }
  }
}
