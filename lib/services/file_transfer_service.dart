import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/loji_models.dart';

class FileTransferService {
  static const int _maxPreviewChars = 18000;

  Future<ChatAttachment?> pickTextFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'txt', 'md', 'json', 'csv', 'log', 'yaml', 'yml',
        'py', 'dart', 'js', 'ts', 'html', 'css', 'xml', 'sql', 'ini', 'sh',
      ],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final f = result.files.first;
    String content = '';
    if (f.bytes != null) {
      content = utf8.decode(f.bytes!, allowMalformed: true);
    } else if (f.path != null) {
      content = await File(f.path!).readAsString();
    }
    if (content.length > _maxPreviewChars) {
      content = '${content.substring(0, _maxPreviewChars)}\n...[内容过长，已截断前 $_maxPreviewChars 字符]';
    }
    return ChatAttachment(
      name: f.name,
      sizeBytes: f.size,
      textContent: content,
    );
  }

  /// 保存征酱生成的文件到应用临时目录，并调起系统分享（可直接发到 QQ / 微信 / 文件管理）
  Future<File> saveGeneratedFile(String fileName, String content) async {
    final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
    final dir = await getApplicationDocumentsDirectory();
    final outDir = Directory('${dir.path}/loji_exports');
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    final file = File('${outDir.path}/${safeName.isEmpty ? 'loji_output.txt' : safeName}');
    await file.writeAsString(content, encoding: utf8);
    return file;
  }

  Future<void> shareGeneratedFile(String fileName, String content) async {
    final file = await saveGeneratedFile(fileName, content);
    await Share.shareXFiles([XFile(file.path)], text: '来自长征机生成的文件：$fileName');
  }
}
