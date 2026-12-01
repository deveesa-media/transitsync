import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/map_journey.dart';
import '../../core/utils/context_extensions.dart';
import '../../theme/app_theme.dart';
import '../../services/ai_service.dart';

CustomTransitionPage<void> aiChatPage({required GoRouterState state}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: const AiChatScreen(),
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final transition = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: transition,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(transition),
            child: child,
          ),
        );
      },
    );

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key, this.aiService});

  final AiService? aiService;

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  late final AiService _aiService;
  final _controller = TextEditingController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  final Set<String> _reportedArrivalScheduleIds = {};
  final Set<String> _reportedDelayScheduleIds = {};
  final Set<String> _reportingScheduleIds = {};
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _aiService = widget.aiService ?? AiService();
  }

  @override
  void dispose() {
    _controller.dispose();
    _fromController.dispose();
    _toController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() => _submitQuestion(_controller.text);

  Future<void> _sendRouteFromFields() async {
    final from = _fromController.text.trim();
    final to = _toController.text.trim();
    if (from.isEmpty || to.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب مدينة البداية والوجهة.')),
      );
      return;
    }
    await _submitQuestion(
      'من $from إلى $to',
      clearChatInput: false,
      clearRouteFields: true,
    );
  }

  Future<void> _submitQuestion(
    String rawQuestion, {
    bool clearChatInput = true,
    bool clearRouteFields = false,
  }) async {
    if (_sending) return;
    final question = rawQuestion.trim();
    if (question.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));
      if (clearChatInput) _controller.clear();
      if (clearRouteFields) {
        _fromController.clear();
        _toController.clear();
      }
      _sending = true;
    });
    _scrollToEnd();

    try {
      final response = await _aiService.askRoute(question);
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(text: response.reply, route: response));
      });
      _scrollToEnd();
    } on AiServiceException catch (error) {
      if (!mounted) return;
      setState(() => _messages.add(_ChatMessage(text: error.message)));
      _scrollToEnd();
    } on FormatException {
      if (!mounted) return;
      setState(
        () => _messages.add(
          const _ChatMessage(text: 'تعذر فهم رد الخادم. حاول مرة أخرى.'),
        ),
      );
      _scrollToEnd();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _reportActualArrival(String scheduleId) async {
    if (_reportedArrivalScheduleIds.contains(scheduleId) ||
        !_reportingScheduleIds.add(scheduleId)) {
      return;
    }
    setState(() {});
    try {
      await _aiService.reportActualArrival(scheduleId: scheduleId);
      if (!mounted) return;
      setState(() => _reportedArrivalScheduleIds.add(scheduleId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiArrivalReportSuccess)),
      );
    } on AiServiceException catch (error) {
      debugPrint('AI arrival report failed: ${error.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiArrivalReportFailure)),
      );
    } on FormatException catch (error) {
      debugPrint('AI arrival report response was invalid: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiArrivalReportFailure)),
      );
    } finally {
      _reportingScheduleIds.remove(scheduleId);
      if (mounted) setState(() {});
    }
  }

  Future<int?> _askDelayMinutes() => showDialog<int>(
    context: context,
    builder: (_) => const _DelayMinutesDialog(),
  );

  Future<void> _reportDelay(String scheduleId) async {
    if (_reportedDelayScheduleIds.contains(scheduleId) ||
        _reportingScheduleIds.contains(scheduleId)) {
      return;
    }
    final delayMinutes = await _askDelayMinutes();
    if (!mounted ||
        delayMinutes == null ||
        !_reportingScheduleIds.add(scheduleId)) {
      return;
    }
    setState(() {});
    try {
      await _aiService.reportDelay(
        scheduleId: scheduleId,
        delayMinutes: delayMinutes,
      );
      if (!mounted) return;
      setState(() => _reportedDelayScheduleIds.add(scheduleId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiDelayReportSuccess)),
      );
    } on AiServiceException catch (error) {
      debugPrint('AI delay report failed: ${error.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiArrivalReportFailure)),
      );
    } on FormatException catch (error) {
      debugPrint('AI delay report response was invalid: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiArrivalReportFailure)),
      );
    } finally {
      _reportingScheduleIds.remove(scheduleId);
      if (mounted) setState(() {});
    }
  }

  Widget _buildMessageBubble(_ChatMessage message) {
    final scheduleId = message.route?.scheduleId;
    return _MessageBubble(
      message: message,
      isArrivalReported:
          scheduleId != null &&
          _reportedArrivalScheduleIds.contains(scheduleId),
      isArrivalReporting:
          scheduleId != null && _reportingScheduleIds.contains(scheduleId),
      isDelayReported:
          scheduleId != null && _reportedDelayScheduleIds.contains(scheduleId),
      isDelayReporting:
          scheduleId != null && _reportingScheduleIds.contains(scheduleId),
      onReportArrival: scheduleId == null
          ? null
          : () => _reportActualArrival(scheduleId),
      onReportDelay: scheduleId == null ? null : () => _reportDelay(scheduleId),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appBarColor = isDark ? AppColors.scaffoldDark : AppColors.cardLight;
    final appBarForeground = isDark
        ? AppColors.textOnScaffoldDark
        : AppColors.textOnScaffoldLight;
    return Scaffold(
      appBar: AppBar(
        title: const Text('مساعد الرحلات'),
        toolbarHeight: kToolbarHeight,
        foregroundColor: appBarForeground,
        backgroundColor: appBarColor,
        iconTheme: IconThemeData(color: appBarForeground),
        titleTextStyle: AppTextStyles.appBarTitle(color: appBarForeground)
            .copyWith(fontSize: 18),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  const _MessageBubble(
                    message: _ChatMessage(
                      text:
                          '[AI تجريبي - Simulated] · Rule-Based\n'
                          'يستخدم تقارير التأخير الفعلية للمستخدمين، ولا يعرض '
                          'مواعيد أو مسارات غير موثقة.\n'
                          'اكتب سؤالك عن مسار المترو، مثل: '
                          'عايز اروح من الشهداء لمصر الجديدة',
                    ),
                  ),
                  for (final message in _messages) _buildMessageBubble(message),
                ],
              ),
            ),
            if (_sending) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('ai-chat-from'),
                    controller: _fromController,
                    textDirection: Directionality.of(context),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'من',
                      hintText: 'مدينة البداية',
                      prefixIcon: Icon(Icons.trip_origin),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('ai-chat-to'),
                    controller: _toController,
                    textDirection: Directionality.of(context),
                    textInputAction: TextInputAction.go,
                    onSubmitted: (_) => _sendRouteFromFields(),
                    decoration: const InputDecoration(
                      labelText: 'إلى',
                      hintText: 'مدينة الوجهة',
                      prefixIcon: Icon(Icons.flag_outlined),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const ValueKey('ai-chat-route-submit'),
                    onPressed: _sending ? null : _sendRouteFromFields,
                    icon: const Icon(Icons.route_outlined),
                    label: const Text('اعرض مسار الرحلة'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ai-chat-input'),
                      controller: _controller,
                      textDirection: Directionality.of(context),
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب سؤالك عن الرحلة',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const ValueKey('ai-chat-send'),
                    tooltip: 'إرسال السؤال',
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, this.isUser = false, this.route});

  final String text;
  final bool isUser;
  final RouteChatResponse? route;
}

class _DelayMinutesDialog extends StatefulWidget {
  const _DelayMinutesDialog();

  @override
  State<_DelayMinutesDialog> createState() => _DelayMinutesDialogState();
}

class _DelayMinutesDialogState extends State<_DelayMinutesDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final minutes = int.tryParse(_controller.text.trim());
    if (minutes == null || minutes < 1 || minutes > 1440) return;
    Navigator.of(context).pop(minutes);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.aiDelayReportTitle),
    content: TextField(
      key: const ValueKey('ai-delay-minutes'),
      controller: _controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: context.l10n.aiDelayMinutesLabel),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _submit,
        child: Text(context.l10n.aiReportSubmit),
      ),
    ],
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    this.isArrivalReported = false,
    this.isArrivalReporting = false,
    this.isDelayReported = false,
    this.isDelayReporting = false,
    this.onReportArrival,
    this.onReportDelay,
  });

  final _ChatMessage message;
  final bool isArrivalReported;
  final bool isArrivalReporting;
  final bool isDelayReported;
  final bool isDelayReporting;
  final VoidCallback? onReportArrival;
  final VoidCallback? onReportDelay;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final route = message.route;
    final messageColor = message.isUser
        ? colors.onPrimaryContainer
        : colors.onSurface;
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Align(
      alignment: message.isUser
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth < 640 ? screenWidth * 0.88 : 560,
        ),
        child: Card(
          elevation: 0,
          color: message.isUser
              ? colors.primaryContainer
              : colors.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.outlineVariant),
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message.text,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: messageColor),
                  softWrap: true,
                ),
                if (route != null &&
                    (route.routeFound || route.comparisonOptions.isNotEmpty))
                  _RouteSummary(
                    route: route,
                    isArrivalReported: isArrivalReported,
                    isArrivalReporting: isArrivalReporting,
                    isDelayReported: isDelayReported,
                    isDelayReporting: isDelayReporting,
                    onReportArrival: onReportArrival,
                    onReportDelay: onReportDelay,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteSummary extends StatelessWidget {
  const _RouteSummary({
    required this.route,
    required this.isArrivalReported,
    required this.isArrivalReporting,
    required this.isDelayReported,
    required this.isDelayReporting,
    required this.onReportArrival,
    required this.onReportDelay,
  });

  final RouteChatResponse route;
  final bool isArrivalReported;
  final bool isArrivalReporting;
  final bool isDelayReported;
  final bool isDelayReporting;
  final VoidCallback? onReportArrival;
  final VoidCallback? onReportDelay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (route.comparisonOptions.isNotEmpty) ...[
            Text(
              context.l10n.transportCompareTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final option in route.comparisonOptions)
              _TransportCompareCard(option: option),
            if (route.recommendedMode != null)
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    context.l10n.transportCompareRecommendation(
                      _transportModeName(context, route.recommendedMode!),
                      context.l10n.transportCompareReason,
                    ),
                  ),
                ),
              ),
          ],
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (route.stationsCount != null)
                Chip(label: Text('المحطات: ${route.stationsCount}')),
              if (route.durationMin != null)
                Chip(label: Text('المدة: ${route.durationMin} دقيقة')),
              if (route.transfers != null)
                Chip(label: Text('التبديل: ${route.transfers}')),
            ],
          ),
          for (final step in route.steps)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الخط ${step.line}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text('من ${step.from} إلى ${step.to}', softWrap: true),
                      Text('${step.stations} محطة'),
                    ],
                  ),
                ),
              ),
            ),
          if (route.durationNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                route.durationNote!,
                softWrap: true,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (route.scheduleId != null) ...[
            if (isArrivalReported)
              Text(context.l10n.aiArrivalReportSuccess)
            else
              OutlinedButton.icon(
                key: ValueKey('ai-arrival-report-${route.scheduleId}'),
                onPressed: isArrivalReporting ? null : onReportArrival,
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(context.l10n.aiArrivalReportButton),
              ),
            if (isDelayReported)
              Text(context.l10n.aiDelayReportSuccess)
            else
              OutlinedButton.icon(
                key: ValueKey('ai-delay-report-${route.scheduleId}'),
                onPressed: isDelayReporting ? null : onReportDelay,
                icon: const Icon(Icons.warning_amber_outlined),
                label: Text(context.l10n.aiDelayReportButton),
              ),
          ],
          if (route.steps.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => context.push<void>(
                '/map?metroOnly=true',
                extra: MapJourney(
                  segments: [
                    for (final step in route.steps)
                      MapJourneySegment(
                        fromName: step.from,
                        toName: step.to,
                        line: step.line,
                      ),
                  ],
                ),
              ),
              icon: Icon(
                Icons.map_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                'عرض المسار على الخريطة',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TransportCompareCard extends StatelessWidget {
  const _TransportCompareCard({required this.option});

  final TransportCompareOption option;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final departure = option.departureAt == null
        ? null
        : DateTime.tryParse(option.departureAt!)?.toLocal();
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _transportModeName(context, option.mode),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              option.fareAmount == null
                  ? l10n.transportCompareNoFare
                  : l10n.transportCompareFare(
                      option.fareAmount!.toStringAsFixed(2),
                      option.currency!,
                    ),
            ),
            Text(
              departure == null
                  ? l10n.transportCompareNoSchedule
                  : l10n.transportCompareDeparture(
                      DateFormat.Hm(context.langCode).format(departure),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String _transportModeName(BuildContext context, String mode) => switch (mode) {
  'train' => context.l10n.transportTrain,
  'microbus' => context.l10n.transportMicrobus,
  'bus' => context.l10n.transportBus,
  _ => mode,
};
