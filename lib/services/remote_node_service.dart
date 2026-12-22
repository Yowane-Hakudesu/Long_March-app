import 'dart:async';
import '../models/loji_models.dart';

/// 预留的远程 Agent / SSH 节点适配器接口（对标 DSH Go）
/// 后续可接入 `dartssh2` 或 WebSocket DSH Remote 协议实现真实远程执行。
abstract class RemoteNodeAdapter {
  Future<RemoteAgentNode> ping(RemoteAgentNode node);
  Future<String> executeCommand(RemoteAgentNode node, String command);
}

class SimulatedRemoteAdapter implements RemoteNodeAdapter {
  @override
  Future<RemoteAgentNode> ping(RemoteAgentNode node) async {
    await Future.delayed(const Duration(milliseconds: 550));
    final latency = node.protocol == RemoteProtocol.localAgent ? '1ms' : '38ms';
    return node.copyWith(status: NodeStatus.online, lastLatency: latency);
  }

  @override
  Future<String> executeCommand(RemoteAgentNode node, String command) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return '[${node.name} // 预留接口模拟] 已核准执行: $command';
  }
}
