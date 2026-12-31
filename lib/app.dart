import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:clock/clock.dart';

import 'core/monetize/fullscreen_ads.dart';
import 'core/monetize/paywall.dart';

import 'core/l10n/strings.dart';
import 'core/state/app_state.dart';
import 'data/app_spec.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_page.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key, required this.state});
  final AppState state;
  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  bool _resumed = true;
  DateTime? _backgroundAt;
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
    final resumed = state == AppLifecycleState.resumed;
    if (!resumed) _backgroundAt = clock.now();
    if (resumed && !_resumed && _backgroundAt != null) {
      FullscreenAds.maybeShowAppOpen(clock.now().difference(_backgroundAt!));
    }
    _resumed = resumed;
  }
  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final locale = state.locale;
        return MaterialApp(
          title: spec.name(locale.languageCode),
          debugShowCheckedModeBanner: false,
          theme: buildTheme(spec),
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          // The plural: the list includes the widgets and cupertino delegates
          // as well as the material one. With the material delegate alone plus
          // the English-only DefaultWidgetsLocalizations, the framework throws
          // "locale ar is not supported by all of its localization delegates"
          // on the Arabic boot - the language most of these apps open in.
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            return Directionality(
              textDirection:
                  locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _FirstRunGate(state: state),
        );
      },
    );
  }
}

class _FirstRunGate extends StatefulWidget {
  const _FirstRunGate({required this.state});
  final AppState state;

  @override
  State<_FirstRunGate> createState() => _FirstRunGateState();
}

class _FirstRunGateState extends State<_FirstRunGate> {
  DateTime? _lastBack;
  @override
  void initState() {
    super.initState();
    if (!widget.state.onboarded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  Future<void> _show() async {
    final lang = widget.state.lang;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(t('disclaimer', lang), maxLines: 2, overflow: TextOverflow.ellipsis),
        content: SingleChildScrollView(child: Text(spec.disclaimer(lang))),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t('understood', lang)),
          ),
        ],
      ),
    );
    await widget.state.completeOnboarding();
    if (mounted) await showPaywall(context, lang: widget.state.lang);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          final now = clock.now();
          if (_lastBack != null &&
              now.difference(_lastBack!) < const Duration(seconds: 2)) {
            SystemNavigator.pop();
            return;
          }
          _lastBack = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t('exit_again', widget.state.lang)),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: HomePage(state: widget.state),
      );
}
