import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/loji_models.dart';

class LocalStorageService {
  static const _kConfig = 'czj_deepseek_config_v1';
  static const _kRoute = 'czj_route_v1';
  static const _kOutfit = 'czj_outfit_v1';
  static const _kMemPolicy = 'czj_mem_policy_v1';
  static const _kMessages = 'czj_messages_v1';
  static const _kTasks = 'czj_tasks_v1';
  static const _kMemories = 'czj_memories_v1';
  static const _kNodes = 'czj_remote_nodes_v1';

  Future<DeepSeekConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kConfig);
    if (raw == null) return const DeepSeekConfig();
    try {
      return DeepSeekConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const DeepSeekConfig();
    }
  }

  Future<void> saveConfig(DeepSeekConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kConfig, jsonEncode(config.toJson()));
  }

  Future<LojiRouteMode> loadRoute() async {
    final prefs = await SharedPreferences.getInstance();
    return LojiRouteModeExt.fromString(prefs.getString(_kRoute));
  }

  Future<void> saveRoute(LojiRouteMode route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kRoute, route.id);
  }

  Future<LojiOutfitMode> loadOutfit() async {
    final prefs = await SharedPreferences.getInstance();
    return LojiOutfitModeExt.fromString(prefs.getString(_kOutfit));
  }

  Future<void> saveOutfit(LojiOutfitMode outfit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kOutfit, outfit.id);
  }

  Future<MemoryPolicy> loadMemoryPolicy() async {
    final prefs = await SharedPreferences.getInstance();
    return MemoryPolicyExt.fromString(prefs.getString(_kMemPolicy));
  }

  Future<void> saveMemoryPolicy(MemoryPolicy policy) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMemPolicy, policy.name);
  }

  Future<List<ChatMessage>> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kMessages);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final capped = messages.length > 120 ? messages.sublist(messages.length - 120) : messages;
    await prefs.setString(_kMessages, jsonEncode(capped.map((e) => e.toJson()).toList()));
  }

  Future<List<TaskItem>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTasks);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => TaskItem.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTasks, jsonEncode(tasks.map((e) => e.toJson()).toList()));
  }

  Future<List<MemoryEntry>> loadMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kMemories);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => MemoryEntry.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMemories(List<MemoryEntry> memories) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMemories, jsonEncode(memories.map((e) => e.toJson()).toList()));
  }

  Future<List<RemoteAgentNode>> loadNodes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kNodes);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => RemoteAgentNode.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNodes(List<RemoteAgentNode> nodes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNodes, jsonEncode(nodes.map((e) => e.toJson()).toList()));
  }
}
