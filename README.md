# Vodka-NR 中文增强版

**[下载 Windows x64 便携包](https://github.com/ISA-AnXiaoYan/Vodka-NR/releases/latest)** · [构建说明](#从源码构建) · [上游项目与贡献者](UPSTREAM.md#license-and-credits)

Vodka-NR 基于 VODKA v0.7.1，集成实验性 **DLSS 5 神经渲染（NR）**。在游戏内按 **F10 → 画面**，可以开关 NR、切换模型分辨率，并查看成功处理、跳过和失败的帧数。F9 性能面板、F10 设置菜单与编译提示使用简体中文。

This community build integrates opt-in DLSS 5 Neural Rendering into VODKA v0.7.1, with a Simplified Chinese in-game overlay. Select **神经渲染（DLSS 5）** in F10 → Picture to enable NR. Supply your own compatible title and the NVIDIA-signed NR runtime separately. [Upstream guide in English](UPSTREAM.md).

## 首次使用

1. 从本仓库 [Releases](https://github.com/ISA-AnXiaoYan/Vodka-NR/releases) 下载 `vodka-win64.zip` 和 `SHA256SUMS.txt`，用 `Get-FileHash .\vodka-win64.zip -Algorithm SHA256` 核对压缩包。解压到独立、可写的目录，与游戏目录和源码目录分开。
2. 运行 `vodka-launcher.exe`，选择自己已有的游戏目录。在运行库页面安装 D3D12、DLSS、Streamline 和 SDL3。使用光线重建时也要安装 DLSS RR。启动器需要 Microsoft Edge WebView2。
3. 将有权使用、数字签名有效的 NVIDIA 原版 `nvngx_dlssnr.dll` 放在 `vodka.exe` 旁的 `dlss\` 目录。本次验证使用 310.9.16.0，来源为 [NVIDIA RTX Remix 1.6.1 的 x64 发布包](https://github.com/NVIDIAGameWorks/rtx-remix/releases/tag/remix-1.6.1)。可用下方命令核对文件，签名状态应为 `Valid`，签发对象应为 NVIDIA Corporation。
4. 在启动器选择主机模式和超分辨率。复现实测配置时选 **Series X、DLSS 质量、光线重建、2× 帧生成、HDR10**。进入游戏后按 **F10 → 画面 → 神经渲染（DLSS 5）**，设为开启，再把 **神经渲染分辨率** 设为 **75%**。新配置默认关闭 NR，首次编译可能需要数分钟。
5. 在三维场景中查看 F10 状态行。成功计数持续增长说明驱动正在执行模型。日志中的 `DLSS neural rendering: the first frame was evaluated` 可用于核实首帧。菜单或载入画面可能缺少深度及运动矢量。

```powershell
Get-AuthenticodeSignature .\dlss\nvngx_dlssnr.dll |
    Select-Object Status, @{Name='Signer';Expression={$_.SignerCertificate.Subject}}
Get-FileHash .\dlss\nvngx_dlssnr.dll -Algorithm SHA256
```

本次测试的模型 SHA-256 为 `2BC19BC09A7B89DD44F73E2AC0108FCC586E2154BDD0830F242F4F040E28789F`。模型由 NVIDIA 驱动通过 NGX Feature 18 调用。显卡与驱动必须支持该功能，运行时会检查搜索路径中每一份同名模型的签名。

**存档与更新**　从其他版本迁移时，先完整备份原来的 `data` 目录，并确认启动器的存档和缓存路径。两套安装独立使用存档时，进度会分开。内置更新器仍指向上游 VODKA，使用它可能覆盖本分支的中文和 NR 改动。请从本仓库 Releases 获取增强版。

## 4K HDR10 实测

2026 年 12 月 14 日，在 RTX 5090 32 GB、驱动 616.64、Windows 11 上测试。输出 3840×2160，超分辨率输入 2560×1440，启用硬件光追、DLSS 质量、光线重建与 2× 帧生成。模型比例按输出宽高计算。

| NR 设置 | 模型分辨率 | 基础 FPS | 含生成帧的 DXGI 提交次数/秒 | 整卡平均显存 | 整卡平均功耗 |
|---|---:|---:|---:|---:|---:|
| 关闭 | — | 34.3 | 68.5 | 14.96 GiB | 332 W |
| 75% | 2880×1620 | 30.2 | 60.3 | 15.90 GiB | 365 W |
| 100% | 3840×2160 | 28.7 | 57.4 | 16.20 GiB | 381 W |

测试使用同一次运行的室内人物场景，每次切换后等待 7 秒、采样 42 秒，人物动作与镜头有变化。基础帧率取自游戏完整统计窗口，DXGI 提交率来自 ETW 的 Present 开始事件。显示器实际输出和城市驾驶表现需另测。两档开启时，计数采样窗口内分别成功处理 1,214 和 1,157 帧，均为 0 次失败、0 次跳过。上述数据来自发布前使用相同运行代码的本地构建。

NR 在帧生成前工作。HDR10 通过中间图像转换应用模型结果。调整模型大小时会重建相关资源，可能短暂停顿。需要恢复原画面时，在 F10 关闭 NR 即可。

## 从源码构建

Windows x64 构建需要 Git、Rust 1.98.1（MSVC）、Visual Studio C++ x64 工具、Windows SDK、支持 Shader Model 6.6 的 DXC、Node.js 24、pnpm 11 和 WebView2。请使用来自 Git 的检出目录，打包脚本会把提交标识写入两个程序。

```powershell
git clone --branch v0.7.1-nr.1 https://github.com/ISA-AnXiaoYan/Vodka-NR.git
Set-Location Vodka-NR
.\scripts\build-release.ps1 -SkipInstaller
```

输出位于 `dist\vodka-win64.zip`。可通过 `DXC` 环境变量指定编译器。运行以下命令可复查 NR、帧生成输入和菜单设置。

```powershell
cargo test --locked -p larp-gpu -p larp-game -p larp-hle --lib -- dlssnr neural_rendering missed_upscale frame_history_recovers abandoned_recording settings::tests settings::menu::tests --test-threads=1
```

## 来源与许可

本社区版本修改日期为 2026-12-14，沿用 [GPL-3.0-or-later](LICENSE)。第三方组件保留各自的许可和版权声明。完整来源及构建文件随本仓库发布。游戏文件、存档、缓存及 NVIDIA 等专有运行库均由用户自行提供。

- 基线为 skuza 及贡献者发布的 [VODKA v0.7.1](https://github.com/skuza-oss/vodka/tree/0585b4086b34ce767e0e2e16274ddab240ceba9a)。
- 神经渲染来自 bangforyourbuck-sudo 的 [PR #479](https://github.com/skuza-oss/vodka/pull/479)，采用提交 `27e8baec6e93b60f06c656039f2e028bd55c363e`。
- 中文叠加层来自 LucianLuu 的 [PR #687](https://github.com/skuza-oss/vodka/pull/687)，采用提交 `5d4565408b6a1245c7a3f0662f2585bc6fe4d0dc`。
- 本分支适配 v0.7.1 的深度和运动矢量传递、缺帧处理及启动器设置，补充中文操作提示和 NR 状态，并加入仅在设置 `VODKA_NR_BENCHMARK` 时启用的本地对比采样功能。常规使用时请保持该变量为空。
