import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/loji_models.dart';
import '../services/file_transfer_service.dart';
import '../theme/red_tech_theme.dart';
import 'hud_frame.dart';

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
  final _fileService = FileTransferService();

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
              widget.accent.withValues(alpha: 0.24),
              const Color(0xFF140B0E),
            ),
            borderRadius: BorderRadius.circular(3),
            border: Border(
              top: BorderSide(color: widget.accent.withValues(alpha: 0.45), width: 0.8),
              bottom: BorderSide(color: widget.accent.withValues(alpha: 0.45), width: 0.8),
              left: BorderSide(color: widget.accent.withValues(alpha: 0.45), width: 0.8),
              right: BorderSide(color: widget.accent, width: 2.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (m.attachmentName != null) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    border: Border.all(color: widget.accent.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.attach_file_rounded, size: 13, color: widget.accent),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          m.attachmentName!,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: RedTechTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Text(
                m.content,
                style: const TextStyle(color: Color(0xFFF9F3F5), fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeStr,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 9.5, color: Colors.white.withValues(alpha: 0.52)),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.done_all_rounded, size: 12.5, color: widget.accent),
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
        constraints: const BoxConstraints(maxWidth: 325),
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: HudFrame(
          color: m.isError ? RedTechTheme.signalRed : widget.accent.withValues(alpha: 0.72),
          cornerLength: 7,
          strokeWidth: 1.2,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            decoration: BoxDecoration(
              color: m.isError ? const Color(0xFF220A0E) : const Color(0xEB0E090B),
              border: Border.all(
                color: m.isError ? RedTechTheme.signalRed : const Color(0xFF2A141A),
                width: 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '[${m.outfit.code}]',
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'monospace',
                        color: widget.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '逻辑 · ${m.outfit.label}',
                      style: const TextStyle(fontSize: 11.5, color: RedTechTheme.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '// ${m.route.shortLabel}',
                      style: const TextStyle(fontSize: 9.5, fontFamily: 'monospace', color: RedTechTheme.textMuted),
                    ),
                    const Spacer(),
                    if (widget.onSpeak != null && m.content.isNotEmpty)
                      InkWell(
                        onTap: widget.onSpeak,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          child: Icon(Icons.volume_up_rounded, size: 14.5, color: RedTechTheme.textSecondary.withValues(alpha: 0.85)),
                        ),
                      ),
                  ],
                ),
                if (m.reasoningContent.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => setState(() => _showReasoning = !_showReasoning),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        border: Border.all(color: RedTechTheme.borderSoft),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(_showReasoning ? Icons.expand_less : Icons.expand_more, size: 13, color: RedTechTheme.textMuted),
                              const SizedBox(width: 3),
                              const Text('/* REASONING_TRACE */', style: TextStyle(fontSize: 10, fontFamily: 'monospace', color: RedTechTheme.textMuted)),
                            ],
                          ),
                          if (_showReasoning) ...[
                            const SizedBox(height: 4),
                            Text(m.reasoningContent, style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: RedTechTheme.textSecondary, height: 1.4)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                if (m.content.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  MarkdownBody(
                    data: m.content,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet(
                      p: const TextStyle(color: RedTechTheme.textPrimary, fontSize: 14, height: 1.42),
                      code: TextStyle(
                        color: widget.accent,
                        backgroundColor: Colors.black.withValues(alpha: 0.6),
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        border: Border.all(color: RedTechTheme.borderSoft),
                      ),
                      blockquoteDecoration: BoxDecoration(
                        border: Border(left: BorderSide(color: widget.accent, width: 2.2)),
                        color: RedTechTheme.surfaceElevated,
                      ),
                    ),
                  ),
                ],
                if (m.generatedFileName != null && m.generatedFileContent != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0607),
                      border: Border.all(color: widget.accent.withValues(alpha: 0.6)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.description_outlined, size: 15, color: widget.accent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                m.generatedFileName!,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: RedTechTheme.textPrimary, fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              '${m.generatedFileContent!.length}B',
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: RedTechTheme.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  side: BorderSide(color: RedTechTheme.border),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                                ),
                                onPressed: () async {
                                  final f = await _fileService.saveGeneratedFile(
                                    m.generatedFileName!,
                                    m.generatedFileContent!,
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('已保存: ${f.path}')),
                                  );
                                },
                                icon: const Icon(Icons.save_alt_rounded, size: 14),
                                label: const Text('保存', style: TextStyle(fontSize: 11.5)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: widget.accent,
                                  visualDensity: VisualDensity.compact,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                                ),
                                onPressed: () => _fileService.shareGeneratedFile(
                                  m.generatedFileName!,
                                  m.generatedFileContent!,
                                ),
                                icon: const Icon(Icons.share_rounded, size: 14),
                                label: const Text('发送/分享', style: TextStyle(fontSize: 11.5)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    timeStr,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 9.5, color: Colors.white.withValues(alpha: 0.42)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
