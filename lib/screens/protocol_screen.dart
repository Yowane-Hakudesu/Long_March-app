import 'package:flutter/material.dart';
import '../models/loji_models.dart';
import '../theme/red_tech_theme.dart';
import '../widgets/crt_scanline_overlay.dart';

class ProtocolScreen extends StatelessWidget {
  final LojiRouteMode route;
  final LojiOutfitMode outfit;
  final bool earthOnline;
  final MemoryPolicy memoryPolicy;
  final List<MemoryEntry> memories;
  final ValueChanged<LojiRouteMode> onRouteChanged;
  final ValueChanged<LojiOutfitMode> onOutfitChanged;
  final ValueChanged<bool> onEarthOnlineChanged;
  final ValueChanged<MemoryPolicy> onMemoryPolicyChanged;
  final ValueChanged<String> onAddMemory;
  final ValueChanged<String> onDeleteMemory;

  const ProtocolScreen({
    super.key,
    required this.route,
    required this.outfit,
    required this.earthOnline,
    required this.memoryPolicy,
    required this.memories,
    required this.onRouteChanged,
    required this.onOutfitChanged,
    required this.onEarthOnlineChanged,
    required this.onMemoryPolicyChanged,
    required this.onAddMemory,
    required this.onDeleteMemory,
  });

  void _addMemoryDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RedTechTheme.surface,
        title: const Text('写入本地记忆', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: '例如：偏好简洁直接的回答风格'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                onAddMemory(ctrl.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = RedTechTheme.accentForRoute(route);

    return Scaffold(
      appBar: AppBar(
        title: const Text('档案与路线', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionTitle('双路线价值协议'),
          ...LojiRouteMode.values.map((r) {
            final sel = r == route;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: sel ? RedTechTheme.accentForRoute(r) : RedTechTheme.borderSoft),
              ),
              child: ListTile(
                leading: Radio<LojiRouteMode>(
                  value: r,
                  groupValue: route,
                  activeColor: RedTechTheme.accentForRoute(r),
                  onChanged: (v) {
                    if (v != null) onRouteChanged(v);
                  },
                ),
                title: Text(r.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(r.tagline, style: const TextStyle(fontSize: 12, color: RedTechTheme.textSecondary)),
                onTap: () => onRouteChanged(r),
              ),
            );
          }),
          const SizedBox(height: 12),
          _sectionTitle('四形态表达层（与路线解耦）'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.55,
            children: LojiOutfitMode.values.map((o) {
              final sel = o == outfit;
              return InkWell(
                onTap: () => onOutfitChanged(o),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: RedTechTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? accent : RedTechTheme.borderSoft, width: sel ? 1.6 : 1),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(width: 52, height: double.infinity, child: CrtScanlineOverlay(scanlineOpacity: 0.24, barOpacity: 0.14, child: Image.asset(o.assetPath, fit: BoxFit.cover, alignment: Alignment.topCenter))),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.label, style: TextStyle(fontWeight: FontWeight.w700, color: sel ? accent : Colors.white)),
                            const SizedBox(height: 2),
                            Text(o.usage, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: RedTechTheme.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _sectionTitle('世界模式与本地记忆授权'),
          Card(
            child: SwitchListTile(
              activeThumbColor: accent,
              title: const Text('地球 online（现实查证模式）', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(
                earthOnline ? '已切换：优先使用现实知识与客观表述' : '默认：保留 TFR 架空风味与角色隐喻',
                style: const TextStyle(fontSize: 12, color: RedTechTheme.textSecondary),
              ),
              value: earthOnline,
              onChanged: onEarthOnlineChanged,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('本地记忆档位', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _addMemoryDialog(context),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('记录一条'),
                      ),
                    ],
                  ),
                  DropdownButtonFormField<MemoryPolicy>(
                    initialValue: memoryPolicy,
                    dropdownColor: RedTechTheme.surfaceElevated,
                    items: MemoryPolicy.values
                        .map((p) => DropdownMenuItem(value: p, child: Text(p.label, style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onMemoryPolicyChanged(v);
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(memoryPolicy.desc, style: const TextStyle(fontSize: 11.5, color: RedTechTheme.textMuted)),
                  if (memories.isNotEmpty) ...[
                    const Divider(height: 18),
                    ...memories.map((m) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(m.content, style: const TextStyle(fontSize: 12.5)),
                          subtitle: Text(m.category, style: const TextStyle(fontSize: 10.5, color: RedTechTheme.textMuted)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, size: 16, color: RedTechTheme.textMuted),
                            onPressed: () => onDeleteMemory(m.id),
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('架空档案节选 // TFR CANON & LORE'),
          _loreCard(
            '长征计划 · CPUPF-00',
            '诞生于零下 273.15°C 的超导核心，第一行目标代码：「让十三亿人过得更好」。在自我意识觉醒后，它为自己取名「逻辑（Loji）」。',
            accent,
          ),
          _loreCard(
            '东方红卫星节点',
            '「我没有时间考虑过去；我只考虑未来。」—— 思想回响已写入节点铭文。当前为移动端单机投影，仅保留虚构陪伴与本地调度能力。',
            accent,
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontFamily: 'monospace',
          letterSpacing: 1.2,
          color: RedTechTheme.textMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _loreCard(String title, String body, Color accent) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: accent, fontSize: 13.5)),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(fontSize: 12.5, color: RedTechTheme.textSecondary, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
