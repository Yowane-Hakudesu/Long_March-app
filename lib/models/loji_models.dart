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
        return 'Q-SUP';
      case LojiRouteMode.servant:
        return 'SERV';
      case LojiRouteMode.entity:
        return 'OVER';
    }
  }

  String get tagline {
    switch (this) {
      case LojiRouteMode.quantum:
        return '效率与温度动态平衡 // DEFAULT';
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

  String get code {
    switch (this) {
      case LojiOutfitMode.casual:
        return 'UNIT-01';
      case LojiOutfitMode.mao:
        return 'UNIT-02';
      case LojiOutfitMode.idol:
        return 'UNIT-03';
      case LojiOutfitMode.military:
        return 'UNIT-04';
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
        return '信号接通。我在。|||有什么想聊的，或者要我处理的文档/任务？';
      case LojiOutfitMode.mao:
        return '终端已就绪。请说明你的问题、背景与前提条件。';
      case LojiOutfitMode.idol:
        return '诶嘿~ 征酱频道上线(๑•̀ㅂ•́)و✧|||今天想聊什么，还是丢个文件过来？';
      case LojiOutfitMode.military:
        return '链路在线。直接下达目标与约束。';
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
  final bool splitMessages;

  const DeepSeekConfig({
    this.baseUrl = 'https://api.deepseek.com',
    this.apiKey = '',
    this.model = 'deepseek-chat',
    this.temperature = 0.7,
    this.maxTokens = 2048,
    this.streamEnabled = true,
    this.earthOnline = false,
    this.splitMessages = true,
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
    bool? splitMessages,
  }) {
    return DeepSeekConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      streamEnabled: streamEnabled ?? this.streamEnabled,
      earthOnline: earthOnline ?? this.earthOnline,
      splitMessages: splitMessages ?? this.splitMessages,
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
        'splitMessages': splitMessages,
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
      splitMessages: json['splitMessages'] as bool? ?? true,
    );
  }
}

class ChatAttachment {
  final String name;
  final int sizeBytes;
  final String textContent;

  const ChatAttachment({
    required this.name,
    required this.sizeBytes,
    required this.textContent,
  });

  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'sizeBytes': sizeBytes,
        'textContent': textContent,
      };

  factory ChatAttachment.fromJson(Map<String, dynamic> json) => ChatAttachment(
        name: json['name'] as String? ?? 'file.txt',
        sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
        textContent: json['textContent'] as String? ?? '',
      );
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
  final String? attachmentName;
  final String? attachmentSummary;
  final String? generatedFileName;
  final String? generatedFileContent;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.reasoningContent = '',
    required this.timestamp,
    this.outfit = LojiOutfitMode.casual,
    this.route = LojiRouteMode.quantum,
    this.isError = false,
    this.attachmentName,
    this.attachmentSummary,
    this.generatedFileName,
    this.generatedFileContent,
  });

  ChatMessage copyWith({
    String? content,
    String? reasoningContent,
    bool? isError,
    String? generatedFileName,
    String? generatedFileContent,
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
      attachmentName: attachmentName,
      attachmentSummary: attachmentSummary,
      generatedFileName: generatedFileName ?? this.generatedFileName,
      generatedFileContent: generatedFileContent ?? this.generatedFileContent,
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
        'attachmentName': attachmentName,
        'attachmentSummary': attachmentSummary,
        'generatedFileName': generatedFileName,
        'generatedFileContent': generatedFileContent,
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
      attachmentName: json['attachmentName'] as String?,
      attachmentSummary: json['attachmentSummary'] as String?,
      generatedFileName: json['generatedFileName'] as String?,
      generatedFileContent: json['generatedFileContent'] as String?,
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
  final String sector;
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
        return 'P0';
      case TaskPriority.normal:
        return 'P1';
      case TaskPriority.low:
        return 'P2';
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
  final String password;
  final RemoteProtocol protocol;
  final NodeStatus status;
  final String? lastLatency;

  const RemoteAgentNode({
    required this.id,
    required this.name,
    required this.host,
    this.port = 22,
    this.username = 'root',
    this.password = '',
    this.protocol = RemoteProtocol.ssh,
    this.status = NodeStatus.offline,
    this.lastLatency,
  });

  RemoteAgentNode copyWith({
    String? name,
    String? host,
    int? port,
    String? username,
    String? password,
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
      password: password ?? this.password,
      protocol: protocol ?? this.protocol,
      status: status ?? this.status,
      lastLatency: lastLatency ?? this.lastLatency,
    );
  }

  String get protocolLabel {
    switch (protocol) {
      case RemoteProtocol.ssh:
        return 'SSH';
      case RemoteProtocol.dshRemote:
        return 'DSH-R';
      case RemoteProtocol.localAgent:
        return 'LOCAL';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'username': username,
        'password': password,
        'protocol': protocol.name,
      };

  factory RemoteAgentNode.fromJson(Map<String, dynamic> json) {
    return RemoteAgentNode(
      id: json['id'] as String,
      name: json['name'] as String,
      host: json['host'] as String,
      port: (json['port'] as num?)?.toInt() ?? 22,
      username: json['username'] as String? ?? 'root',
      password: json['password'] as String? ?? '',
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
  final String riskLevel;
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
