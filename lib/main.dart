import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'features/claims/data/models/claim_model.dart';
import 'features/claims/data/models/bill_model.dart';
import 'features/claims/data/models/advance_model.dart';
import 'features/claims/data/models/settlement_model.dart';
import 'features/claims/data/models/claim_status.dart';
import 'features/claims/data/models/status_history_model.dart';
import 'features/claims/data/repositories/claim_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive adapters
  Hive.registerAdapter(ClaimModelAdapter());
  Hive.registerAdapter(BillModelAdapter());
  Hive.registerAdapter(AdvanceModelAdapter());
  Hive.registerAdapter(SettlementModelAdapter());
  Hive.registerAdapter(ClaimStatusAdapter());
  Hive.registerAdapter(StatusHistoryModelAdapter());
  
  // Open claims box
  await Hive.openBox<ClaimModel>('claims');
  
  // Initialize seed data
  final repository = ClaimRepository();
  await repository.initializeSeedData();
  
  runApp(
    const ProviderScope(
      child: InsuranceClaimApp(),
    ),
  );
}

class InsuranceClaimApp extends ConsumerWidget {
  const InsuranceClaimApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'Insurance Claim Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
