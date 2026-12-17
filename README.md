# Vodka-NR 中文增强版

**[下载 Windows x64 便携包](https://github.com/ISA-AnXiaoYan/Vodka-NR/releases/tag/v0.7.7-nr.1)** · [安装与升级](#安装与升级) · [从源码构建](#从源码构建) · [上游指南](UPSTREAM.md)

**v0.7.7-nr.1** 基于 VODKA v0.7.7，使用上游原生 DLSS 5 神经渲染（NR）。本版引入新版简体中文界面，修正启动器误报，并使用 LLVM 的配置文件引导优化（PGO）构建 Windows 运行程序。

The Windows community build combines VODKA v0.7.7, Simplified Chinese overlays and a locally trained PGO runtime. The game and proprietary runtimes are supplied separately. Select Simplified Chinese in the launcher to switch the overlay language.

## 本版变化

- **中文界面**　使用 [#3811](https://github.com/skuza-oss/vodka/pull/3811) 的 F9 性能面板和 F10 设置，补充启动编译进度、性能提醒和 NR 状态翻译。按 F11 可收起当前提醒。少量底层错误仍显示原文。
- **着色器检查**　修正上游 [#3733](https://github.com/skuza-oss/vodka/issues/3733#issuecomment-7794029128) 的旧校验值。打包脚本和启动器使用同一份指纹。即便显式选择安装目录自带的着色器文件夹，也会校验完整性。第三方替换包仍按自定义路径处理。
- **PGO**　发布包的 `vodka.exe` 使用本机三维场景采样生成的 LLVM 数据编译。训练数据与上游不同，本版没有复测上游的整套驾驶路线。[上游基准结果](https://github.com/skuza-oss/vodka/releases/tag/v0.7.7) 仅供参考。
- **缓存**　从 v0.7.6 升级会触发一次着色器转换和管线重建。请保留原缓存，以便复用兼容的驱动数据。

## 安装与升级

1. 退出游戏及启动器，备份整个存档目录、`launcher-config.json` 和 `bindings.ini`。若使用自定义目录，请按启动器显示的路径备份。保留旧版以便回退。
2. 从 [发布页](https://github.com/ISA-AnXiaoYan/Vodka-NR/releases/tag/v0.7.7-nr.1) 下载 `vodka-win64.zip` 和 `SHA256SUMS.txt`。运行 `Get-FileHash .\vodka-win64.zip -Algorithm SHA256` 核对文件。解压到独立、可写的目录，避免混用新旧着色器。需要 Windows x64、支持 x86-64-v3 的 CPU 和 WebView2。
3. 运行 `vodka-launcher.exe`，核对程序、游戏、存档、缓存和着色器目录，确认没有误指向旧安装。使用独立存档副本时，两套进度会分开。启动器的界面语言与游戏语言可以独立设置。选择简体中文后启动游戏，即可使用中文叠加层。
4. 按需安装 D3D12、SDL3、DLSS、Streamline 等运行库。升级后建议进行一次完整着色器准备。首次进入游戏还会建立场景管线缓存，耗时取决于硬件和缓存情况。
5. 保存配置后，可通过 `.\vodka-launcher.exe --play` 直接启动。启动器内置更新仍指向上游，使用它可能覆盖本分支的中文修改。请从本仓库 Releases 获取增强版。

## 神经渲染

NR 为实验性功能，默认关闭。先选择支持的超分模式，再在 **F10 → 画面** 中开启神经渲染。模型宽高可以按输出的 25%、50%、75% 或 100% 运行。对于 RTX 50 系列，使用 NVIDIA 数字签名有效的 `dlss\nvngx_dlssnr.dll` 与支持该功能的驱动。运行库可通过启动器按需获取。

在三维场景中，成功帧计数增长代表模型在工作。日志中的 `DLSS neural rendering: the first frame was evaluated` 可确认首次执行。若发生显存压力或上次 NR 会话异常中断，请留意本次运行的暂停提示。关闭 NR 后，保存的模型比例仍然保留。

## 从源码构建

需要 Git、Rust 1.98.1（MSVC）、Visual Studio C++ x64 工具、Windows SDK、支持 Shader Model 6.6 的 DXC、Node.js 24 和 pnpm 11。在 Git 检出目录中运行，使用上游 [v0.7.7 Windows ZIP](https://github.com/skuza-oss/vodka/releases/download/v0.7.7/vodka-win64.zip) 提供与发行版完全匹配的 DXIL。脚本会先核对整个上游包的 SHA-256，只提取匹配的着色器字节码。请勿将上游 ZIP 放入源码目录。

```powershell
git clone --branch v0.7.7-nr.1 https://github.com/ISA-AnXiaoYan/Vodka-NR.git
Set-Location Vodka-NR
.\scripts\build-release.ps1 -SkipInstaller -ShaderArchive ..\vodka-win64.zip
```

上述命令生成普通优化版本。复现 PGO 流程请参阅 [本地 PGO 训练与验证](docs/build-nr-pgo.md)。提供已有训练文件时可追加 `-PgoProfile ..\scene.profdata`。本版保留上游内部版本号 0.7.7，可通过运行日志中的 `VODKA-BUILD-ID` 前缀核对源提交。输出位于 `dist\vodka-win64.zip` 和 `dist\SHA256SUMS.txt`。

## 来源与许可

- 基线为 [skuza-oss/vodka v0.7.7](https://github.com/skuza-oss/vodka/tree/6a4f304a73eb96a7ba3504a956ec93f4d6527614)。中文基础来自 [#3811，提交 d93b210](https://github.com/skuza-oss/vodka/pull/3811/commits/d93b210f91c05851375c460f13199a8d2fe58126)。感谢之前版本的 [#687](https://github.com/skuza-oss/vodka/pull/687) 和 [#479](https://github.com/skuza-oss/vodka/pull/479) 贡献者。
- 本社区版本沿用 [GPL-3.0-or-later](LICENSE)，第三方组件保留原许可与声明。详见 [UPSTREAM.md](UPSTREAM.md#license-and-credits)。便携包不含游戏文件、个人存档、训练记录、缓存或专有运行库。
