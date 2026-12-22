import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/loji_models.dart';
import '../theme/red_tech_theme.dart';

class LojiMessageBubble extends StatefulWidget {
  final ChatMessage message;
  final Color accent;
  final VoidCallback? onSpeak;

  const LojiMessageBubble({
    super.key,
    required this.message,
    required this.accent,
    this.onSpeak,
  });

  @override
  State<LojiMessageBubble> createState() => _LojiMessageBubbleState();
}

class _LojiMessageBubbleState extends State<LojiMessageBubble> {
  bool _showReasoning = false;

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final isUser = m.role == 'user';
    final timeStr = _formatTime(m.timestamp);

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          margin: const EdgeInsets.symmetric(vertical: 3.5),
          padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              widget.accent.withValues(alpha: 0.28),
              const Color(0xFF1D1216),
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
            border: Border.all(color: widget.accent.withValues(alpha: 0.35), width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                m.content,
                style: const TextStyle(color: Color(0xFFF9F3F5), fontSize: 14.5, height: 1.38),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeStr,
                    style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.58)),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.done_all_rounded, size: 13, color: widget.accent.withValues(alpha: 0.9)),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          color: m.isError ? const Color(0xFF2B0F14) : const Color(0xE8161114),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(
            color: m.isError ? RedTechTheme.signalRed : const Color(0xFF2F1B22),
            width: 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.42),
              blurRadius: 5,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '逻辑 · ${m.outfit.label}',
                  style: TextStyle(fontSize: 12, color: widget.accent, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 6),
                Text(
                  m.route.shortLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: RedTechTheme.textMuted.withValues(alpha: 0.9),
                  ),
                ),
                const Spacer(),
                if (widget.onSpeak != null && m.content.isNotEmpty)
                  InkWell(
                    onTap: widget.onSpeak,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 15,
                        color: RedTechTheme.textSecondary.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
              ],
            ),
            if (m.reasoningContent.isNotEmpty) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: () => setState(() => _showReasoning = !_showReasoning),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: RedTechTheme.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _showReasoning ? Icons.expand_less : Icons.expand_more,
                            size: 14,
                            color: RedTechTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '/* 内部推演日志 (reasoner) */',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              color: RedTechTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                      if (_showReasoning) ...[
                        const SizedBox(height: 5),
                        Text(
                          m.reasoningContent,
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: RedTechTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 4),
            MarkdownBody(
              data: m.content.isEmpty ? '…' : m.content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(color: RedTechTheme.textPrimary, fontSize: 14.2, height: 1.42),
                code: TextStyle(
                  color: widget.accent,
                  backgroundColor: Colors.black.withValues(alpha: 0.5),
                  fontFamily: 'monospace',
                  fontSize: 12.2,
                ),
                codeblockDecoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: RedTechTheme.borderSoft),
                ),
                blockquoteDecoration: BoxDecoration(
                  border: Border(left: BorderSide(color: widget.accent, width: 2.5)),
                  color: RedTechTheme.surfaceElevated,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                timeStr,
                style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.44)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
