import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/property_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_shell.dart';
import 'services/auth_service.dart';
import 'widgets/app_logo.dart';
import 'l10n/app_strings.dart';
import 'state/data_changes.dart';
import 'state/locale_controller.dart';

class BrokerVaultApp extends StatelessWidget {
  const BrokerVaultApp({super.key, required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => PropertyRepository()),
        ChangeNotifierProvider(create: (_) => DataChanges()),
        ChangeNotifierProvider.value(value: localeController),
      ],
      child: Consumer<LocaleController>(
        builder: (context, lc, _) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: lc.locale,
          supportedLocales: AppStrings.supported,
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const AuthGate(),
        ),
      ),
    );
  }
}

/// Shows Login or the main app depending on Firebase auth state.
/// Firebase caches the session, so this works offline after first login.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authChanges,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.g,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppLogo(size: 120),
                  SizedBox(height: 28),
                  CircularProgressIndicator(color: Colors.white),
                ],
              ),
            ),
          );
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();
        // Key by uid so switching accounts rebuilds everything cleanly.
        return HomeShell(key: ValueKey(user.uid), user: user);
      },
    );
  }
}
