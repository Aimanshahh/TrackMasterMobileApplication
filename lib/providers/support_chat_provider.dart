import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:track_master/models/chat/chat_message_model.dart';
import 'package:track_master/services/firebase_messaging_service.dart';
import 'package:track_master/services/support_chat_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';

enum SupportChatStatus { loading, ready, error }

/// State + polling for the support live chat screen.
///
/// Created by the screen (not globally) so that polling lives exactly as long
/// as the screen is on stack: timer is cancelled on dispose and while the app
/// is backgrounded, and restarted on resume.
class SupportChatProvider extends ChangeNotifier with WidgetsBindingObserver {
  SupportChatProvider() {
    WidgetsBinding.instance.addObserver(this);
    _listenForPush();
    loadInitial();
  }

  static const String _tag = 'SupportChatProvider';
  static const Duration _pollInterval = Duration(seconds: 12);

  final SupportChatService _service = SupportChatService.instance;

  /// Oldest first. The UI renders it reversed (newest at the bottom).
  final List<ChatMessageModel> _messages = <ChatMessageModel>[];
  final Set<int> _ids = <int>{};

  SupportChatStatus status = SupportChatStatus.loading;
  String? errorMessage;
  bool isSending = false;

  int _lastId = 0;
  bool _polling = false;
  bool _disposed = false;
  Timer? _timer;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;

  List<ChatMessageModel> get messages => List.unmodifiable(_messages);
  bool get isEmpty => _messages.isEmpty;

  // ─── Loading ───────────────────────────────────────────────────────────────

  Future<void> loadInitial() async {
    status = SupportChatStatus.loading;
    errorMessage = null;
    _safeNotify();
    try {
      final ChatThreadResponse res = await _service.fetchThread(afterId: 0);
      _messages.clear();
      _ids.clear();
      _lastId = 0;
      _merge(res);
      status = SupportChatStatus.ready;
      _startTimer();
    } on AppException catch (e) {
      errorMessage = e.message;
      status = SupportChatStatus.error;
    } catch (e) {
      AppLogger.e('[$_tag] loadInitial failed: $e');
      errorMessage = 'Something went wrong. Please try again.';
      status = SupportChatStatus.error;
    }
    _safeNotify();
  }

  /// Fetches only messages newer than [_lastId]. Safe to call any time.
  Future<void> poll() async {
    if (_polling || _disposed || status != SupportChatStatus.ready) return;
    _polling = true;
    try {
      final ChatThreadResponse res =
          await _service.fetchThread(afterId: _lastId);
      if (_merge(res)) _safeNotify();
    } catch (e) {
      // Background polls fail silently; the next tick retries.
      AppLogger.w('[$_tag] poll failed: $e');
    } finally {
      _polling = false;
    }
  }

  /// Appends only unseen messages (matched by id). Returns true if changed.
  bool _merge(ChatThreadResponse res) {
    bool changed = false;
    for (final ChatMessageModel m in res.messages) {
      if (_ids.add(m.id)) {
        _messages.add(m);
        changed = true;
      }
    }
    _messages.sort((a, b) => a.id.compareTo(b.id));
    if (res.lastId > _lastId) _lastId = res.lastId;
    return changed;
  }

  // ─── Sending ───────────────────────────────────────────────────────────────

  /// Returns null on success, or an error message to show.
  Future<String?> send(String raw) async {
    final String text = raw.trim();
    if (text.isEmpty || isSending) return null;
    if (text.length > SupportChatService.maxMessageLength) {
      return 'Message is too long (max '
          '${SupportChatService.maxMessageLength} characters).';
    }

    isSending = true;
    _safeNotify();
    try {
      final ChatMessageModel sent = await _service.sendMessage(text);
      if (_ids.add(sent.id)) {
        _messages.add(sent);
        _messages.sort((a, b) => a.id.compareTo(b.id));
      }
      if (status != SupportChatStatus.ready) status = SupportChatStatus.ready;
      isSending = false;
      _safeNotify();
      _startTimer();
      unawaited(poll()); // sync right away
      return null;
    } on AppException catch (e) {
      isSending = false;
      _safeNotify();
      return e.message;
    } catch (e) {
      AppLogger.e('[$_tag] send failed: $e');
      isSending = false;
      _safeNotify();
      return 'Message could not be sent. Please try again.';
    }
  }

  // ─── Polling timer / lifecycle ─────────────────────────────────────────────

  void _startTimer() {
    _timer?.cancel();
    if (_disposed) return;
    _timer = Timer.periodic(_pollInterval, (_) => poll());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (status == SupportChatStatus.ready) {
        poll();
        _startTimer();
      }
    } else if (state == AppLifecycleState.paused) {
      _stopTimer();
    }
  }

  // ─── FCM ───────────────────────────────────────────────────────────────────

  void _listenForPush() {
    bool isChat(RemoteMessage m) => m.data['type'] == 'support_chat';
    final FirebaseMessagingService fcm = FirebaseMessagingService.instance;
    _onMessageSub = fcm.onMessage.listen((m) {
      if (isChat(m)) poll();
    });
    _onOpenedSub = fcm.onMessageOpenedApp.listen((m) {
      if (isChat(m)) poll();
    });
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimer();
    _onMessageSub?.cancel();
    _onOpenedSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
