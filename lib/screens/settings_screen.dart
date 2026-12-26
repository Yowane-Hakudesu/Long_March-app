import 'package:flutter/material.dart';
import '../models/loji_models.dart';
import '../services/deepseek_client.dart';
import '../theme/red_tech_theme.dart';

class SettingsScreen extends StatefulWidget {
  final LojiRouteMode route;
  final DeepSeekConfig config;
  final List<RemoteAgentNode> nodes;
  final ValueChanged<DeepSeekConfig> onSaveConfig;
  final void Function(String name, String host, int port, String user, RemoteProtocol protocol) onAddNode;
  final ValueChanged<String> onPingNode;
  final ValueChanged<String> onDeleteNode;

  const SettingsScreen({
    super.key,
    required this.route,
    required this.config,
    required this.nodes,
    required this.onSaveConfig,
    required this.onAddNode,
    required this.onPingNode,
    required this.onDeleteNode,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _urlCtrl;
  late final TextEditingController _keyCtrl;
  late final TextEditingController _modelCtrl;
  late double _temp;
  late bool _stream;
  late bool _splitMessages;
  bool _obscureKey = true;
  bool _testing = false;
  String? _testResult;

  final _client = DeepSeekClient();

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.config.baseUrl);
    _keyCtrl = TextEditingController(text: widget.config.apiKey);
    _modelCtrl = TextEditingController(text: widget.config.model);
    _temp = widget.config.temperature;
    _stream = widget.config.streamEnabled;
    _splitMessages = widget.config.splitMessages;
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  DeepSeekConfig _collect() => widget.config.copyWith(
        baseUrl: _urlCtrl.text.trim(),
        apiKey: _keyCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        temperature: _temp,
        streamEnabled: _stream,
        splitMessages: _splitMessages,
      );

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _testResult = null;
    });
    final res = await _client.testConnection(_collect());
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testResult = res;
    });
  }

  void _save() {
    widget.onSaveConfig(_collect());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存 DeepSeek 兼容神经链路配置')),
    );
  }

  void _showAddNodeDialog() {
    final nameCtrl = TextEditingController();
    final hostCtrl = TextEditingController(text: '192.168.1.100');
    final portCtrl = TextEditingController(text: '22');
    final userCtrl = TextEditingController(text: 'root');
    var proto = RemoteProtocol.ssh;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          backgroundColor: RedTechTheme.surface,
          title: const Text('添加远程 Agent / SSH 节点', style: TextStyle(fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: '节点名称（如 主力开发机）')),
                const SizedBox(height: 8),
                TextField(controller: hostCtrl, decoration: const InputDecoration(hintText: '主机地址 / IP / 域名')),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextField(controller: portCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '端口'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: userCtrl, decoration: const InputDecoration(hintText: '用户名'))),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<RemoteProtocol>(
                  initialValue: proto,
                  dropdownColor: RedTechTheme.surfaceElevated,
                  items: const [
                    DropdownMenuItem(value: RemoteProtocol.ssh, child: Text('SSH 直连（Linux/PC）')),
                    DropdownMenuItem(value: RemoteProtocol.dshRemote, child: Text('DSH Remote（远程 Harness）')),
                    DropdownMenuItem(value: RemoteProtocol.localAgent, child: Text('本机引擎（Android）')),
                  ],
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => proto = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty && hostCtrl.text.trim().isNotEmpty) {
                  widget.onAddNode(
                    nameCtrl.text.trim(),
                    hostCtrl.text.trim(),
                    int.tryParse(portCtrl.text.trim()) ?? 22,
                    userCtrl.text.trim().isEmpty ? 'root' : userCtrl.text.trim(),
                    proto,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('添加节点'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = RedTechTheme.accentForRoute(widget.route);

    return Scaffold(
      appBar: AppBar(
        title: const Text('神经链路', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text(
            'DEEPSEEK / OPENAI 兼容配置',
            style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: RedTechTheme.textMuted),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(labelText: 'Base URL', hintText: 'https://api.deepseek.com'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _keyCtrl,
                    obscureText: _obscureKey,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: 'sk-...',
                      suffixIcon: IconButton(
                        icon: Icon(_obscureKey ? Icons.visibility_off : Icons.visibility, size: 18),
                        onPressed: () => setState(() => _obscureKey = !_obscureKey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _modelCtrl,
                    decoration: const InputDecoration(labelText: 'Model', hintText: 'deepseek-chat / deepseek-reasoner'),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('deepseek-chat', style: TextStyle(fontSize: 11.5)),
                        onPressed: () => setState(() => _modelCtrl.text = 'deepseek-chat'),
                      ),
                      ActionChip(
                        label: const Text('deepseek-reasoner', style: TextStyle(fontSize: 11.5)),
                        onPressed: () => setState(() => _modelCtrl.text = 'deepseek-reasoner'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text('Temperature: ${_temp.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12.5)),
                      Expanded(
                        child: Slider(
                          value: _temp,
                          min: 0,
                          max: 1.5,
                          activeColor: accent,
                          onChanged: (v) => setState(() => _temp = v),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: accent,
                    title: const Text('流式响应（SSE）', style: TextStyle(fontSize: 13.5)),
                    value: _stream,
                    onChanged: (v) => setState(() => _stream = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: accent,
                    title: const Text('分段拟人发送（多气泡）', style: TextStyle(fontSize: 13.5)),
                    subtitle: const Text('将长回复拆成 2–3 条短消息间隔发出', style: TextStyle(fontSize: 11, color: RedTechTheme.textMuted)),
                    value: _splitMessages,
                    onChanged: (v) => setState(() => _splitMessages = v),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _testing ? null : _test,
                          icon: _testing
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.network_check, size: 16),
                          label: const Text('测试连通'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: accent),
                          onPressed: _save,
                          icon: const Icon(Icons.save_outlined, size: 16),
                          label: const Text('保存配置'),
                        ),
                      ),
                    ],
                  ),
                  if (_testResult != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _testResult!,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: _testResult!.startsWith('OK') ? RedTechTheme.terminalGreen : RedTechTheme.signalRed,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text(
                '远程 SSH / AGENT 节点（DSH GO 对标）',
                style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: RedTechTheme.textMuted),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _showAddNodeDialog,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('新增节点'),
              ),
            ],
          ),
          ...widget.nodes.map((n) {
            final online = n.status == NodeStatus.online;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: (online ? RedTechTheme.terminalGreen : RedTechTheme.textMuted).withValues(alpha: 0.16),
                  child: Icon(
                    n.protocol == RemoteProtocol.localAgent ? Icons.phone_android : Icons.dns_outlined,
                    color: online ? RedTechTheme.terminalGreen : RedTechTheme.textSecondary,
                    size: 18,
                  ),
                ),
                title: Text(n.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text(
                  '${n.protocolLabel} · ${n.username}@${n.host}:${n.port}${n.lastLatency != null ? ' · ${n.lastLatency}' : ''}',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: RedTechTheme.textSecondary),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '检测节点',
                      icon: const Icon(Icons.bolt_rounded, size: 18),
                      onPressed: () => widget.onPingNode(n.id),
                    ),
                    IconButton(
                      tooltip: '移除',
                      icon: const Icon(Icons.delete_outline, size: 18, color: RedTechTheme.textMuted),
                      onPressed: () => widget.onDeleteNode(n.id),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          const Text(
            '// 远程节点接口已按 RemoteNodeAdapter 抽象；安装 dartssh2 后可切换为真实 SSH 会话与 DSH Remote 隧道。',
            style: TextStyle(fontFamily: 'monospace', fontSize: 10.5, color: RedTechTheme.textMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
