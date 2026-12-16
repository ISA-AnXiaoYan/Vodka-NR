# Vodka-NR 中文增强版

**[下载 Windows x64 便携版](https://github.com/ISA-AnXiaoYan/Vodka-NR/releases/tag/v0.7.6-nr.1)** · [从源码构建](#从源码构建) · [上游英文指南](UPSTREAM.md)

**v0.7.6-nr.1** 基于 VODKA v0.7.6，使用上游自带的实验性 DLSS 5 神经渲染（NR）。简体中文覆盖 F9 性能面板、F10 设置、着色器编译提示和性能建议。按 F11 可以收起性能提示。启动器选择简体中文后，游戏内面板随之切换。

This community build pairs upstream VODKA v0.7.6's opt-in Neural Rendering with the Simplified Chinese overlay from PR #687. Select Simplified Chinese in the launcher to enable the overlay. The portable archive requires a separately supplied title and vendor runtimes.

## 安装和升级

1. 从 [发布页](https://github.com/ISA-AnXiaoYan/Vodka-NR/releases/tag/v0.7.6-nr.1) 下载 `vodka-win64.zip` 和 `SHA256SUMS.txt`。用 `Get-FileHash .\vodka-win64.zip -Algorithm SHA256` 核对摘要，解压到游戏目录之外的独立可写文件夹。需要 Windows x64、支持 x86-64-v3 的 CPU 和 WebView2。
2. 升级前退出游戏和启动器，备份原安装的整个 `data` 文件夹、`launcher-config.json` 和 `bindings.ini`。若使用自定义路径，请备份启动器显示的实际存档目录。保留旧版用于回退。迁移时先复制存档，再核对新版启动器中的游戏、存档、缓存、程序和着色器路径。两份存档独立使用会产生不同进度。
3. 运行 `vodka-launcher.exe`，选择已有的游戏目录。在运行库页面按需安装 D3D12、SDL3、DLSS、Streamline、光线重建和 DLSS 5 NR。便携包不含游戏、存档或厂商专有运行库。
4. 从 v0.7.1 升级时保留缓存，执行一次完整着色器准备，等待 CPU 着色器转换为 VSH5。已有 v0.7.2 至 v0.7.5 缓存的用户可以继续复用。请从本仓库 Releases 获取后续增强版，启动器内置更新仍指向上游，可能覆盖中文叠加层。

## 使用神经渲染

- **默认关闭**。先选择兼容的超分辨率模式。在游戏内打开 **F10 → 画面 → 神经渲染（DLSS 5）**。分辨率有 25%、50%、75%、100% 四档，按输出宽高分别计算。切换时可能短暂停顿。
- RTX 50 系列使用 NVIDIA 签名的 `dlss\nvngx_dlssnr.dll` 和 NGX。其他 RTX 型号的支持条件见 [上游说明](https://github.com/skuza-oss/vodka/releases/tag/v0.7.3)。仅在驱动、显卡及运行库兼容时启用。
- 例如在 2560×1440 屏幕上，可以选 Series X、DLSS 质量、2× 帧生成和 NR 100%。显卡负载较高时先试 NR 75%（1920×1080）。HDR10 需要显示设备和系统支持。分辨率和画质由用户选择。
- 进入三维场景后，在 F10 查看 NR 状态。日志中的 `DLSS neural rendering: the first frame was evaluated` 表明至少有一帧实际运行了模型。仅加载 DLL 或显示开关已开启不足以确认执行。
- 旧版 4K 对比数据见 [v0.7.1-nr.1 的测试记录](https://github.com/ISA-AnXiaoYan/Vodka-NR/blob/v0.7.1-nr.1/README.md#4k-hdr10-实测)。本版沿用上游性能统计，早期分支的自定义对比采样开关已移除。

## 从源码构建

需要 Git、Rust 1.98.1（MSVC）、Visual Studio C++ x64 工具、Windows SDK、支持 Shader Model 6.6 的 DXC、Node.js 24 和 pnpm 11。请使用 Git 检出目录，以便打包脚本记录提交标识。

```powershell
git clone --branch v0.7.6-nr.1 https://github.com/ISA-AnXiaoYan/Vodka-NR.git
Set-Location Vodka-NR
.\scripts\build-release.ps1 -SkipInstaller
```

输出为 `dist\vodka-win64.zip` 和 `dist\SHA256SUMS.txt`。本次发布采用上游 v0.7.6 Windows 包的替换着色器字节码。不同版本的 DXC 可能生成不同的字节码。

## 来源与许可

修改日期为 2026-12-17。项目沿用 [GPL-3.0-or-later](LICENSE)，第三方组件保留各自的许可和版权声明。感谢 [上游项目与贡献者](UPSTREAM.md#license-and-credits)。

- 基线为 [skuza-oss/vodka v0.7.6](https://github.com/skuza-oss/vodka/tree/0f331e0875b1fec4acfb663a098a4d4bd7bc0fdc)。早期版本曾使用 [#479](https://github.com/skuza-oss/vodka/pull/479)，本版直接使用上游 NR。
- 中文叠加层来自 LucianLuu 的 [#687](https://github.com/skuza-oss/vodka/pull/687)，对应提交 [bd79fb2](https://github.com/skuza-oss/vodka/pull/687/commits/bd79fb2cf0c4a4588a14bab6e626378980d4fe9a)。本分支另行修正动态提示、调整中文说明长度，并避免菜单语言影响着色器预热缓存复用。

