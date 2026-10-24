import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/models/event_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/providers/alerts_provider.dart';
import 'package:track_master/providers/nav_bar_provider.dart';
import 'package:track_master/screens/notifications/components/notifications_card.dart';

/// Shows the FULL alert history (newest first).
///
/// - History is never filtered by the "seen" watermark.
/// - Alerts newer than the watermark at the moment the screen becomes visible
///   get an unread dot; the watermark is then advanced.
/// - Works for both entry points: the bottom-bar tab and a pushed route.
class NotificationsList extends StatefulWidget {
  const NotificationsList({super.key});

  @override
  State<NotificationsList> createState() => _NotificationsListState();
}

class _NotificationsListState extends State<NotificationsList> {
  /// Index of the Notifications tab inside the dashboard's bottom navigation.
  static const int _notificationsTabIndex = 3;

  bool _hasLoaded = false;
  NavBarProvider? _navBar;

  /// Events with an id above this were not yet seen when the screen opened.
  int _unreadAfterId = 0;

  @override
  void initState() {
    super.initState();
    // Always load once so the screen can never sit on the spinner,
    // regardless of how it was opened.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final navBar = context.read<NavBarProvider>();
    if (!identical(navBar, _navBar)) {
      _navBar?.removeListener(_onTabChanged);
      _navBar = navBar;
      _navBar!.addListener(_onTabChanged);
    }
  }

  void _onTabChanged() {
    if (_navBar?.isSelected == _notificationsTabIndex) {
      _load();
    }
  }

  /// True when the user can actually see this screen right now:
  /// either it was pushed as its own route, or its tab is selected.
  bool get _isVisibleNow {
    if (!mounted) return false;
    final route = ModalRoute.of(context);
    final bool pushedRoute = route != null && !route.isFirst;
    return pushedRoute || _navBar?.isSelected == _notificationsTabIndex;
  }

  Future<void> _load() async {
    if (!mounted) return;
    final alerts = context.read<AlertsProvider>();

    // fetchEvents has its own try/catch/finally, so it never throws.
    await alerts.fetchEvents();
    if (!mounted) return;

    if (_isVisibleNow) {
      // Read the watermark AFTER the fetch (it may have been reset for a new
      // account) but BEFORE marking seen, so the dots reflect this visit.
      final int watermark =
          SharedPreferenceService.instance.getLastSeenEventId();

      setState(() {
        _unreadAfterId = watermark;
        _hasLoaded = true;
      });

      await alerts.markAllCurrentEventsSeen();
    } else {
      // Loaded in the background (tab not open): show history later, but do
      // NOT mark anything as seen.
      setState(() => _hasLoaded = true);
    }
  }

  @override
  void dispose() {
    _navBar?.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<AlertsProvider>();

    if (!_hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    // Full history, newest first. Never filtered by the watermark.
    final List<EventModel> events = List<EventModel>.from(alerts.events)
      ..sort((a, b) => b.id.compareTo(a.id));

    if (events.isEmpty) {
      return Center(
        child: Text(
          alerts.errorMessage != null
              ? "Couldn't load notifications"
              : 'No Notifications',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: events.length,
      padding: const EdgeInsets.symmetric(vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final item = events[index];
        final bool isUnread = item.id > _unreadAfterId;

        return ListFadeSlideAnimation(
          index: index,
          child: Stack(
            children: [
              NotificationCard(
                event: item,
                onDelete: () =>
                    context.read<AlertsProvider>().deleteEvent(item.id),
              ),
              if (isUnread)
                Positioned(
                  top: 10,
                  right: 18,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}