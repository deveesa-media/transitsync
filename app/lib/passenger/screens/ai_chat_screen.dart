import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'dart:math' as math;

import '../../core/motion/motion_tokens.dart';
import '../../core/models/map_journey.dart';
import '../../core/models/transit_data.dart';
import '../../core/models/trip.dart';
import '../../core/providers/journey_planner_provider.dart';
import '../../core/providers/nearby_stations_provider.dart';
import '../../core/services/journey_planner.dart';
import '../../core/services/carbon_service.dart';
import '../../core/utils/arabic_normalize.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/station_name_label.dart';
import '../../theme/app_theme.dart';
import '../../services/ai_service.dart';
import '../../services/transit_assistant_nlu.dart';

const _assistantStopWords = <String>{
  'from',
  'the',
  'to',
  'with',
  'trip',
  'route',
  'cheapest',
  'cheap',
  'affordable',
  'budget',
  'fastest',
  'fast',
  'quick',
  'quickly',
  'quickest',
  'journey',
  'station',
  'nearest',
  'closest',
  'my',
  'me',
  'vers',
  'nach',
  'von',
  'proche',
  'trajet',
  'fahrt',
  'günstig',
  'schnell',
  'de',
  'depuis',
  'je',
  'veux',
  'aller',
  'ich',
  'will',
  'la',
  'plus',
  'rapide',
  'rapidement',
  'moins',
  'cher',
  'bon',
  'marche',
  'billig',
  'gunstig',
  'green',
  'vert',
  'grun',
  'من',
  'الى',
  'الي',
  'لمحطه',
  'لمحطة',
  'محطه',
  'محطة',
  'رحله',
  'رحلة',
  'ارخص',
  'أرخص',
  'اسرع',
  'أسرع',
  'رخيص',
  'رخيصة',
  'بسرعة',
  'بسرعه',
  'سريع',
  'سريعة',
  'اقتصادي',
};

CustomTransitionPage<void> aiChatPage({required GoRouterState state}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: const AiChatScreen(),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          child,
    );

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key, this.aiService});

  final AiService? aiService;

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  late final AiService _aiService;
  final _controller = TextEditingController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  final Set<String> _reportedArrivalScheduleIds = {};
  final Set<String> _reportedDelayScheduleIds = {};
  final Set<String> _reportingScheduleIds = {};
  ({String fromId, String toId})? _lastRoute;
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.aiChatStartRequired)));
      return;
    }
    await _submitQuestion(
      context.l10n.aiChatRouteEndpoints(from, to),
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
    final firstContextIndex = _messages.length > 2 ? _messages.length - 2 : 0;
    final conversationContext = _messages
        .skip(firstContextIndex)
        .map(
          (message) => AiConversationMessage(
            text: message.text,
            isUser: message.isUser,
            route: message.route,
          ),
        )
        .toList(growable: false);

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
      final localAnswer = await _answerLocalTripQuestion(question);
      if (localAnswer != null) {
        if (!mounted) return;
        setState(() => _messages.add(localAnswer));
        _scrollToEnd();
        return;
      }
      final response = await _aiService.askRoute(
        question,
        conversationContext: conversationContext,
      );
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(text: _assistantText(response), route: response),
        );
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
          _ChatMessage(text: context.l10n.aiChatServerResponseUnreadable),
        ),
      );
      _scrollToEnd();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _messages.add(_ChatMessage(text: error.toString())));
      _scrollToEnd();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<_ChatMessage?> _answerLocalTripQuestion(String question) async {
    final normalizedQuestion = normalizeArabic(question);
    final isReverse = RegExp(
      r'\b(reverse|return|back|vice versa|zuruck|zurück|retour)\b|العكس|الرجوع|ارجع',
    ).hasMatch(normalizedQuestion);
    final isNearest = RegExp(
      r'\b(nearest|closest|near me)\b|اقرب|الأقرب|proche|nahe',
    ).hasMatch(normalizedQuestion);
    final isRouteQuestion =
        isReverse ||
        isNearest ||
        TransitAssistantNlu.intentFor(question) ==
            TransitAssistantIntent.route ||
        RegExp(
          r'\b(trip|route|from|to|cheap|cheapest|affordable|budget|fast|fastest|quick|quickly|journey|de|depuis)\b|رحله|رحلة|من |الى |إلى |ارخص|أرخص|اسرع|أسرع|رخيص|بسرعه|بسرعة|سريع|اقتصادي|trajet|fahrt|itineraire|itinéraire|plus rapide|moins cher',
        ).hasMatch(normalizedQuestion);
    if (!isRouteQuestion) return null;

    final planner = await ref.read(journeyPlannerProvider.future);
    if (!mounted) return null;
    final l10n = context.l10n;
    final previousRoute = _lastRoute;
    if (isReverse && previousRoute != null) {
      final plan = planner.findRoute(
        TripQuery(fromId: previousRoute.toId, toId: previousRoute.fromId),
      );
      if (plan == null || plan.legs.isEmpty) {
        return _ChatMessage(text: l10n.aiChatNoFinalRoute);
      }
      _lastRoute = (fromId: previousRoute.toId, toId: previousRoute.fromId);
      return _localJourneyMessage(
        planner,
        plan,
        previousRoute.toId,
        previousRoute.fromId,
      );
    }

    if (isNearest) {
      var position = ref.read(nearbyStationsProvider).position;
      if (position == null) {
        await ref.read(nearbyStationsProvider.notifier).locate();
        if (!mounted) return null;
        position = ref.read(nearbyStationsProvider).position;
      }
      if (position == null) {
        return _ChatMessage(text: l10n.aiChatNearestUnavailable);
      }
      final currentPosition = position;
      final candidates =
          planner.dataset.stations
              .where((station) => station.hasCoordinates)
              .toList()
            ..sort((first, second) {
              final firstDistance = _distanceMeters(
                currentPosition.latitude,
                currentPosition.longitude,
                first.lat,
                first.lng,
              );
              final secondDistance = _distanceMeters(
                currentPosition.latitude,
                currentPosition.longitude,
                second.lat,
                second.lng,
              );
              return firstDistance.compareTo(secondDistance);
            });
      if (candidates.isEmpty) {
        return _ChatMessage(text: l10n.aiChatNearestUnavailable);
      }
      final station = candidates.first;
      final distance = _distanceMeters(
        currentPosition.latitude,
        currentPosition.longitude,
        station.lat,
        station.lng,
      ).round();
      return _ChatMessage(
        text: l10n.aiChatNearestStation(
          stationDisplayName(
            context,
            station.nameAr,
            fallbackName: station.nameEn,
          ),
          context.localizeDigits(distance.toString()),
        ),
      );
    }

    final mentions = _findStationMentions(question, planner.dataset.stations);
    if (mentions.length < 2) {
      final hasEndpointCue = RegExp(
        r'\b(from|to|vers|nach|von|à|a|de|depuis)\b|من|الى|إلى|لمحطه|لمحطة',
      ).hasMatch(normalizedQuestion);
      if (mentions.isEmpty && !hasEndpointCue) {
        return _ChatMessage(text: l10n.aiChatNeedRoute);
      }
      final suggestions = _closestStations(question, planner.dataset.stations)
          .take(3)
          .map((station) {
            return stationDisplayName(
              context,
              station.nameAr,
              fallbackName: station.nameEn,
            );
          })
          .join(', ');
      if (suggestions.isEmpty) {
        return _ChatMessage(text: l10n.aiChatNeedRoute);
      }
      return _ChatMessage(
        text: l10n.aiChatStationSuggestions(question, suggestions),
      );
    }

    final from = mentions.first;
    final to = mentions.last;
    final query = TripQuery(fromId: from.id, toId: to.id);
    final preference = TransitAssistantNlu.preferenceFor(question);
    final preferredCategory = switch (preference) {
      TransitAssistantPreference.fastest => JourneyParetoCategory.fastest,
      TransitAssistantPreference.cheapest => JourneyParetoCategory.cheapest,
      TransitAssistantPreference.fastAndCheap => JourneyParetoCategory.balanced,
      TransitAssistantPreference.greenest => null,
      null => null,
    };
    final preferredPlan = preference == TransitAssistantPreference.greenest
        ? _greenestPlan(planner.findParetoRoutes(query))
        : preferredCategory == null
        ? null
        : planner
              .findParetoRoutes(query)
              .where((option) => option.category == preferredCategory)
              .firstOrNull
              ?.plan;
    final plan = preferredPlan ?? planner.findRoute(query);
    if (plan == null || plan.legs.isEmpty) {
      return _ChatMessage(text: l10n.aiChatNoFinalRoute);
    }
    _lastRoute = (fromId: from.id, toId: to.id);
    final message = _localJourneyMessage(planner, plan, from.id, to.id);
    if (preference == null) return message;
    return _ChatMessage(
      text: '${message.text}\n${_assistantPreferenceText(preference)}',
      journeyPlan: message.journeyPlan,
      fromId: message.fromId,
      toId: message.toId,
    );
  }

  JourneyPlan? _greenestPlan(List<JourneyParetoOption> options) {
    const carbonService = CarbonService();
    JourneyParetoOption? bestOption;
    double? bestSavings;
    for (final option in options) {
      final savings = carbonService.estimatedJourneyCo2SavingsKg(option.plan);
      if (savings == null || !savings.isFinite) continue;
      if (bestSavings == null || savings > bestSavings) {
        bestOption = option;
        bestSavings = savings;
      }
    }
    return bestOption?.plan;
  }

  String _assistantPreferenceText(TransitAssistantPreference preference) {
    final language = context.langCode;
    return switch ((language, preference)) {
      ('ar', TransitAssistantPreference.fastest) => 'التفضيل: الأسرع',
      ('ar', TransitAssistantPreference.cheapest) => 'التفضيل: الأرخص',
      ('ar', TransitAssistantPreference.fastAndCheap) => 'التفضيل: سريع ورخيص',
      ('ar', TransitAssistantPreference.greenest) => 'التفضيل: الأقل انبعاثًا',
      ('fr', TransitAssistantPreference.fastest) =>
        'Préférence : le plus rapide',
      ('fr', TransitAssistantPreference.cheapest) =>
        'Préférence : le moins cher',
      ('fr', TransitAssistantPreference.fastAndCheap) =>
        'Préférence : rapide et économique',
      ('fr', TransitAssistantPreference.greenest) =>
        'Préférence : le plus écologique',
      ('de', TransitAssistantPreference.fastest) =>
        'Präferenz: schnellste Route',
      ('de', TransitAssistantPreference.cheapest) =>
        'Präferenz: günstigste Route',
      ('de', TransitAssistantPreference.fastAndCheap) =>
        'Präferenz: schnell und günstig',
      ('de', TransitAssistantPreference.greenest) =>
        'Präferenz: umweltfreundlichste Route',
      (_, TransitAssistantPreference.fastest) => 'Preference: fastest',
      (_, TransitAssistantPreference.cheapest) => 'Preference: cheapest',
      (_, TransitAssistantPreference.fastAndCheap) =>
        'Preference: fast + cheap',
      (_, TransitAssistantPreference.greenest) => 'Preference: greenest',
    };
  }

  _ChatMessage _localJourneyMessage(
    JourneyPlanner planner,
    JourneyPlan plan,
    String fromId,
    String toId,
  ) {
    final from = planner.station(fromId)!;
    final to = planner.station(toId)!;
    return _ChatMessage(
      text: context.l10n.aiChatRouteEndpoints(
        stationDisplayName(context, from.nameAr, fallbackName: from.nameEn),
        stationDisplayName(context, to.nameAr, fallbackName: to.nameEn),
      ),
      journeyPlan: plan,
      fromId: fromId,
      toId: toId,
    );
  }

  List<TransitStation> _findStationMentions(
    String question,
    List<TransitStation> stations,
  ) {
    final normalized = normalizeArabic(question);
    final exact = <({TransitStation station, int start, int end})>[];
    for (final place in TransitAssistantNlu.findPlaces(question)) {
      final canonicalName = normalizeArabic(place.name);
      for (final station in stations) {
        if (normalizeArabic(station.nameAr) == canonicalName ||
            normalizeArabic(station.nameEn) == canonicalName) {
          exact.add((station: station, start: place.start, end: place.end));
          break;
        }
      }
    }
    for (final station in stations) {
      for (final alias in [station.nameAr, station.nameEn]) {
        final candidate = normalizeArabic(alias);
        if (candidate.isEmpty) continue;
        final start = normalized.indexOf(candidate);
        if (start >= 0) {
          exact.add((
            station: station,
            start: start,
            end: start + candidate.length,
          ));
        }
      }
    }
    exact.sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : b.end.compareTo(a.end);
    });
    final matches = <TransitStation>[];
    final matchedStarts = <String, int>{};
    var end = -1;
    for (final match in exact) {
      if (match.start < end ||
          matches.any((station) => station.id == match.station.id)) {
        continue;
      }
      matches.add(match.station);
      matchedStarts[match.station.id] = match.start;
      end = match.end;
    }
    if (matches.length >= 2) return matches;

    final words = normalized
        .split(' ')
        .where((word) => word.length > 2 && !_assistantStopWords.contains(word))
        .toList();
    final fuzzy = <({TransitStation station, int score, int start})>[];
    for (final station in stations) {
      if (matches.any((match) => match.id == station.id)) continue;
      var best = 99;
      var bestStart = normalized.length;
      for (final alias in [station.nameAr, station.nameEn]) {
        for (final aliasWord in normalizeArabic(alias).split(' ')) {
          if (aliasWord.length < 3) continue;
          for (final word in words) {
            final distance = _levenshtein(aliasWord, word);
            final start = normalized.indexOf(word);
            if (distance < best || (distance == best && start < bestStart)) {
              best = distance;
              bestStart = start;
            }
          }
        }
      }
      if (best <= 2) {
        fuzzy.add((station: station, score: best, start: bestStart));
      }
    }
    fuzzy.sort((a, b) {
      final byScore = a.score.compareTo(b.score);
      return byScore != 0 ? byScore : a.start.compareTo(b.start);
    });
    if (matches.isNotEmpty && fuzzy.isNotEmpty) {
      final fuzzyMatch = fuzzy.first;
      final exactStart = matchedStarts[matches.first.id] ?? normalized.length;
      if (fuzzyMatch.start < exactStart) {
        matches.insert(0, fuzzyMatch.station);
      } else {
        matches.add(fuzzyMatch.station);
      }
    } else if (fuzzy.length >= 2) {
      final firstTwo = fuzzy.take(2).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
      matches.addAll(firstTwo.map((match) => match.station));
    }
    return matches;
  }

  List<TransitStation> _closestStations(
    String question,
    List<TransitStation> stations,
  ) {
    final words = normalizeArabic(question)
        .split(' ')
        .where(
          (word) => word.length > 2 && !_assistantStopWords.contains(word),
        );
    final ranked = <({TransitStation station, int score})>[];
    for (final station in stations) {
      var best = 99;
      for (final alias in [station.nameAr, station.nameEn]) {
        for (final aliasWord in normalizeArabic(alias).split(' ')) {
          for (final word in words) {
            final score = _levenshtein(aliasWord, word);
            if (score < best) best = score;
          }
        }
      }
      ranked.add((station: station, score: best));
    }
    ranked.sort((a, b) => a.score.compareTo(b.score));
    return ranked.map((item) => item.station).toList(growable: false);
  }

  String _assistantText(RouteChatResponse response) {
    final l10n = context.l10n;
    return switch (response.assistantReplyKind) {
      AssistantReplyKind.needRoute => l10n.aiChatNeedRoute,
      AssistantReplyKind.singlePlace => l10n.aiChatSinglePlaceDestination(
        response.destination ?? '',
      ),
      AssistantReplyKind.currentPlaceNeedsDestination =>
        l10n.aiChatCurrentPlaceNeedsDestination(response.origin ?? ''),
      AssistantReplyKind.needDestination => l10n.aiChatNeedDestination(
        response.origin ?? '',
      ),
      AssistantReplyKind.clarifyFareOrTime => l10n.aiChatClarifyFareOrTime,
      AssistantReplyKind.nearestLocationRequired =>
        l10n.aiChatNearestLocationRequired,
      AssistantReplyKind.nearestStation => l10n.aiChatNearestStation(
        response.nearestStationName ?? '',
        context.localizeDigits(
          response.nearestDistanceMeters?.toString() ?? '',
        ),
      ),
      AssistantReplyKind.nearestUnavailable => l10n.aiChatNearestUnavailable,
      AssistantReplyKind.lineStatusUnavailable =>
        l10n.aiChatLineStatusUnavailable,
      null => response.reply,
    };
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
    animationStyle: AnimationStyle.noAnimation,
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
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appBarColor = AppColors.scaffoldDark;
    final appBarForeground = AppColors.textOnScaffoldDark;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.aiChatTitle),
        leading: IconButton(
          tooltip: context.l10n.navigationBack,
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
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
                    decoration: InputDecoration(
                      labelText: context.l10n.fromLabel,
                      hintText: context.l10n.aiChatFromHint,
                      prefixIcon: const Icon(Icons.trip_origin),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('ai-chat-to'),
                    controller: _toController,
                    textDirection: Directionality.of(context),
                    textInputAction: TextInputAction.go,
                    onSubmitted: (_) => _sendRouteFromFields(),
                    decoration: InputDecoration(
                      labelText: context.l10n.toLabel,
                      hintText: context.l10n.aiChatToHint,
                      prefixIcon: const Icon(Icons.flag_outlined),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const ValueKey('ai-chat-route-submit'),
                    onPressed: _sending ? null : _sendRouteFromFields,
                    icon: const Icon(Icons.route_outlined),
                    label: Text(context.l10n.aiChatRouteButton),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      ActionChip(
                        chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                        label: Text(context.l10n.aiChatQuickNearest),
                        onPressed: _sending
                            ? null
                            : () => _submitQuestion(
                                context.l10n.aiChatQuickNearest,
                              ),
                      ),
                      ActionChip(
                        chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                        label: Text(context.l10n.aiChatQuickCheapest),
                        onPressed: _sending
                            ? null
                            : () => _submitQuestion(
                                context.l10n.aiChatQuickCheapest,
                              ),
                      ),
                      ActionChip(
                        chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                        label: Text(context.l10n.aiChatQuickFastest),
                        onPressed: _sending
                            ? null
                            : () => _submitQuestion(
                                context.l10n.aiChatQuickFastest,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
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
                          decoration: InputDecoration(
                            hintText: context.l10n.aiChatQuestionHint,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        key: const ValueKey('ai-chat-send'),
                        tooltip: context.l10n.aiChatSendQuestion,
                        onPressed: _sending ? null : _send,
                        icon: const Icon(Icons.send),
                      ),
                    ],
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
  const _ChatMessage({
    required this.text,
    this.isUser = false,
    this.route,
    this.journeyPlan,
    this.fromId,
    this.toId,
  });

  final String text;
  final bool isUser;
  final RouteChatResponse? route;
  final JourneyPlan? journeyPlan;
  final String? fromId;
  final String? toId;
}

int _levenshtein(String first, String second) {
  final firstRunes = first.runes.toList(growable: false);
  final secondRunes = second.runes.toList(growable: false);
  var previous = List<int>.generate(secondRunes.length + 1, (index) => index);
  for (var i = 0; i < firstRunes.length; i++) {
    final current = List<int>.filled(secondRunes.length + 1, 0);
    current[0] = i + 1;
    for (var j = 0; j < secondRunes.length; j++) {
      final cost = firstRunes[i] == secondRunes[j] ? 0 : 1;
      current[j + 1] = math
          .min(
            math.min(current[j] + 1, previous[j + 1] + 1),
            previous[j] + cost,
          )
          .toInt();
    }
    previous = current;
  }
  return previous.last;
}

double _distanceMeters(
  double firstLatitude,
  double firstLongitude,
  double secondLatitude,
  double secondLongitude,
) {
  const earthRadiusMeters = 6371000.0;
  final latitudeDelta = _radians(secondLatitude - firstLatitude);
  final longitudeDelta = _radians(secondLongitude - firstLongitude);
  final haversine =
      math.pow(math.sin(latitudeDelta / 2), 2) +
      math.cos(_radians(firstLatitude)) *
          math.cos(_radians(secondLatitude)) *
          math.pow(math.sin(longitudeDelta / 2), 2);
  return (earthRadiusMeters *
          2 *
          math.atan2(math.sqrt(haversine), math.sqrt(1 - haversine)))
      .toDouble();
}

double _radians(double degrees) => degrees * math.pi / 180;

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
                if (message.journeyPlan != null &&
                    message.fromId != null &&
                    message.toId != null)
                  _LocalJourneySummary(
                    plan: message.journeyPlan!,
                    fromId: message.fromId!,
                    toId: message.toId!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LocalJourneySummary extends StatelessWidget {
  const _LocalJourneySummary({
    required this.plan,
    required this.fromId,
    required this.toId,
  });

  final JourneyPlan plan;
  final String fromId;
  final String toId;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.decimalPattern(context.langCode);
    final fare = plan.totalPriceEgp == null
        ? context.l10n.priceNotAvailable
        : formatter.format(plan.totalPriceEgp);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.journeyTotalPrice(fare)),
          Text(context.l10n.aiChatDurationLabel(plan.totalMinutes)),
          Text(context.l10n.aiChatTransfersLabel(plan.legs.length - 1)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push(
              Uri(
                path: '/search/results',
                queryParameters: {'from': fromId, 'to': toId},
              ).toString(),
            ),
            icon: const Icon(Icons.route_outlined),
            label: Text(context.l10n.aiChatRouteButton),
          ),
        ],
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
          if (route.origin != null && route.destination != null)
            Text(
              context.l10n.aiChatRouteEndpoints(
                route.origin!,
                route.destination!,
              ),
              style: Theme.of(context).textTheme.titleSmall,
            ),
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
                Chip(
                  chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                  label: Text(
                    context.l10n.aiChatStationsCount(route.stationsCount!),
                  ),
                ),
              if (route.durationMin != null)
                Chip(
                  chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                  label: Text(
                    context.l10n.aiChatDurationLabel(route.durationMin!),
                  ),
                ),
              if (route.transfers != null)
                Chip(
                  chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                  label: Text(
                    context.l10n.aiChatTransfersLabel(route.transfers!),
                  ),
                ),
            ],
          ),
          if (route.routeFound &&
              route.steps.isEmpty &&
              route.transfers == null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(context.l10n.aiChatRouteDetailsUnavailable),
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
                        context.l10n.aiChatLineLabel(step.line),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        context.l10n.aiChatRouteLeg(step.from, step.to),
                        softWrap: true,
                      ),
                      Text(context.l10n.aiChatStationsOnLeg(step.stations)),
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
                context.l10n.aiChatShowRouteOnMap,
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
  'bus' => context.l10n.transportBus,
  _ => mode,
};
