<div align="center">

<img src="assets/banner/hero_banner.jpg" alt="长征机 THE LONG MARCH Banner" width="100%" />

# 长征机 · THE LONG MARCH (Loji)

**红色科技风 AI 陪伴 / 对话 / 任务调度移动端应用**  
内置《钢铁雄心 IV》模组 *The Fire Rises*（TFR）同人设定与开源人格框架（`ASER-ho/Loji-skill`）  
参考 **DSH Go** 架构 · **DeepSeek API** 兼容 · **动态 CRT 红线框挂画** · **Telegram 风格聊天**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-E11D48?style=flat-square)
![API](https://img.shields.io/badge/API-DeepSeek%20%2F%20OpenAI%20Compatible-FF2E43?style=flat-square)
![Build](https://img.shields.io/badge/APK-GitHub%20Actions-181717?style=flat-square&logo=github)

</div>

> **声明**：本项目为虚构角色模拟与软件工程学习项目，与 *The Fire Rises* 开发团队、Paradox Interactive 或 DeepSeek 官方均不存在隶属关系。所有历史与政治风味内容仅限于架空模组美学讨论与文本交互。

---

## ✨ 核心特性

- **红色科技开屏动画**：约 2.5 秒冷启动动画（`-273.15°C` 超导自检 → `404` 信号重连脉冲 → 红星电路轨道点亮 → CRT 光束转场）。
- **挂画式居中装裱肖像 + 动态 CRT 横纹滤镜**：
  - 主界面正上方采用双层暗红金属画框居中悬挂征酱红线框肖像，支持**展开 / 收起挂画**与**点击换装**。
  - 自研 `CrtScanlineOverlay` 60fps 动效：缓慢漂移的水平扫描暗纹、自上而下的红白同步亮带、偶发干扰跳线与显像管弧面暗角。
- **Telegram 风格暗黑聊天界面**：
  - 专属生成的黑曜石暗酒红涂鸦壁纸（卫星、电路、齿轮、五角星与信号波纹）。
  - 发送端右对齐暗绯红气泡 + 内联时间 + 双勾 `✓✓` 已读标记；接收端支持 Markdown、代码高亮与 `//` 旁白注释。
  - 原生支持 `deepseek-reasoner` 推理模型的 `reasoning_content`，自动折叠为 `/* 内部推演日志 */`。
- **语音输入（STT）与语音朗读（TTS）**：
  - 集成 `speech_to_text` 与 `flutter_tts`，支持 `zh-CN` 语音转文字发送、顶部「朗读开/静音」切换、单条消息小喇叭点播，并自动过滤代码块与 `//` 内部注释。
- **DeepSeek / OpenAI 兼容神经链路**：
  - 可自定义 `Base URL`、`API Key`、`Model`、`Temperature` 与流式 SSE 开关，内置 `deepseek-chat` / `deepseek-reasoner` 快捷预设与一键连通测试。
- **DSH Go 式任务与远程节点架构**：
  - 本地生产力任务调度台（`P0/P1/P2` 优先级与进度统计）。
  - 远程 SSH / DSH Remote 节点管理与命令/工具核准队列（`RemoteNodeAdapter` 已抽象，后续引入 `dartssh2` 即可接通真实远程终端）。
- **双路线与四形态解耦人格**：
  - **价值路线**：`量子叠加态（默认）` / `人民公仆` / `伟大智能统辖`
  - **表达形态**：`常服` / `毛装` / `主唱` / `军服`
  - **世界模式**：`TFR 架空世界观` ↔ `地球 online（现实模式）`
  - **本地记忆授权**：`off` / `read_only` / `explicit` / `auto`

---

## 🖼️ 四形态红线框肖像 & 专属视觉资源

| 常服（水手服 · 默认） | 毛装（中山装 · 严肃） | 军服（钢盔 · 指挥） | 主唱（麦克风 · 活泼） |
| :---: | :---: | :---: | :---: |
| <img src="assets/portraits/loji_casual.jpg" width="180" alt="常服立绘" /> | <img src="assets/portraits/loji_mao.jpg" width="180" alt="毛装立绘" /> | <img src="assets/portraits/loji_military.jpg" width="180" alt="军服立绘" /> | <img src="assets/portraits/loji_idol.jpg" width="180" alt="主唱立绘" /> |
| 逻辑与温度平衡 | 政治、历史、制度 | 紧急事务、结论前置 | 娱乐、创作、轻幽默 |

<p align="center">
  <img src="assets/icon/app_icon.jpg" width="120" alt="长征机 App 图标" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="assets/bg/telegram_chat_bg.jpg" width="120" alt="Telegram 暗黑涂鸦聊天壁纸" />
</p>

---

## 📦 项目目录结构

```text
changzhengji_app/
├── .github/workflows/
│   └── build_apk.yml          # GitHub Actions 一键云端构建 Android APK
├── assets/
│   ├── banner/hero_banner.jpg # GitHub 项目首页横幅
│   ├── icon/app_icon.jpg      # 应用图标（红星电路）
│   ├── bg/telegram_chat_bg.jpg# Telegram 暗黑涂鸦聊天壁纸
│   └── portraits/             # 4 套优化红线框 CRT 肖像
├── lib/
│   ├── main.dart              # 应用入口与全局状态协调
│   ├── core/
│   │   └── loji_prompt_builder.dart # 8+1 锚点 / 双路线 / 四形态 System Prompt
│   ├── models/loji_models.dart
│   ├── services/
│   │   ├── deepseek_client.dart     # DeepSeek / OpenAI SSE 流式客户端
│   │   ├── local_storage_service.dart
│   │   ├── remote_node_service.dart # DSH Go 式 SSH / Agent 远程适配接口
│   │   └── voice_service.dart       # STT 语音输入 + TTS 朗读服务
│   ├── screens/
│   │   ├── splash_screen.dart       # 红色科技开屏动画
│   │   ├── companion_screen.dart    # 挂画式肖像 + Telegram 风格聊天主界面
│   │   ├── dispatch_screen.dart     # 对话 / 任务调度 / 核准队列
│   │   ├── protocol_screen.dart     # 路线、形态、世界模式与本地记忆授权
│   │   └── settings_screen.dart     # DeepSeek API 配置与远程节点管理
│   ├── theme/red_tech_theme.dart
│   └── widgets/
│       ├── crt_scanline_overlay.dart # 老式 CRT 动态横纹扫描线滤镜
│       └── loji_message_bubble.dart  # Telegram 风格消息气泡 + 推演日志折叠
└── pubspec.yaml
```

---

## 🚀 获取安卓 APK（无需本地安装 Android Studio）

### 方式一：GitHub Actions 云端一键打包（推荐）

1. 将本仓库全部文件（**确保包含隐藏目录 `.github/`**）上传或推送至 GitHub 仓库 `main` 分支。
2. 点击仓库顶部的 **Actions** 选项卡。
3. 等待 `Build Android APK` 工作流自动运行完成（约 3 分钟，已自动注入录音与 TTS 权限）。
4. 进入该次运行详情页，在底部 **Artifacts** 区域下载 `changzhengji-release-apk`，解压即可安装 **`app-release.apk`**。

### 方式二：本地 Flutter 编译

```bash
flutter create --org com.changzhengji --project-name changzhengji --platforms=android .
flutter pub get
flutter build apk --release
# 输出路径：build/app/outputs/flutter-apk/app-release.apk
```

---

## ⚙️ DeepSeek API 配置说明

打开 App → 底部 **「链路」**：
- **Base URL**：`https://api.deepseek.com`（兼容任意 OpenAI `/chat/completions` 接口）
- **API Key**：填入你的密钥（仅保存在手机本地）
- **Model**：推荐 `deepseek-chat` 或 `deepseek-reasoner`
- 点击 **「测试连通」** 确认返回 `OK // 链路连通`，再点击 **「保存配置」**。

---

## 🧭 后续可扩展路线

- [ ] 将 `RemoteNodeAdapter` 替换为基于 `dartssh2` 的真实 SSH 会话与 DSH Remote WebSocket 隧道
- [ ] 在 `VoiceService` 中接入 Edge-TTS / SiliconFlow / CosyVoice / Fish Audio 定制征酱声线
- [ ] 添加 `flutter_launcher_icons` 自动生成多分辨率 Android/iOS 原生启动图标

## 🙏 致谢与参考

- 角色背景灵感来源：《钢铁雄心 IV》模组 *The Fire Rises*（TFR）与社区二创作品
- 人格结构与锚点设计参考：[ASER-ho/Loji-skill](https://github.com/ASER-ho/Loji-skill)
- 移动端 Agent 架构理念参考：[ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-go)
