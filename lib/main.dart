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
  final _nodeAdapter = SimulatedRemoteAdapter();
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
                title: '配置 DeepSeek API 密钥并完成首次连通测试',
                note: '在底部「链路」页填写 api.deepseek.com 与 Key',
                priority: TaskPriority.high,
                sector: '初始化调度',
                createdAt: DateTime.now(),
              ),
              TaskItem(
                id: _uuid.v4(),
                title: '测试语音输入与自动 TTS 朗读',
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
                name: '主力电脑 / DSH Remote（待配置）',
                host: '192.168.1.100',
                port: 22,
                username: 'dev',
                protocol: RemoteProtocol.dshRemote,
              ),
            ];
      _approvals = [
        ToolApprovalItem(
          id: 'appr-demo-1',
          nodeName: '主力电脑 / DSH Remote',
          command: 'git status && flutter analyze',
          reason: '征酱请求检查远端项目工作区状态（示例核准单）',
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

  Future<void> _sendMessage(String text) async {
    final userMsg = ChatMessage(
      id: _uuid.v4(),
      role: 'user',
      content: text,
      timestamp: DateTime.now(),
      outfit: _outfit,
      route: _route,
    );
    setState(() {
      _messages = [..._messages, userMsg];
      _isGenerating = true;
    });
    await _storage.saveMessages(_messages);

    if (!_config.isConfigured) {
      final reply = ChatMessage(
        id: _uuid.v4(),
        role: 'assistant',
        content: '检测到尚未配置 API Key。\n\n请切换到 **「链路」** 页面填入你的 DeepSeek Key（或任意 OpenAI 兼容接口）后重试。\n\n// 离线模式下我先帮你守着终端。',
        timestamp: DateTime.now(),
        outfit: _outfit,
        route: _route,
      );
      setState(() {
        _messages = [..._messages, reply];
        _isGenerating = false;
      });
      if (_voiceSettings.autoSpeak) {
        await _voice.speak(reply.content, _voiceSettings);
      }
      await _storage.saveMessages(_messages);
      return;
    }

    final assistantId = _uuid.v4();
    final placeholder = ChatMessage(
      id: assistantId,
      role: 'assistant',
      content: '',
      timestamp: DateTime.now(),
      outfit: _outfit,
      route: _route,
    );
    setState(() => _messages = [..._messages, placeholder]);

    final systemPrompt = LojiPromptBuilder.buildSystemPrompt(
      route: _route,
      outfit: _outfit,
      earthOnline: _config.earthOnline,
      memoryPolicy: _memoryPolicy,
      memories: _memories,
    );

    final historySnapshot = _messages.where((m) => m.id != assistantId).toList();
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
        setState(() {
          final idx = _messages.indexWhere((m) => m.id == assistantId);
          if (idx != -1) {
            final updated = List<ChatMessage>.from(_messages);
            updated[idx] = updated[idx].copyWith(
              content: accContent,
              reasoningContent: accReasoning,
            );
            _messages = updated;
          }
        });
      }
      if (_voiceSettings.autoSpeak && accContent.trim().isNotEmpty) {
        await _voice.speak(accContent, _voiceSettings);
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
      if (mounted) {
        setState(() => _isGenerating = false);
      }
      await _storage.saveMessages(_messages);
    }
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
                    onOutfitChanged: (o) {
                      setState(() => _outfit = o);
                      _storage.saveOutfit(o);
                    },
                    onRouteChanged: (r) {
                      setState(() => _route = r);
                      _storage.saveRoute(r);
                    },
                    onSendQuick: _sendMessage,
                    onSpeakText: (t) => _voice.speak(t, _voiceSettings),
                    onToggleAutoSpeak: () {
                      setState(() {
                        _voiceSettings = _voiceSettings.copyWith(
                          autoSpeak: !_voiceSettings.autoSpeak,
                        );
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
                    onSend: _sendMessage,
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
                        _tasks = _tasks
                            .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
                            .toList();
                      });
                      _storage.saveTasks(_tasks);
                    },
                    onDeleteTask: (id) {
                      setState(() => _tasks = _tasks.where((t) => t.id != id).toList());
                      _storage.saveTasks(_tasks);
                    },
                    onDecideApproval: (id, state) {
                      setState(() {
                        _approvals = _approvals
                            .map((a) => a.id == id ? a.copyWith(state: state) : a)
                            .toList();
                      });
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
                      final entry = MemoryEntry(
                        id: _uuid.v4(),
                        content: content,
                        createdAt: DateTime.now(),
                      );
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
              bottomNavigationBar: NavigationBar(
                backgroundColor: RedTechTheme.surface,
                indicatorColor: accent.withValues(alpha: 0.22),
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: '伴侣舱'),
                  NavigationDestination(icon: Icon(Icons.terminal_outlined), selectedIcon: Icon(Icons.terminal), label: '调度台'),
                  NavigationDestination(icon: Icon(Icons.account_tree_outlined), selectedIcon: Icon(Icons.account_tree), label: '档案'),
                  NavigationDestination(icon: Icon(Icons.settings_input_antenna_outlined), selectedIcon: Icon(Icons.settings_input_antenna), label: '链路'),
                ],
              ),
            ),
    );
  }
}
