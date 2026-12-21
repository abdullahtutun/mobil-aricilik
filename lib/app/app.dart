import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobil_arici/app/router.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/app_language.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/core/l10n/language_provider.dart';
import 'package:mobil_arici/features/voice/presentation/widgets/voice_hotkey_scope.dart';

class App extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(appearance),
      darkTheme: AppTheme.dark(appearance),
      themeMode: AppTheme.themeMode(appearance),
      locale: ref.watch(languageProvider).locale,
      localeListResolutionCallback: resolveAppLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      // Bildirim ve klavye açıkken dışına dokunulunca kapanır.
      // Kulaklık ya da ses tuşuyla sesli komut (ayar açıksa).
      builder: (context, child) => VoiceHotkeyScope(
        child: KeyboardDismissArea(
          child: SnackBarDismissArea(
            child: SystemBarsSafeArea(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}
