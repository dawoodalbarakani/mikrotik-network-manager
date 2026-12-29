import 'dart:async';

import 'package:flutter/material.dart';

import '../features/routers/domain/repositories/router_credential_store.dart';
import '../features/routers/domain/repositories/router_repository.dart';
import '../features/routers/presentation/view_models/router_management_view_model.dart';
import '../l10n/generated/app_localizations.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';
import 'theme/app_theme.dart';

class MikroTikManagerApp extends StatefulWidget {
  const MikroTikManagerApp({
    required this.routerRepository,
    required this.routerCredentialStore,
    super.key,
  });

  final RouterRepository routerRepository;
  final RouterCredentialStore routerCredentialStore;

  @override
  State<MikroTikManagerApp> createState() => _MikroTikManagerAppState();
}

class _MikroTikManagerAppState extends State<MikroTikManagerApp> {
  late final RouterManagementViewModel _routerViewModel;

  @override
  void initState() {
    super.initState();
    _routerViewModel = RouterManagementViewModel(
      widget.routerRepository,
      widget.routerCredentialStore,
    );
    unawaited(_routerViewModel.loadRouters());
  }

  @override
  void dispose() {
    _routerViewModel.dispose();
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
        routerViewModel: _routerViewModel,
      ),
    );
  }
}
