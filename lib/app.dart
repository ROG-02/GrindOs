// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'providers/sync_provider.dart';

class GrindOSApp extends ConsumerWidget {
  const GrindOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return _SyncLifecycleBridge(
      child: MaterialApp.router(
        title: 'GrindOS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: router,
      ),
    );
  }
}

class _SyncLifecycleBridge extends ConsumerStatefulWidget {
  const _SyncLifecycleBridge({required this.child});

  final Widget child;

  @override
  ConsumerState<_SyncLifecycleBridge> createState() =>
      _SyncLifecycleBridgeState();
}

class _SyncLifecycleBridgeState extends ConsumerState<_SyncLifecycleBridge>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(syncControllerProvider.notifier).syncOnForeground();
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
