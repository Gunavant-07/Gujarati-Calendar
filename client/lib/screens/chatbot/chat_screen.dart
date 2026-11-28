import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/chat_models.dart';
import '../../services/chat_api_service.dart';

/// Phase 11: Chatbot ("Ask Panchang / પંચાંગ સહાયક") per docs/design-spec.md Section 4.9
class ChatScreen extends StatefulWidget {
  final ChatApiService? apiService;

  const ChatScreen({
    super.key,
    this.apiService,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatApiService _api;
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  List<String> _suggestedChips = [
    'આજની તિથિ?',
    'આજના ચોઘડિયા?',
    'આગામી એકાદશી ક્યારે છે?',
    'શુભ મુહૂર્ત ક્યારે છે?',
    'મેષ રાશિફળ',
  ];

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ChatApiService();
    // Initial welcome message from bot
    _messages.add(
      ChatMessage.assistant(
        'નમસ્તે! 🙏 હું તમારો **ગુજરાતી પંચાંગ સહાયક** છું.\n\nતમે મને આજની તિથિ, ચોઘડિયા, નક્ષત્ર, આગામી તહેવારો, મુહૂર્ત કે રાશિફળ વિશે પૂછી શકો છો.',
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSubmitted(String text) async {
    final query = text.trim();
    if (query.isEmpty || _isTyping) return;

    _inputController.clear();
    setState(() {
      _messages.add(ChatMessage.user(query));
      _isTyping = true;
    });
    _scrollToBottom();

    final result = await _api.sendMessage(query);

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage.assistant(
            result.reply,
            sourceCaption: result.sourceCaption,
            intent: result.intentDetected,
          ),
        );
        if (result.suggestedChips.isNotEmpty) {
          _suggestedChips = result.suggestedChips;
        }
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'પંચાંગ સહાયક (AI Assistant)',
              style: AppTypography.display18.copyWith(
                color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'સચોટ પંચાંગ અને જ્યોતિષ ગણતરી',
              style: AppTypography.body12.copyWith(
                fontSize: 10,
                color: isDark
                    ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                    : AppColors.charcoalInk.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'ચેટ સાફ કરો (Clear Chat)',
            icon: Icon(
              Icons.refresh_outlined,
              color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
            ),
            onPressed: () {
              setState(() {
                _messages.clear();
                _messages.add(
                  ChatMessage.assistant(
                    'નમસ્તે! 🙏 હું તમારો **ગુજરાતી પંચાંગ સહાયક** છું.\n\nતમે મને આજની તિથિ, ચોઘડિયા, નક્ષત્ર, આગામી તહેવારો, મુહૂર્ત કે રાશિફળ વિશે પૂછી શકો છો.',
                  ),
                );
              });
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.antiqueGold.withValues(alpha: 0.3),
          ),
        ),
      ),
      body: Column(
        children: [
          // 1. Message Thread
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message, isDark);
              },
            ),
          ),

          // Typing Indicator
          if (_isTyping) _buildTypingIndicator(isDark),

          // 2. Suggested Questions Chips Row
          if (_suggestedChips.isNotEmpty) _buildSuggestedChipsRow(isDark),

          // 3. Persistent Input Bar at Bottom
          _buildInputBar(isDark),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isDark) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: isDark
                  ? AppColors.marigoldSaffron.withValues(alpha: 0.2)
                  : AppColors.deepMaroon.withValues(alpha: 0.1),
              child: Icon(
                Icons.auto_awesome,
                size: 15,
                color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                // User: Maroon-tinted; Bot: Parchment Ivory / Dark base per Section 4.9
                gradient: isUser
                    ? (isDark
                        ? LinearGradient(colors: [AppColors.darkElevated, AppColors.sunriseOrange.withValues(alpha: 0.8)])
                        : AppColors.sunriseGradientH)
                    : null,
                color: isUser
                    ? null
                    : (isDark
                        ? AppColors.darkSurface
                        : AppColors.surfaceWhite),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: isUser
                      ? Colors.transparent
                      : (isDark ? AppColors.darkElevated : AppColors.softPeach),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: AppTypography.body14.copyWith(
                      color: isUser
                          ? AppColors.parchmentIvory
                          : (isDark ? AppColors.parchmentIvory : AppColors.charcoalInk),
                      height: 1.45,
                    ),
                  ),

                  // Factual Source Attribution Badge per Section 4.9 & 11
                  if (message.sourceCaption != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.antiqueGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: AppColors.antiqueGold.withValues(alpha: 0.4),
                          width: 0.6,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 12,
                            color: AppColors.antiqueGold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            message.sourceCaption!,
                            style: AppTypography.body12.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.antiqueGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: AppColors.antiqueGold,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'પંચાંગ ગણતરી ચાલુ છે...',
            style: AppTypography.body12.copyWith(
              color: isDark
                  ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                  : AppColors.charcoalInk.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedChipsRow(bool isDark) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _suggestedChips.length,
        itemBuilder: (context, index) {
          final chip = _suggestedChips[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ActionChip(
              backgroundColor: isDark
                  ? AppColors.darkElevated
                  : AppColors.softCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isDark ? AppColors.darkElevated : AppColors.softPeach,
                  width: 1,
                ),
              ),
              label: Text(
                chip,
                style: AppTypography.body12.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                ),
              ),
              onPressed: () => _handleSubmitted(chip),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        border: Border(
          top: BorderSide(color: AppColors.antiqueGold.withValues(alpha: 0.2)),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Voice Input Mic Button (v2 icon per Section 4.9)
            IconButton(
              icon: Icon(
                Icons.mic_none_outlined,
                color: isDark
                    ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                    : AppColors.charcoalInk.withValues(alpha: 0.6),
              ),
              tooltip: 'બોલીને પૂછો (Voice Input - Coming soon)',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'ગુજરાતી વૉઇસ ઇનપુટ આગામી વર્ઝનમાં ઉમેરાશે. કૃપા કરીને ટાઇપ કરો.',
                      style: AppTypography.body14.copyWith(color: AppColors.parchmentIvory),
                    ),
                    backgroundColor: AppColors.deepMaroon,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),

            // Text Input Field
            Expanded(
              child: TextField(
                controller: _inputController,
                style: AppTypography.body14.copyWith(
                  color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                ),
                decoration: InputDecoration(
                  hintText: 'પ્રશ્ન પૂછો... (દા.ત. આજની તિથિ?)',
                  hintStyle: AppTypography.body14.copyWith(
                    color: isDark
                        ? AppColors.parchmentIvory.withValues(alpha: 0.4)
                        : AppColors.charcoalInk.withValues(alpha: 0.4),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.charcoalInk.withValues(alpha: 0.3)
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: BorderSide(
                      color: AppColors.antiqueGold.withValues(alpha: 0.4),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: const BorderSide(color: AppColors.antiqueGold),
                  ),
                ),
                onSubmitted: _handleSubmitted,
              ),
            ),
            const SizedBox(width: 8),

            // Send Button
            Container(
              decoration: BoxDecoration(
                color: AppColors.deepMaroon,
                borderRadius: BorderRadius.circular(4),
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: AppColors.parchmentIvory, size: 20),
                onPressed: () => _handleSubmitted(_inputController.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
