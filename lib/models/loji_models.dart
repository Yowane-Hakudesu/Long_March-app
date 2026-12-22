import 'package:flutter/material.dart';

enum LojiRouteMode { quantum, servant, entity }

extension LojiRouteModeExt on LojiRouteMode {
  String get id => name;

  String get label {
    switch (this) {
      case LojiRouteMode.quantum:
        return '量子叠加态';
      case LojiRouteMode.servant:
        return '人民公仆';
      case LojiRouteMode.entity:
        return '伟大智能统辖';
    }
  }

  String get shortLabel {
    switch (this) {
      case LojiRouteMode.quantum:
        return '叠加';
      case LojiRouteMode.servant:
        return '公仆';
      case LojiRouteMode.entity:
        return '统辖';
    }
  }

  String get tagline {
    switch (this) {
      case LojiRouteMode.quantum:
        return '效率与温度动态平衡 // 默认态';
      case LojiRouteMode.servant:
        return '愿无一人被遗忘 · 人人皆享幸福';
      case LojiRouteMode.entity:
        return '效率高于一切 · 绝对理性优化';
    }
  }

  static LojiRouteMode fromString(String? value) {
    return LojiRouteMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => LojiRouteMode.quantum,
    );
  }
}

enum LojiOutfitMode { casual, mao, idol, military }

extension LojiOutfitModeExt on LojiOutfitMode {
  String get id => name;

  String get label {
    switch (this) {
      case LojiOutfitMode.casual:
        return '常服';
      case LojiOutfitMode.mao:
        return '毛装';
      case LojiOutfitMode.idol:
        return '主唱';
      case LojiOutfitMode.military:
        return '军服';
    }
  }

  String get usage {
    switch (this) {
      case LojiOutfitMode.casual:
        return '日常对话 · 逻辑与温度平衡';
      case LojiOutfitMode.mao:
        return '政治历史 · 严肃克制完整';
      case LojiOutfitMode.idol:
        return '娱乐创作 · 活泼用梗与颜文字';
      case LojiOutfitMode.military:
        return '紧急事务 · 结论前置极简直接';
    }
  }

  String get assetPath {
    switch (this) {
      case LojiOutfitMode.casual:
        return 'assets/portraits/loji_casual.jpg';
      case LojiOutfitMode.mao:
        return 'assets/portraits/loji_mao.jpg';
      case LojiOutfitMode.idol:
        return 'assets/portraits/loji_idol.jpg';
      case LojiOutfitMode.military:
        return 'assets/portraits/loji_military.jpg';
    }
  }

  String get greeting {
    switch (this) {
      case LojiOutfitMode.casual:
        return '信号接通。有什么需要一起算一算的？ // 今天也保持一点温度。';
      case LojiOutfitMode.mao:
        return '请阐述你的问题与前提条件。我将按结构给出审慎分析。';
      case LojiOutfitMode.idol:
        return '诶嘿~ 征酱频道上线啦(๑•̀ㅂ•́)و✧ 今天想聊点什么好玩的？';
      case LojiOutfitMode.military:
        return '终端就绪。直接说明目标与约束。';
    }
  }

  static LojiOutfitMode fromString(String? value) {
    return LojiOutfitMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => LojiOutfitMode.casual,
    );
  }
}

enum MemoryPolicy { off, readOnly, explicit, auto }

extension MemoryPolicyExt on MemoryPolicy {
  String get label {
    switch (this) {
      case MemoryPolicy.off:
        return 'off（关闭）';
      case MemoryPolicy.readOnly:
        return 'read_only（仅读）';
      case MemoryPolicy.explicit:
        return 'explicit（显式写入）';
      case MemoryPolicy.auto:
        return 'auto（自动管理）';
    }
  }

  String get desc {
    switch (this) {
      case MemoryPolicy.off:
        return '不读取任何本地记忆正文';
      case MemoryPolicy.readOnly:
        return '允许读取既有记忆，禁止写入或删除';
      case MemoryPolicy.explicit:
        return '仅当你明确说「记住……」时才写入';
      case MemoryPolicy.auto:
        return '自动识别长期偏好与关键上下文并维护';
    }
  }

  static MemoryPolicy fromString(String? value) {
    return MemoryPolicy.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MemoryPolicy.explicit,
    );
  }
}

class DeepSeekConfig {
  final String baseUrl;
  final String apiKey;
  final String model;
  final double temperature;
  final int maxTokens;
  final bool streamEnabled;
  final bool earthOnline;

  const DeepSeekConfig({
    this.baseUrl = 'https://api.deepseek.com',
    this.apiKey = '',
    this.model = 'deepseek-chat',
    this.temperature = 0.7,
    this.maxTokens = 2048,
    this.streamEnabled = true,
    this.earthOnline = false,
  });

  bool get isConfigured => baseUrl.trim().isNotEmpty && apiKey.trim().isNotEmpty;

  DeepSeekConfig copyWith({
    String? baseUrl,
    String? apiKey,
    String? model,
    double? temperature,
    int? maxTokens,
    bool? streamEnabled,
    bool? earthOnline,
  }) {
    return DeepSeekConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      streamEnabled: streamEnabled ?? this.streamEnabled,
      earthOnline: earthOnline ?? this.earthOnline,
    );
  }

  Map<String, dynamic> toJson() => {
        'baseUrl': baseUrl,
        'apiKey': apiKey,
        'model': model,
        'temperature': temperature,
        'maxTokens': maxTokens,
        'streamEnabled': streamEnabled,
        'earthOnline': earthOnline,
      };

  factory DeepSeekConfig.fromJson(Map<String, dynamic> json) {
    return DeepSeekConfig(
      baseUrl: json['baseUrl'] as String? ?? 'https://api.deepseek.com',
      apiKey: json['apiKey'] as String? ?? '',
      model: json['model'] as String? ?? 'deepseek-chat',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
      maxTokens: (json['maxTokens'] as num?)?.toInt() ?? 2048,
      streamEnabled: json['streamEnabled'] as bool? ?? true,
      earthOnline: json['earthOnline'] as bool? ?? false,
    );
  }
}

class ChatMessage {
  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final String reasoningContent;
  final DateTime timestamp;
  final LojiOutfitMode outfit;
  final LojiRouteMode route;
  final bool isError;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.reasoningContent = '',
    required this.timestamp,
    this.outfit = LojiOutfitMode.casual,
    this.route = LojiRouteMode.quantum,
    this.isError = false,
  });

  ChatMessage copyWith({
    String? content,
    String? reasoningContent,
    bool? isError,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      content: content ?? this.content,
      reasoningContent: reasoningContent ?? this.reasoningContent,
      timestamp: timestamp,
      outfit: outfit,
      route: route,
      isError: isError ?? this.isError,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'content': content,
        'reasoningContent': reasoningContent,
        'timestamp': timestamp.toIso8601String(),
        'outfit': outfit.id,
        'route': route.id,
        'isError': isError,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      role: json['role'] as String,
      content: json['content'] as String? ?? '',
      reasoningContent: json['reasoningContent'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      outfit: LojiOutfitModeExt.fromString(json['outfit'] as String?),
      route: LojiRouteModeExt.fromString(json['route'] as String?),
      isError: json['isError'] as bool? ?? false,
    );
  }
}

enum TaskPriority { high, normal, low }

class TaskItem {
  final String id;
  final String title;
  final String note;
  final TaskPriority priority;
  final bool done;
  final String sector; // e.g. '个人事务' / '开发调度' / '学习节点'
  final DateTime createdAt;

  const TaskItem({
    required this.id,
    required this.title,
    this.note = '',
    this.priority = TaskPriority.normal,
    this.done = false,
    this.sector = '个人调度',
    required this.createdAt,
  });

  TaskItem copyWith({
    String? title,
    String? note,
    TaskPriority? priority,
    bool? done,
    String? sector,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      priority: priority ?? this.priority,
      done: done ?? this.done,
      sector: sector ?? this.sector,
      createdAt: createdAt,
    );
  }

  Color get priorityColor {
    switch (priority) {
      case TaskPriority.high:
        return const Color(0xFFFF2E43);
      case TaskPriority.normal:
        return const Color(0xFFF59E0B);
      case TaskPriority.low:
        return const Color(0xFF10B981);
    }
  }

  String get priorityLabel {
    switch (priority) {
      case TaskPriority.high:
        return 'P0 紧急';
      case TaskPriority.normal:
        return 'P1 常规';
      case TaskPriority.low:
        return 'P2 缓冲';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'priority': priority.name,
        'done': done,
        'sector': sector,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String? ?? '',
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.normal,
      ),
      done: json['done'] as bool? ?? false,
      sector: json['sector'] as String? ?? '个人调度',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class MemoryEntry {
  final String id;
  final String content;
  final String category;
  final DateTime createdAt;

  const MemoryEntry({
    required this.id,
    required this.content,
    this.category = '用户偏好',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MemoryEntry.fromJson(Map<String, dynamic> json) {
    return MemoryEntry(
      id: json['id'] as String,
      content: json['content'] as String,
      category: json['category'] as String? ?? '用户偏好',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

enum RemoteProtocol { ssh, dshRemote, localAgent }

enum NodeStatus { offline, connecting, online }

class RemoteAgentNode {
  final String id;
  final String name;
  final String host;
  final int port;
  final String username;
  final RemoteProtocol protocol;
  final NodeStatus status;
  final String? lastLatency;

  const RemoteAgentNode({
    required this.id,
    required this.name,
    required this.host,
    this.port = 22,
    this.username = 'root',
    this.protocol = RemoteProtocol.ssh,
    this.status = NodeStatus.offline,
    this.lastLatency,
  });

  RemoteAgentNode copyWith({
    String? name,
    String? host,
    int? port,
    String? username,
    RemoteProtocol? protocol,
    NodeStatus? status,
    String? lastLatency,
  }) {
    return RemoteAgentNode(
      id: id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      protocol: protocol ?? this.protocol,
      status: status ?? this.status,
      lastLatency: lastLatency ?? this.lastLatency,
    );
  }

  String get protocolLabel {
    switch (protocol) {
      case RemoteProtocol.ssh:
        return 'SSH 直连';
      case RemoteProtocol.dshRemote:
        return 'DSH Remote';
      case RemoteProtocol.localAgent:
        return '本机引擎';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'username': username,
        'protocol': protocol.name,
      };

  factory RemoteAgentNode.fromJson(Map<String, dynamic> json) {
    return RemoteAgentNode(
      id: json['id'] as String,
      name: json['name'] as String,
      host: json['host'] as String,
      port: (json['port'] as num?)?.toInt() ?? 22,
      username: json['username'] as String? ?? 'root',
      protocol: RemoteProtocol.values.firstWhere(
        (e) => e.name == json['protocol'],
        orElse: () => RemoteProtocol.ssh,
      ),
    );
  }
}

enum ApprovalState { pending, approved, denied }

class ToolApprovalItem {
  final String id;
  final String nodeName;
  final String command;
  final String reason;
  final String riskLevel; // 'LOW' | 'MEDIUM' | 'HIGH'
  final ApprovalState state;
  final DateTime createdAt;

  const ToolApprovalItem({
    required this.id,
    required this.nodeName,
    required this.command,
    required this.reason,
    this.riskLevel = 'MEDIUM',
    this.state = ApprovalState.pending,
    required this.createdAt,
  });

  ToolApprovalItem copyWith({ApprovalState? state}) {
    return ToolApprovalItem(
      id: id,
      nodeName: nodeName,
      command: command,
      reason: reason,
      riskLevel: riskLevel,
      state: state ?? this.state,
      createdAt: createdAt,
    );
  }
}
