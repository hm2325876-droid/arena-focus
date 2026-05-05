import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'presentation/router/app_router.dart';
import 'presentation/providers/retention_provider.dart';
import 'presentation/widgets/retention_popups.dart';

class FocusArenaApp extends ConsumerStatefulWidget {
  const FocusArenaApp({super.key});

  @override
  ConsumerState<FocusArenaApp> createState() => _FocusArenaAppState();
}

class _FocusArenaAppState extends ConsumerState<FocusArenaApp> {
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checked) {
      _checked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(retentionProvider.notifier).checkOnAppOpen();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final retention = ref.watch(retentionProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (retention.showComeback) {
        _showComeback(context);
      } else if (retention.showLoginReward) {
        _showLoginReward(context, retention);
      }
    });

    return MaterialApp.router(
      title: 'Focus Arena',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }

  void _showLoginReward(BuildContext context, RetentionState retention) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => LoginRewardPopup(
        streak: retention.loginStreak,
        xp: retention.loginRewardXP,
        onDismiss: () {
          ref.read(retentionProvider.notifier).dismissAll();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showComeback(BuildContext context) {
    final state = ref.read(retentionProvider);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ComebackPopup(
        xp: state.comebackXP,
        onDismiss: () {
          ref.read(retentionProvider.notifier).dismissAll();
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
