import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/fake_call_ringer.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';

enum _FakeCallPhase { setup, countdown, incoming, active }

class FakeCallScreen extends ConsumerStatefulWidget {
  const FakeCallScreen({super.key});

  @override
  ConsumerState<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends ConsumerState<FakeCallScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _callerController;
  late final TextEditingController _delayController;
  late final FakeCallRinger _ringer;
  final _formKey = GlobalKey<FormState>();
  Timer? _countdownTimer;
  Timer? _ringVibrationTimer;
  Timer? _callTimer;
  _FakeCallPhase _phase = _FakeCallPhase.setup;
  int _remainingSeconds = 0;
  int _elapsedSeconds = 0;
  bool _missedInBackground = false;
  bool _backgroundNoticeVisible = false;
  bool _wentToBackground = false;
  bool _isRinging = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ringer = ref.read(fakeCallRingerProvider);
    final preferences = ref.read(preferencesServiceProvider);
    _callerController = TextEditingController(text: preferences.fakeCallName);
    _delayController = TextEditingController(
      text: preferences.fakeCallDelaySeconds.toString(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _stopRinging();
    _callTimer?.cancel();
    _callerController.dispose();
    _delayController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _wentToBackground = true;
      return;
    }

    _wentToBackground = false;
    if (!_missedInBackground) return;
    setState(() {
      _missedInBackground = false;
      _backgroundNoticeVisible = true;
    });
  }

  Future<void> _startCountdown() async {
    if (!_formKey.currentState!.validate()) return;
    final caller = _callerController.text.trim();
    final seconds = int.parse(_delayController.text.trim());
    final preferences = ref.read(preferencesServiceProvider);
    try {
      await preferences.setFakeCallName(caller);
      await preferences.setFakeCallDelaySeconds(seconds);
    } on StateError {
      if (mounted) setState(() => _saveError = context.l10n.fakeCallSaveError);
      return;
    }
    if (!mounted) return;

    setState(() {
      _saveError = null;
      _remainingSeconds = seconds;
      _phase = _FakeCallPhase.countdown;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _countdownTimer = null;
        _finishCountdown();
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _finishCountdown() {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    final inBackground =
        _wentToBackground ||
        lifecycleState == AppLifecycleState.inactive ||
        lifecycleState == AppLifecycleState.hidden ||
        lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.detached;
    if (inBackground) {
      setState(() {
        _phase = _FakeCallPhase.setup;
        _remainingSeconds = 0;
        _missedInBackground = true;
      });
      return;
    }
    setState(() => _phase = _FakeCallPhase.incoming);
    _startRinging();
  }

  void _startRinging() {
    if (_isRinging) return;
    _isRinging = true;
    unawaited(_vibrateSafely());
    unawaited(_playRingtoneSafely());
    _ringVibrationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_vibrateSafely());
    });
  }

  void _stopRinging() {
    if (!_isRinging && _ringVibrationTimer == null) return;
    _isRinging = false;
    _ringVibrationTimer?.cancel();
    _ringVibrationTimer = null;
    unawaited(_stopRingtoneSafely());
  }

  Future<void> _vibrateSafely() async {
    try {
      await _ringer.vibrate();
    } on Exception catch (error, stack) {
      logFakeCallRingerFailure('vibration', error, stack);
    }
  }

  Future<void> _playRingtoneSafely() async {
    try {
      await _ringer.startLoop();
    } on Exception catch (error, stack) {
      logFakeCallRingerFailure('ringtone', error, stack);
    }
  }

  Future<void> _stopRingtoneSafely() async {
    try {
      await _ringer.stop();
    } on Exception catch (error, stack) {
      logFakeCallRingerFailure('stopping ringtone', error, stack);
    }
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    setState(() {
      _remainingSeconds = 0;
      _phase = _FakeCallPhase.setup;
    });
  }

  void _answerCall() {
    _stopRinging();
    setState(() {
      _phase = _FakeCallPhase.active;
      _elapsedSeconds = 0;
    });
    unawaited(HapticFeedback.selectionClick());
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  void _closeCall() {
    _stopRinging();
    _callTimer?.cancel();
    _callTimer = null;
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final child = switch (_phase) {
      _FakeCallPhase.setup => _buildSetup(context),
      _FakeCallPhase.countdown => _buildCountdown(context),
      _FakeCallPhase.incoming => _buildIncoming(context),
      _FakeCallPhase.active => _buildActiveCall(context),
    };

    return Scaffold(
      body: Column(
        children: [
          if (_backgroundNoticeVisible)
            MaterialBanner(
              content: Text(context.l10n.fakeCallBackgroundNotice),
              actions: [
                TextButton(
                  onPressed: () =>
                      setState(() => _backgroundNoticeVisible = false),
                  child: Text(context.l10n.cancel),
                ),
              ],
            ),
          Expanded(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: AnimatedSwitcher(
                      duration: motion(context, MotionTokens.normal),
                      switchInCurve: MotionTokens.standardCurve,
                      child: KeyedSubtree(key: ValueKey(_phase), child: child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Icon(Icons.call_outlined, size: 64, color: context.colors.secondary),
          Text(
            l10n.fakeCallSetupTitle,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(l10n.fakeCallSetupHint, textAlign: TextAlign.center),
          TextFormField(
            key: const ValueKey('fake-call-name'),
            controller: _callerController,
            textCapitalization: TextCapitalization.words,
            decoration: appInputDecoration(context, l10n.fakeCallCallerName),
            validator: (value) => value == null || value.trim().isEmpty
                ? l10n.fakeCallNameRequired
                : null,
          ),
          TextFormField(
            key: const ValueKey('fake-call-delay'),
            controller: _delayController,
            keyboardType: TextInputType.number,
            decoration: appInputDecoration(
              context,
              l10n.fakeCallDelay,
            ).copyWith(helperText: l10n.fakeCallDelayRangeHint),
            validator: (value) {
              final seconds = int.tryParse(value?.trim() ?? '');
              return seconds == null || seconds < 1 || seconds > 3600
                  ? l10n.fakeCallDelayInvalid
                  : null;
            },
          ),
          if (_saveError != null)
            Text(
              _saveError!,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          FilledButton.icon(
            onPressed: _startCountdown,
            icon: const Icon(Icons.schedule),
            label: Text(l10n.fakeCallStart),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdown(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Icon(Icons.schedule, size: 72, color: context.colors.secondary),
        Text(
          l10n.fakeCallCountdown(_remainingSeconds),
          textAlign: TextAlign.center,
          style: context.text.headlineSmall,
          key: const ValueKey('fake-call-countdown-label'),
        ),
        OutlinedButton(onPressed: _cancelCountdown, child: Text(l10n.cancel)),
      ],
    );
  }

  Widget _buildIncoming(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xl,
      children: [
        CircleAvatar(
          radius: 54,
          backgroundColor: scheme.secondary,
          foregroundColor: scheme.onSecondary,
          child: const Icon(Icons.person_outline, size: 58),
        ),
        Text(
          _callerController.text.trim(),
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        Text(
          l10n.fakeCallIncoming,
          textAlign: TextAlign.center,
          style: context.text.titleLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _answerCall,
                icon: const Icon(Icons.call),
                label: Text(l10n.fakeCallAnswer),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                onPressed: _closeCall,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                icon: const Icon(Icons.call_end),
                label: Text(l10n.fakeCallDecline),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActiveCall(BuildContext context) {
    final l10n = context.l10n;
    final minutes = (_elapsedSeconds ~/ 60).toString();
    final seconds = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xl,
      children: [
        CircleAvatar(
          radius: 54,
          backgroundColor: context.colors.secondary,
          foregroundColor: context.colors.onSecondary,
          child: const Icon(Icons.person_outline, size: 58),
        ),
        Text(
          _callerController.text.trim(),
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        Text(
          l10n.fakeCallDuration('$minutes:$seconds'),
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        FilledButton.icon(
          onPressed: _closeCall,
          style: FilledButton.styleFrom(
            backgroundColor: context.colors.error,
            foregroundColor: context.colors.onError,
          ),
          icon: const Icon(Icons.call_end),
          label: Text(l10n.fakeCallEnd),
        ),
      ],
    );
  }
}
