import 'package:flutter/material.dart';
import '../models/loji_models.dart';
import '../theme/red_tech_theme.dart';
import '../widgets/crt_scanline_overlay.dart';
import '../widgets/loji_message_bubble.dart';

class CompanionScreen extends StatefulWidget {
  final LojiRouteMode route;
  final LojiOutfitMode outfit;
  final List<ChatMessage> messages;
  final bool isGenerating;
  final bool apiConfigured;
  final bool autoSpeak;
  final bool isListening;
  final ValueChanged<LojiOutfitMode> onOutfitChanged;
  final ValueChanged<LojiRouteMode> onRouteChanged;
  final ValueChanged<String> onSendQuick;
  final ValueChanged<String> onSpeakText;
  final VoidCallback onToggleAutoSpeak;
  final ValueChanged<void Function(String text, bool isFinal)> onToggleVoiceInput;
  final VoidCallback onOpenChat;

  const CompanionScreen({
    super.key,
    required this.route,
    required this.outfit,
    required this.messages,
    required this.isGenerating,
    required this.apiConfigured,
    required this.autoSpeak,
    required this.isListening,
    required this.onOutfitChanged,
    required this.onRouteChanged,
    required this.onSendQuick,
    required this.onSpeakText,
    required this.onToggleAutoSpeak,
    required this.onToggleVoiceInput,
    required this.onOpenChat,
  });

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _compactFrame = false;

  @override
  void didUpdateWidget(covariant CompanionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length || widget.isGenerating) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty || widget.isGenerating) return;
    _ctrl.clear();
    widget.onSendQuick(text);
  }

  void _cycleOutfit() {
    final all = LojiOutfitMode.values;
    final nextIdx = (all.indexOf(widget.outfit) + 1) % all.length;
    widget.onOutfitChanged(all[nextIdx]);
  }

  void _handleMic() {
    widget.onToggleVoiceInput((text, isFinal) {
      if (!mounted) return;
      _ctrl.text = text;
      _ctrl.selection = TextSelection.fromPosition(TextPosition(offset: _ctrl.text.length));
      if (isFinal && text.trim().isNotEmpty) {
        _submit();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = RedTechTheme.accentForRoute(widget.route);
    final frameHeight = _compactFrame ? 94.0 : 182.0;
    final frameWidth = _compactFrame ? 76.0 : 144.0;

    return Scaffold(
      backgroundColor: RedTechTheme.obsidian,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg/telegram_chat_bg.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.34, 1.0],
                colors: [
                  Color(0xEC090607),
                  Color(0x880B090A),
                  Color(0xC2090607),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top Header + Framed CRT Wall Portrait ("领导人挂画")
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  decoration: BoxDecoration(
                    color: const Color(0xD90E0A0C),
                    border: Border(
                      bottom: BorderSide(color: accent.withValues(alpha: 0.45), width: 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: widget.apiConfigured
                                  ? RedTechTheme.terminalGreen
                                  : accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '长征机 · ${widget.route.label}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: RedTechTheme.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          // Auto-TTS toggle button
                          InkWell(
                            onTap: widget.onToggleAutoSpeak,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: widget.autoSpeak
                                    ? accent.withValues(alpha: 0.25)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: widget.autoSpeak ? accent : RedTechTheme.borderSoft,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    widget.autoSpeak
                                        ? Icons.volume_up_rounded
                                        : Icons.volume_off_rounded,
                                    size: 13.5,
                                    color: widget.autoSpeak ? Colors.white : RedTechTheme.textMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    widget.autoSpeak ? '朗读开' : '静音',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: widget.autoSpeak ? Colors.white : RedTechTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => setState(() => _compactFrame = !_compactFrame),
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Icon(
                                _compactFrame
                                    ? Icons.unfold_more_rounded
                                    : Icons.unfold_less_rounded,
                                size: 17,
                                color: RedTechTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Framed Portrait with Animated CRT Moving Scanline Filter
                      GestureDetector(
                        onTap: _cycleOutfit,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.all(4.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A0E12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFD93848), width: 1.6),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.34),
                                blurRadius: 18,
                                spreadRadius: 1,
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.75),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Container(
                            width: frameWidth,
                            height: frameHeight,
                            decoration: BoxDecoration(
                              color: const Color(0xFF070506),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFF5D1D28), width: 1.0),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CrtScanlineOverlay(
                              scanlineOpacity: 0.32,
                              barOpacity: 0.18,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                child: Image.asset(
                                  widget.outfit.assetPath,
                                  key: ValueKey(widget.outfit.id),
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  width: frameWidth,
                                  height: frameHeight,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: LojiOutfitMode.values.map((mode) {
                          final selected = mode == widget.outfit;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: InkWell(
                              onTap: () => widget.onOutfitChanged(mode),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? accent.withValues(alpha: 0.25)
                                      : Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected ? accent : RedTechTheme.borderSoft,
                                  ),
                                ),
                                child: Text(
                                  mode.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: selected ? Colors.white : RedTechTheme.textSecondary,
                                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                // Telegram-style chat stream
                Expanded(
                  child: widget.messages.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: RedTechTheme.borderSoft),
                                ),
                                child: const Text(
                                  '今日 · 长征机加密信道',
                                  style: TextStyle(fontSize: 11, color: RedTechTheme.textSecondary),
                                ),
                              ),
                            ),
                            LojiMessageBubble(
                              message: ChatMessage(
                                id: 'welcome-static',
                                role: 'assistant',
                                content: widget.outfit.greeting,
                                timestamp: DateTime.now(),
                                outfit: widget.outfit,
                                route: widget.route,
                              ),
                              accent: accent,
                              onSpeak: () => widget.onSpeakText(widget.outfit.greeting),
                            ),
                          ],
                        )
                      : ListView.builder(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          itemCount: widget.messages.length,
                          itemBuilder: (_, idx) {
                            final msg = widget.messages[idx];
                            return LojiMessageBubble(
                              message: msg,
                              accent: accent,
                              onSpeak: msg.role == 'assistant'
                                  ? () => widget.onSpeakText(msg.content)
                                  : null,
                            );
                          },
                        ),
                ),
                // Telegram-style rounded composer bar + Voice Mic (STT) button
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 7, 10, 10),
                  color: const Color(0xEB0E0A0C),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1316),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: widget.isListening ? RedTechTheme.signalRed : RedTechTheme.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: widget.isListening ? '停止语音识别' : '语音输入',
                                icon: Icon(
                                  widget.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                                  size: 20,
                                  color: widget.isListening ? RedTechTheme.signalRed : accent,
                                ),
                                onPressed: _handleMic,
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _ctrl,
                                  minLines: 1,
                                  maxLines: 4,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                                    hintText: widget.isListening
                                        ? '正在聆听语音…'
                                        : (widget.apiConfigured
                                            ? '消息（长征机）…'
                                            : '发送消息…（先到「链路」填入 Key）'),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: widget.isGenerating ? RedTechTheme.border : accent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: widget.isGenerating ? null : _submit,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: widget.isGenerating
                                ? const Center(
                                    child: SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 20, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
