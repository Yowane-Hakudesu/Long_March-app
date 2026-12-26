import 'dart:async';
import 'package:flutter/material.dart';
import '../models/loji_models.dart';
import '../services/file_transfer_service.dart';
import '../theme/red_tech_theme.dart';
import '../widgets/crt_scanline_overlay.dart';
import '../widgets/hud_frame.dart';
import '../widgets/loji_message_bubble.dart';

class CompanionScreen extends StatefulWidget {
  final LojiRouteMode route;
  final LojiOutfitMode outfit;
  final List<ChatMessage> messages;
  final bool isGenerating;
  final bool apiConfigured;
  final bool autoSpeak;
  final bool isListening;
  final String modelName;
  final ValueChanged<LojiOutfitMode> onOutfitChanged;
  final ValueChanged<LojiRouteMode> onRouteChanged;
  final void Function(String text, ChatAttachment? attachment) onSendQuick;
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
    required this.modelName,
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
  final _fileService = FileTransferService();
  bool _compactFrame = false;
  ChatAttachment? _pendingAttachment;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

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
    _clockTimer?.cancel();
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if ((text.isEmpty && _pendingAttachment == null) || widget.isGenerating) return;
    final att = _pendingAttachment;
    _ctrl.clear();
    setState(() => _pendingAttachment = null);
    widget.onSendQuick(text.isEmpty ? '请分析我发给你的文件' : text, att);
  }

  Future<void> _pickFile() async {
    try {
      final att = await _fileService.pickTextFile();
      if (att != null && mounted) {
        setState(() => _pendingAttachment = att);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('文件读取失败: $e')),
      );
    }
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

  String get _clockText =>
      '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final accent = RedTechTheme.accentForRoute(widget.route);
    final frameHeight = _compactFrame ? 92.0 : 178.0;
    final frameWidth = _compactFrame ? 74.0 : 140.0;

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
                colors: [Color(0xF0060405), Color(0x88080506), Color(0xCC060405)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Sci-Fi Telemetry Header + Framed CRT Wall Portrait
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                  decoration: BoxDecoration(
                    color: const Color(0xE60B0708),
                    border: Border(
                      bottom: BorderSide(color: accent.withValues(alpha: 0.65), width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Telemetry strip
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            color: widget.apiConfigured ? RedTechTheme.terminalGreen : accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'CPUPF // ${widget.route.shortLabel} · $_clockText',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10.5,
                              letterSpacing: 0.8,
                              color: RedTechTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: widget.onToggleAutoSpeak,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: widget.autoSpeak ? accent.withValues(alpha: 0.25) : Colors.transparent,
                                border: Border.all(color: widget.autoSpeak ? accent : RedTechTheme.border),
                              ),
                              child: Row(
                                children: [
                                  Icon(widget.autoSpeak ? Icons.volume_up_rounded : Icons.volume_off_rounded, size: 12.5, color: widget.autoSpeak ? Colors.white : RedTechTheme.textMuted),
                                  const SizedBox(width: 3),
                                  Text(widget.autoSpeak ? 'TTS ON' : 'MUTE', style: TextStyle(fontFamily: 'monospace', fontSize: 9.5, color: widget.autoSpeak ? Colors.white : RedTechTheme.textMuted)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => setState(() => _compactFrame = !_compactFrame),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(border: Border.all(color: RedTechTheme.borderSoft)),
                              child: Icon(
                                _compactFrame ? Icons.unfold_more_rounded : Icons.unfold_less_rounded,
                                size: 15,
                                color: RedTechTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Framed Portrait with HUD Corner Brackets + CRT Moving Scanlines
                      GestureDetector(
                        onTap: _cycleOutfit,
                        child: HudFrame(
                          color: accent,
                          cornerLength: 14,
                          strokeWidth: 2,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF14090C),
                              border: Border.all(color: accent.withValues(alpha: 0.4), width: 1),
                              boxShadow: [
                                BoxShadow(color: accent.withValues(alpha: 0.26), blurRadius: 16),
                              ],
                            ),
                            child: SizedBox(
                              width: frameWidth,
                              height: frameHeight,
                              child: CrtScanlineOverlay(
                                scanlineOpacity: 0.34,
                                barOpacity: 0.2,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 320),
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
                      ),
                      const SizedBox(height: 6),
                      // Tactical Outfit Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: LojiOutfitMode.values.map((mode) {
                          final selected = mode == widget.outfit;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: InkWell(
                              onTap: () => widget.onOutfitChanged(mode),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: selected ? accent.withValues(alpha: 0.28) : Colors.black.withValues(alpha: 0.45),
                                  border: Border.all(color: selected ? accent : RedTechTheme.borderSoft),
                                ),
                                child: Text(
                                  selected ? '■ ${mode.label}' : mode.label,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10.5,
                                    color: selected ? Colors.white : RedTechTheme.textSecondary,
                                    fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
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
                // Chat stream
                Expanded(
                  child: widget.messages.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  border: Border.all(color: RedTechTheme.borderSoft),
                                ),
                                child: Text(
                                  '// ENCRYPTED LINK · ${widget.modelName}',
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: RedTechTheme.textMuted),
                                ),
                              ),
                            ),
                            LojiMessageBubble(
                              message: ChatMessage(
                                id: 'welcome-static',
                                role: 'assistant',
                                content: widget.outfit.greeting.split('|||').join('\n\n'),
                                timestamp: DateTime.now(),
                                outfit: widget.outfit,
                                route: widget.route,
                              ),
                              accent: accent,
                              onSpeak: () => widget.onSpeakText(widget.outfit.greeting.replaceAll('|||', ' ')),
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
                              onSpeak: msg.role == 'assistant' ? () => widget.onSpeakText(msg.content) : null,
                            );
                          },
                        ),
                ),
                // Pending Attachment Bar
                if (_pendingAttachment != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    color: const Color(0xFF1A0D12),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file_rounded, size: 15, color: accent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${_pendingAttachment!.name} (${_pendingAttachment!.sizeLabel})',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: RedTechTheme.textPrimary),
                          ),
                        ),
                        InkWell(
                          onTap: () => setState(() => _pendingAttachment = null),
                          child: const Icon(Icons.close, size: 16, color: RedTechTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                // Composer Bar: Mic (STT) + Paperclip (File Upload) + Sharp Sci-Fi Input + Send
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 7, 8, 9),
                  decoration: const BoxDecoration(
                    color: Color(0xF20B0708),
                    border: Border(top: BorderSide(color: RedTechTheme.borderSoft)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF150D10),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: widget.isListening ? RedTechTheme.signalRed : RedTechTheme.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: widget.isListening ? '停止聆听' : '语音输入',
                                icon: Icon(
                                  widget.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                                  size: 19,
                                  color: widget.isListening ? RedTechTheme.signalRed : accent,
                                ),
                                onPressed: _handleMic,
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: '发送文件给征酱',
                                icon: const Icon(Icons.attach_file_rounded, size: 18, color: RedTechTheme.textSecondary),
                                onPressed: _pickFile,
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
                                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                    hintText: widget.isListening
                                        ? '正在聆听…'
                                        : '输入指令 / 附带文件…',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      InkWell(
                        onTap: widget.isGenerating ? null : _submit,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: widget.isGenerating ? RedTechTheme.border : accent,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: widget.isGenerating
                              ? const Center(
                                  child: SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 19, color: Colors.white),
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
