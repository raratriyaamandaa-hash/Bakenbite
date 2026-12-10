import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/finance_provider.dart';
import 'theme/app_theme.dart';
import 'screens/customer_home_screen.dart';
import 'services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await ApiService.restoreToken();

  runApp(const BakeNBiteApp());
}

class BakeNBiteApp extends StatelessWidget {
  const BakeNBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FinanceProvider(),
      child: MaterialApp(
        title: "Bake N' Bite",
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const CustomerHomeScreen(),
      ),
    );
  }
}
