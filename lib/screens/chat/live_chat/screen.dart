import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/chat/chat_message_model.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/support_chat_provider.dart';
import 'package:track_master/services/support_chat_service.dart';
import 'package:track_master/utils/app_snackbar.dart';

/// Support & Services -> Live Chat. One-on-one chat with TrackMaster support.
class LiveChatScreen extends StatelessWidget {
  const LiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SupportChatProvider>(
      create: (_) => SupportChatProvider(),
      child: const _LiveChatView(),
    );
  }
}

class _LiveChatView extends StatefulWidget {
  const _LiveChatView();

  @override
  State<_LiveChatView> createState() => _LiveChatViewState();
}

class _LiveChatViewState extends State<_LiveChatView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final SupportChatProvider p = context.read<SupportChatProvider>();
    final String text = _controller.text;
    if (text.trim().isEmpty) return;
    final String? error = await p.send(text);
    if (!mounted) return;
    if (error != null) {
      AppSnackbar.error(context, error);
    } else {
      _controller.clear();
      if (_scroll.hasClients) _scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SupportChatProvider p = context.watch<SupportChatProvider>();

    return Scaffold(
      backgroundColor: AppColors.kAppBackground,
      appBar: AppBar(
        backgroundColor: AppColors.kAppBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: ZoomTapWidget(
          onTap: () => Nav.back(),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.kBlack,
            size: 20,
          ),
        ),
        title: Text(
          'chat_screen.live_chat'.tr(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.kBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildBody(p)),
            _InputBar(
              controller: _controller,
              sending: p.isSending,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(SupportChatProvider p) {
    switch (p.status) {
      case SupportChatStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.kPrimary),
        );
      case SupportChatStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded,
                    size: 40, color: AppColors.kgrey),
                const SizedBox(height: 12),
                Text(
                  p.errorMessage ?? 'chat_screen.load_error'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.kgreydark),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.kPrimary,
                    foregroundColor: AppColors.kWhite,
                  ),
                  onPressed: p.loadInitial,
                  child: Text('chat_screen.retry'.tr()),
                ),
              ],
            ),
          ),
        );
      case SupportChatStatus.ready:
        if (p.isEmpty) {
          return Center(
            child: Text(
              'chat_screen.empty'.tr(),
              style: const TextStyle(color: AppColors.kgreydark, fontSize: 15),
            ),
          );
        }
        final List<ChatMessageModel> items = p.messages.reversed.toList();
        return ListView.builder(
          controller: _scroll,
          reverse: true,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          itemCount: items.length,
          itemBuilder: (_, i) => _Bubble(message: items[i]),
        );
    }
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    final bool mine = message.isCustomer;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: mine ? AppColors.kPrimary : AppColors.kGreyFillColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!mine)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  message.senderName.isEmpty ? 'Support' : message.senderName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.kgreydark,
                  ),
                ),
              ),
            Text(
              message.body,
              style: TextStyle(
                fontSize: 15,
                color: mine ? AppColors.kWhite : AppColors.kBlack,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _time(message.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: mine
                    ? AppColors.kWhite.withValues(alpha: 0.8)
                    : AppColors.kgrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "2026-12-16 10:10:44" -> "10:10". Falls back to the raw string.
  String _time(String s) {
    final List<String> parts = s.split(' ');
    if (parts.length == 2 && parts[1].length >= 5) return parts[1].substring(0, 5);
    return s;
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: const BoxDecoration(
        color: AppColors.kWhite,
        border: Border(top: BorderSide(color: AppColors.kLightGreyBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              maxLength: SupportChatService.maxMessageLength,
              textInputAction: TextInputAction.newline,
              cursorColor: AppColors.kPrimary,
              style: const TextStyle(
                color: AppColors.kBlack,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'chat_screen.type_message'.tr(),
                hintStyle: const TextStyle(color: AppColors.kgrey),
                counterText: '',
                filled: true,
                fillColor: AppColors.kGreyFillColor,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          sending
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.kPrimary,
                    ),
                  ),
                )
              : IconButton(
                  onPressed: onSend,
                  icon: const Icon(Icons.send_rounded, color: AppColors.kPrimary),
                  tooltip: 'chat_screen.send'.tr(),
                ),
        ],
      ),
    );
  }
}
