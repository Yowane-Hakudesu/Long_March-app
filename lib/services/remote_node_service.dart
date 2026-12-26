import 'dart:async';
import 'dart:convert';
import 'package:dartssh2/dartssh2.dart';
import '../models/loji_models.dart';

abstract class RemoteNodeAdapter {
  Future<RemoteAgentNode> ping(RemoteAgentNode node);
  Future<String> executeCommand(RemoteAgentNode node, String command);
}

class LiveSshNodeAdapter implements RemoteNodeAdapter {
  @override
  Future<RemoteAgentNode> ping(RemoteAgentNode node) async {
    if (node.protocol == RemoteProtocol.localAgent) {
      return node.copyWith(status: NodeStatus.online, lastLatency: '1ms');
    }
    final sw = Stopwatch()..start();
    try {
      final socket = await SSHSocket.connect(
        node.host,
        node.port,
        timeout: const Duration(seconds: 6),
      );
      final client = SSHClient(
        socket,
        username: node.username,
        onPasswordRequest: () => node.password,
      );
      await client.authenticated.timeout(const Duration(seconds: 6));
      sw.stop();
      client.close();
      return node.copyWith(
        status: NodeStatus.online,
        lastLatency: '${sw.elapsedMilliseconds}ms',
      );
    } catch (_) {
      return node.copyWith(status: NodeStatus.offline, lastLatency: 'ERR');
    }
  }

  @override
  Future<String> executeCommand(RemoteAgentNode node, String command) async {
    if (node.protocol == RemoteProtocol.localAgent) {
      return '[LOCAL] 暂未启用本机 Shell，仅远程 SSH 支持直接执行: $command';
    }
    try {
      final socket = await SSHSocket.connect(
        node.host,
        node.port,
        timeout: const Duration(seconds: 8),
      );
      final client = SSHClient(
        socket,
        username: node.username,
        onPasswordRequest: () => node.password,
      );
      await client.authenticated;
      final outBytes = await client.run(command);
      client.close();
      final out = utf8.decode(outBytes, allowMalformed: true).trim();
      return out.isEmpty ? '[OK] 命令已执行，无标准输出。' : out;
    } catch (e) {
      return '[SSH ERROR] $e';
    }
  }
}
