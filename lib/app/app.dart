import 'package:flutter/material.dart';
import '../features/dashboard/presentation/view_models/dashboard_view_model.dart';
import '../features/dashboard/presentation/views/dashboard_page.dart';
import '../l10n/generated/app_localizations.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';
import 'theme/app_theme.dart';

class MikroTikManagerApp extends StatefulWidget {
  const MikroTikManagerApp({super.key});
  @override
  State<MikroTikManagerApp> createState() => _MikroTikManagerAppState();
}

class _MikroTikManagerAppState extends State<MikroTikManagerApp> {
  late final DashboardViewModel _dashboardViewModel;

  @override
  void initState() {
    super.initState();
    _dashboardViewModel = DashboardViewModel();
  }

  @override
  void dispose() {
    _dashboardViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MikroTik Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: AppRoutes.dashboard,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(
        settings,
        dashboardViewModel: _dashboardViewModel,
      ),
    );
  }
}
