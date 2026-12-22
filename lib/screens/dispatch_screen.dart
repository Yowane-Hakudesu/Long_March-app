import 'package:flutter/material.dart';
import '../models/loji_models.dart';
import '../theme/red_tech_theme.dart';
import '../widgets/loji_message_bubble.dart';

class DispatchScreen extends StatefulWidget {
  final LojiRouteMode route;
  final LojiOutfitMode outfit;
  final List<ChatMessage> messages;
  final List<TaskItem> tasks;
  final List<ToolApprovalItem> approvals;
  final bool isGenerating;
  final int initialTab;
  final ValueChanged<String> onSend;
  final VoidCallback onClearChat;
  final void Function(String title, String note, TaskPriority priority) onAddTask;
  final ValueChanged<String> onToggleTask;
  final ValueChanged<String> onDeleteTask;
  final void Function(String id, ApprovalState state) onDecideApproval;

  const DispatchScreen({
    super.key,
    required this.route,
    required this.outfit,
    required this.messages,
    required this.tasks,
    required this.approvals,
    required this.isGenerating,
    this.initialTab = 0,
    required this.onSend,
    required this.onClearChat,
    required this.onAddTask,
    required this.onToggleTask,
    required this.onDeleteTask,
    required this.onDecideApproval,
  });

  @override
  State<DispatchScreen> createState() => _DispatchScreenState();
}

class _DispatchScreenState extends State<DispatchScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _chatCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void didUpdateWidget(covariant DispatchScreen oldWidget) {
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
    _tabs.dispose();
    _chatCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _chatCtrl.text.trim();
    if (t.isEmpty || widget.isGenerating) return;
    _chatCtrl.clear();
    widget.onSend(t);
  }

  void _showAddTaskDialog() {
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var priority = TaskPriority.normal;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          backgroundColor: RedTechTheme.surface,
          title: const Text('下达新调度任务', style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: '任务标题')),
              const SizedBox(height: 10),
              TextField(controller: noteCtrl, decoration: const InputDecoration(hintText: '备注或约束（可选）')),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: TaskPriority.values.map((p) {
                  final sel = p == priority;
                  final label = p == TaskPriority.high ? 'P0 紧急' : (p == TaskPriority.normal ? 'P1 常规' : 'P2 缓冲');
                  return ChoiceChip(
                    label: Text(label, style: const TextStyle(fontSize: 11.5)),
                    selected: sel,
                    onSelected: (_) => setStateDialog(() => priority = p),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  widget.onAddTask(titleCtrl.text.trim(), noteCtrl.text.trim(), priority);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('加入队列'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = RedTechTheme.accentForRoute(widget.route);
    final pendingCount = widget.approvals.where((a) => a.state == ApprovalState.pending).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('调度台', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          IconButton(
            tooltip: '清空对话',
            onPressed: widget.onClearChat,
            icon: const Icon(Icons.delete_sweep_outlined, size: 20),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: accent,
          labelColor: Colors.white,
          unselectedLabelColor: RedTechTheme.textMuted,
          tabs: [
            const Tab(text: '对话终端'),
            Tab(text: '任务 (${widget.tasks.where((t) => !t.done).length})'),
            Tab(text: pendingCount > 0 ? '核准 ($pendingCount)' : '核准队列'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildChatTab(accent),
          _buildTasksTab(accent),
          _buildApprovalsTab(accent),
        ],
      ),
    );
  }

  Widget _buildChatTab(Color accent) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/bg/telegram_chat_bg.jpg', fit: BoxFit.cover),
        Container(color: const Color(0x990A0708)),
        Column(
          children: [
            Expanded(
          child: widget.messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(widget.outfit.assetPath, width: 76, height: 76, fit: BoxFit.cover, alignment: Alignment.topCenter),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.outfit.greeting,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: RedTechTheme.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  itemCount: widget.messages.length,
                  itemBuilder: (_, idx) => LojiMessageBubble(
                    message: widget.messages[idx],
                    accent: accent,
                  ),
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          decoration: const BoxDecoration(
            color: RedTechTheme.surface,
            border: Border(top: BorderSide(color: RedTechTheme.borderSoft)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatCtrl,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: '向征酱发送指令（当前：${widget.outfit.label} / ${widget.route.shortLabel}）',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: widget.isGenerating ? null : _send,
                style: IconButton.styleFrom(backgroundColor: accent, minimumSize: const Size(46, 46)),
                icon: widget.isGenerating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
          ],
        ),
      ],
    );
  }

  Widget _buildTasksTab(Color accent) {
    final doneCount = widget.tasks.where((t) => t.done).length;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        onPressed: _showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('新增任务'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.track_changes, color: accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '生产力调度进度：$doneCount / ${widget.tasks.length} 已完成',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Text(
                      '// 愿无一人掉队',
                      style: TextStyle(fontSize: 10.5, fontFamily: 'monospace', color: RedTechTheme.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 88),
              itemCount: widget.tasks.length,
              itemBuilder: (_, idx) {
                final t = widget.tasks[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Checkbox(
                      value: t.done,
                      activeColor: accent,
                      onChanged: (_) => widget.onToggleTask(t.id),
                    ),
                    title: Text(
                      t.title,
                      style: TextStyle(
                        decoration: t.done ? TextDecoration.lineThrough : null,
                        color: t.done ? RedTechTheme.textMuted : RedTechTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (t.note.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(t.note, style: const TextStyle(fontSize: 12, color: RedTechTheme.textSecondary)),
                          ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              t.priorityLabel,
                              style: TextStyle(fontSize: 10.5, fontFamily: 'monospace', color: t.priorityColor),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              t.sector,
                              style: const TextStyle(fontSize: 10.5, color: RedTechTheme.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 18, color: RedTechTheme.textMuted),
                      onPressed: () => widget.onDeleteTask(t.id),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalsTab(Color accent) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: widget.approvals.length,
      itemBuilder: (_, idx) {
        final a = widget.approvals[idx];
        final isPending = a.state == ApprovalState.pending;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.security_rounded, size: 16, color: accent),
                    const SizedBox(width: 6),
                    Text(a.nodeName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: RedTechTheme.obsidian,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: RedTechTheme.border),
                      ),
                      child: Text(
                        '风险 ${a.riskLevel}',
                        style: TextStyle(
                          fontSize: 10,
                          fontFamily: 'monospace',
                          color: a.riskLevel == 'HIGH' ? RedTechTheme.signalRed : RedTechTheme.warmAmber,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: RedTechTheme.obsidian,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: RedTechTheme.borderSoft),
                  ),
                  child: Text(
                    a.command,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: RedTechTheme.textPrimary),
                  ),
                ),
                const SizedBox(height: 6),
                Text(a.reason, style: const TextStyle(fontSize: 12, color: RedTechTheme.textSecondary)),
                const SizedBox(height: 10),
                if (isPending)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => widget.onDecideApproval(a.id, ApprovalState.denied),
                        child: const Text('驳回'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: accent),
                        onPressed: () => widget.onDecideApproval(a.id, ApprovalState.approved),
                        child: const Text('核准执行'),
                      ),
                    ],
                  )
                else
                  Text(
                    a.state == ApprovalState.approved ? '// 状态：已核准执行' : '// 状态：已驳回',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      color: a.state == ApprovalState.approved ? RedTechTheme.terminalGreen : RedTechTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
