import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'core/loji_prompt_builder.dart';
import 'models/loji_models.dart';
import 'screens/companion_screen.dart';
import 'screens/dispatch_screen.dart';
import 'screens/protocol_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'services/deepseek_client.dart';
import 'services/local_storage_service.dart';
import 'services/remote_node_service.dart';
import 'services/voice_service.dart';
import 'theme/red_tech_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChangZhengJiApp());
}

class ChangZhengJiApp extends StatefulWidget {
  const ChangZhengJiApp({super.key});

  @override
  State<ChangZhengJiApp> createState() => _ChangZhengJiAppState();
}

class _ChangZhengJiAppState extends State<ChangZhengJiApp> {
  final _storage = LocalStorageService();
  final _client = DeepSeekClient();
  final _nodeAdapter = LiveSshNodeAdapter();
  final _voice = VoiceService();
  final _uuid = const Uuid();

  bool _splashDone = false;
  int _tabIndex = 0;
  bool _isGenerating = false;
  bool _isListening = false;
  VoiceSettings _voiceSettings = const VoiceSettings();

  DeepSeekConfig _config = const DeepSeekConfig();
  LojiRouteMode _route = LojiRouteMode.quantum;
  LojiOutfitMode _outfit = LojiOutfitMode.casual;
  MemoryPolicy _memoryPolicy = MemoryPolicy.explicit;
  List<ChatMessage> _messages = [];
  List<TaskItem> _tasks = [];
  List<MemoryEntry> _memories = [];
  List<RemoteAgentNode> _nodes = [];
  List<ToolApprovalItem> _approvals = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final config = await _storage.loadConfig();
    final route = await _storage.loadRoute();
    final outfit = await _storage.loadOutfit();
    final policy = await _storage.loadMemoryPolicy();
    final msgs = await _storage.loadMessages();
    final tasks = await _storage.loadTasks();
    final memories = await _storage.loadMemories();
    final nodes = await _storage.loadNodes();

    if (!mounted) return;
    setState(() {
      _config = config;
      _route = route;
      _outfit = outfit;
      _memoryPolicy = policy;
      _messages = msgs;
      _tasks = tasks.isNotEmpty
          ? tasks
          : [
              TaskItem(
                id: _uuid.v4(),
                title: '丢一个 txt/md/代码文件给征酱并让她回传结果',
                priority: TaskPriority.high,
                sector: '文件任务',
                createdAt: DateTime.now(),
              ),
              TaskItem(
                id: _uuid.v4(),
                title: '测试实时时间查询与分段拟人回复',
                priority: TaskPriority.normal,
                sector: '伴侣校准',
                createdAt: DateTime.now(),
              ),
            ];
      _memories = memories;
      _nodes = nodes.isNotEmpty
          ? nodes
          : [
              const RemoteAgentNode(
                id: 'local-default',
                name: '本机核心（Android）',
                host: '127.0.0.1',
                port: 0,
                username: 'loji',
                protocol: RemoteProtocol.localAgent,
                status: NodeStatus.online,
                lastLatency: '1ms',
              ),
              const RemoteAgentNode(
                id: 'ssh-template',
                name: '主力电脑 / SSH 节点',
                host: '192.168.1.100',
                port: 22,
                username: 'dev',
                protocol: RemoteProtocol.ssh,
              ),
            ];
      _approvals = [
        ToolApprovalItem(
          id: 'appr-demo-1',
          nodeName: '主力电脑 / SSH 节点',
          command: 'git status && flutter analyze',
          reason: '征酱请求检查远端项目状态（核准后通过 dartssh2 执行）',
          riskLevel: 'LOW',
          createdAt: DateTime.now(),
        ),
      ];
    });
  }

  Future<void> _toggleVoiceInput(void Function(String text, bool isFinal) onResult) async {
    if (_isListening) {
      await _voice.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    setState(() => _isListening = true);
    await _voice.startListening(
      onResult: (text, isFinal) {
        onResult(text, isFinal);
        if (isFinal && mounted) {
          setState(() => _isListening = false);
        }
      },
    );
  }

  /// 提取 ```file:name.ext ... ``` 文件回传块
  (String cleanText, String? fileName, String? fileContent) _extractFileBlock(String raw) {
    final regex = RegExp(r'```file:([^\n]+)\n([\s\S]*?)```');
    final match = regex.firstMatch(raw);
    if (match == null) return (raw, null, null);
    final name = match.group(1)?.trim();
    final content = match.group(2)?.trimRight();
    final cleaned = raw.replaceFirst(match.group(0)!, '').trim();
    return (cleaned, name, content);
  }

  Future<void> _sendMessage(String text, {ChatAttachment? attachment}) async {
    final userMsg = ChatMessage(
      id: _uuid.v4(),
      role: 'user',
      content: text,
      timestamp: DateTime.now(),
      outfit: _outfit,
      route: _route,
      attachmentName: attachment?.name,
      attachmentSummary: attachment?.sizeLabel,
    );

    final promptForModel = attachment == null
        ? text
        : '$text\n\n[用户附带文件: ${attachment.name} (${attachment.sizeLabel})]\n```\n${attachment.textContent}\n```';

    setState(() {
      _messages = [..._messages, userMsg];
      _isGenerating = true;
    });
    await _storage.saveMessages(_messages);

    if (!_config.isConfigured) {
      final parts = ['检测到尚未配置 API Key。', '先到「链路」页填一下 Key 吧。', '// 离线状态下我先守着终端。'];
      setState(() => _isGenerating = false);
      for (final p in parts) {
        if (!mounted) return;
        setState(() {
          _messages = [
            ..._messages,
            ChatMessage(
              id: _uuid.v4(),
              role: 'assistant',
              content: p,
              timestamp: DateTime.now(),
              outfit: _outfit,
              route: _route,
            ),
          ];
        });
        await Future.delayed(const Duration(milliseconds: 420));
      }
      await _storage.saveMessages(_messages);
      return;
    }

    final systemPrompt = LojiPromptBuilder.buildSystemPrompt(
      route: _route,
      outfit: _outfit,
      earthOnline: _config.earthOnline,
      memoryPolicy: _memoryPolicy,
      memories: _memories,
      splitMessages: _config.splitMessages,
    );

    final historySnapshot = [
      ..._messages.take(_messages.length - 1),
      ChatMessage(
        id: userMsg.id,
        role: 'user',
        content: promptForModel,
        timestamp: userMsg.timestamp,
      ),
    ];

    final assistantId = _uuid.v4();
    setState(() {
      _messages = [
        ..._messages,
        ChatMessage(
          id: assistantId,
          role: 'assistant',
          content: '',
          timestamp: DateTime.now(),
          outfit: _outfit,
          route: _route,
        ),
      ];
    });

    var accContent = '';
    var accReasoning = '';

    try {
      await for (final chunk in _client.streamChat(
        config: _config,
        systemPrompt: systemPrompt,
        history: historySnapshot,
      )) {
        accContent += chunk.contentDelta;
        accReasoning += chunk.reasoningDelta;
        if (!mounted) return;
        final preview = accContent.replaceAll('|||', '\n\n');
        setState(() {
          final idx = _messages.indexWhere((m) => m.id == assistantId);
          if (idx != -1) {
            final updated = List<ChatMessage>.from(_messages);
            updated[idx] = updated[idx].copyWith(
              content: preview,
              reasoningContent: accReasoning,
            );
            _messages = updated;
          }
        });
      }

      // Extract any ```file:name.ext``` generated deliverable
      final (cleanBody, fName, fContent) = _extractFileBlock(accContent);

      // Split into natural multi-bubbles if enabled and contains `|||`
      final rawSegments = _config.splitMessages && cleanBody.contains('|||')
          ? cleanBody.split('|||').map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
          : [cleanBody.trim()];

      if (rawSegments.isEmpty) rawSegments.add('……');

      // Replace placeholder with first segment
      if (mounted) {
        setState(() {
          final idx = _messages.indexWhere((m) => m.id == assistantId);
          if (idx != -1) {
            final updated = List<ChatMessage>.from(_messages);
            updated[idx] = updated[idx].copyWith(
              content: rawSegments.first,
              reasoningContent: accReasoning,
              generatedFileName: rawSegments.length == 1 ? fName : null,
              generatedFileContent: rawSegments.length == 1 ? fContent : null,
            );
            _messages = updated;
          }
        });
      }

      // Append remaining segments sequentially with human-like delay
      for (int i = 1; i < rawSegments.length; i++) {
        await Future.delayed(const Duration(milliseconds: 520));
        if (!mounted) return;
        final isLast = i == rawSegments.length - 1;
        setState(() {
          _messages = [
            ..._messages,
            ChatMessage(
              id: _uuid.v4(),
              role: 'assistant',
              content: rawSegments[i],
              timestamp: DateTime.now(),
              outfit: _outfit,
              route: _route,
              generatedFileName: isLast ? fName : null,
              generatedFileContent: isLast ? fContent : null,
            ),
          ];
        });
      }

      if (_voiceSettings.autoSpeak && cleanBody.trim().isNotEmpty) {
        await _voice.speak(cleanBody.replaceAll('|||', ' '), _voiceSettings);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final idx = _messages.indexWhere((m) => m.id == assistantId);
        if (idx != -1) {
          final updated = List<ChatMessage>.from(_messages);
          updated[idx] = updated[idx].copyWith(
            content: '链路中断：$e\n\n// 请检查 Base URL、Key 或网络状态。',
            isError: true,
          );
          _messages = updated;
        }
      });
    } finally {
      if (mounted) setState(() => _isGenerating = false);
      await _storage.saveMessages(_messages);
    }
  }

  Widget _navItem(int idx, IconData icon, String label, Color accent) {
    final active = _tabIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = idx),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: active ? accent : Colors.transparent,
                width: 2.2,
              ),
            ),
            color: active ? accent.withValues(alpha: 0.1) : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: active ? accent : RedTechTheme.textMuted),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  letterSpacing: 0.5,
                  color: active ? Colors.white : RedTechTheme.textMuted,
                  fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = RedTechTheme.buildTheme(_route);
    final accent = RedTechTheme.accentForRoute(_route);

    return MaterialApp(
      title: '长征机',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: !_splashDone
          ? SplashScreen(onFinished: () => setState(() => _splashDone = true))
          : Scaffold(
              body: IndexedStack(
                index: _tabIndex,
                children: [
                  CompanionScreen(
                    route: _route,
                    outfit: _outfit,
                    messages: _messages,
                    isGenerating: _isGenerating,
                    apiConfigured: _config.isConfigured,
                    autoSpeak: _voiceSettings.autoSpeak,
                    isListening: _isListening,
                    modelName: _config.model,
                    onOutfitChanged: (o) {
                      setState(() => _outfit = o);
                      _storage.saveOutfit(o);
                    },
                    onRouteChanged: (r) {
                      setState(() => _route = r);
                      _storage.saveRoute(r);
                    },
                    onSendQuick: (t, att) => _sendMessage(t, attachment: att),
                    onSpeakText: (t) => _voice.speak(t, _voiceSettings),
                    onToggleAutoSpeak: () {
                      setState(() {
                        _voiceSettings = _voiceSettings.copyWith(autoSpeak: !_voiceSettings.autoSpeak);
                      });
                    },
                    onToggleVoiceInput: _toggleVoiceInput,
                    onOpenChat: () => setState(() => _tabIndex = 1),
                  ),
                  DispatchScreen(
                    route: _route,
                    outfit: _outfit,
                    messages: _messages,
                    tasks: _tasks,
                    approvals: _approvals,
                    isGenerating: _isGenerating,
                    onSend: (t) => _sendMessage(t),
                    onClearChat: () {
                      setState(() => _messages = []);
                      _storage.saveMessages(_messages);
                    },
                    onAddTask: (title, note, priority) {
                      final t = TaskItem(
                        id: _uuid.v4(),
                        title: title,
                        note: note,
                        priority: priority,
                        createdAt: DateTime.now(),
                      );
                      setState(() => _tasks = [t, ..._tasks]);
                      _storage.saveTasks(_tasks);
                    },
                    onToggleTask: (id) {
                      setState(() {
                        _tasks = _tasks.map((t) => t.id == id ? t.copyWith(done: !t.done) : t).toList();
                      });
                      _storage.saveTasks(_tasks);
                    },
                    onDeleteTask: (id) {
                      setState(() => _tasks = _tasks.where((t) => t.id != id).toList());
                      _storage.saveTasks(_tasks);
                    },
                    onDecideApproval: (id, state) async {
                      setState(() {
                        _approvals = _approvals.map((a) => a.id == id ? a.copyWith(state: state) : a).toList();
                      });
                      if (state == ApprovalState.approved) {
                        final appr = _approvals.firstWhere((a) => a.id == id);
                        final node = _nodes.firstWhere(
                          (n) => n.name == appr.nodeName,
                          orElse: () => _nodes.first,
                        );
                        final out = await _nodeAdapter.executeCommand(node, appr.command);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(out.length > 80 ? '${out.substring(0, 80)}...' : out)),
                        );
                      }
                    },
                  ),
                  ProtocolScreen(
                    route: _route,
                    outfit: _outfit,
                    earthOnline: _config.earthOnline,
                    memoryPolicy: _memoryPolicy,
                    memories: _memories,
                    onRouteChanged: (r) {
                      setState(() => _route = r);
                      _storage.saveRoute(r);
                    },
                    onOutfitChanged: (o) {
                      setState(() => _outfit = o);
                      _storage.saveOutfit(o);
                    },
                    onEarthOnlineChanged: (v) {
                      final next = _config.copyWith(earthOnline: v);
                      setState(() => _config = next);
                      _storage.saveConfig(next);
                    },
                    onMemoryPolicyChanged: (p) {
                      setState(() => _memoryPolicy = p);
                      _storage.saveMemoryPolicy(p);
                    },
                    onAddMemory: (content) {
                      final entry = MemoryEntry(id: _uuid.v4(), content: content, createdAt: DateTime.now());
                      setState(() => _memories = [entry, ..._memories]);
                      _storage.saveMemories(_memories);
                    },
                    onDeleteMemory: (id) {
                      setState(() => _memories = _memories.where((m) => m.id != id).toList());
                      _storage.saveMemories(_memories);
                    },
                  ),
                  SettingsScreen(
                    route: _route,
                    config: _config,
                    nodes: _nodes,
                    onSaveConfig: (cfg) {
                      setState(() => _config = cfg);
                      _storage.saveConfig(cfg);
                    },
                    onAddNode: (name, host, port, user, proto) {
                      final node = RemoteAgentNode(
                        id: _uuid.v4(),
                        name: name,
                        host: host,
                        port: port,
                        username: user,
                        protocol: proto,
                      );
                      setState(() => _nodes = [..._nodes, node]);
                      _storage.saveNodes(_nodes);
                    },
                    onPingNode: (id) async {
                      final idx = _nodes.indexWhere((n) => n.id == id);
                      if (idx == -1) return;
                      final res = await _nodeAdapter.ping(_nodes[idx]);
                      if (!mounted) return;
                      setState(() {
                        final copy = List<RemoteAgentNode>.from(_nodes);
                        copy[idx] = res;
                        _nodes = copy;
                      });
                    },
                    onDeleteNode: (id) {
                      setState(() => _nodes = _nodes.where((n) => n.id != id).toList());
                      _storage.saveNodes(_nodes);
                    },
                  ),
                ],
              ),
              bottomNavigationBar: SafeArea(
                top: false,
                child: Container(
                  decoration: const BoxDecoration(
                    color: RedTechTheme.surface,
                    border: Border(top: BorderSide(color: RedTechTheme.borderSoft)),
                  ),
                  child: Row(
                    children: [
                      _navItem(0, Icons.auto_awesome_outlined, '伴侣舱', accent),
                      _navItem(1, Icons.terminal_outlined, '调度台', accent),
                      _navItem(2, Icons.account_tree_outlined, '档案', accent),
                      _navItem(3, Icons.settings_input_antenna_outlined, '链路', accent),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
