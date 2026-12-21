import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/plans/presentation/plan_providers.dart';

/// Ücretsiz planın bir sınırına gelindiğini söyleyen kart: kilit ikonu,
/// başlık, ne olacağı ve "Pro'yu incele". Planlar açıkken görünür; buton
/// yalnız bu yapıda satın alma kuruluysa çıkar.
class PlanLimitCard extends ConsumerWidget {
  const new({required this.title, required this.message, super.key});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canBuy = ref.watch(purchaseServiceProvider).available;
    return NoteCard(
      icon: Icons.lock_outline_rounded,
      title: title,
      message: message,
      child: canBuy
          ? BigButton(
              label: l10n.planSeePro,
              icon: Icons.workspace_premium_outlined,
              variant: BigButtonVariant.secondary,
              onPressed: () => unawaited(context.push(AppRoutes.plan)),
            )
          : null,
    );
  }
}
