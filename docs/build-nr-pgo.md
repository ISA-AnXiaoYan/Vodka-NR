# 在 Windows 上训练与验证 PGO

此流程只针对 Windows x64 的 `vodka.exe`。启动器使用常规 Release 编译。上游 Windows 压缩包用来提供校验过的替换着色器。仓库不分发训练数据。

## 准备独立目录

使用 x64 Native Tools PowerShell、Rust 1.98.1 及对应的 LLVM 工具。先按仓库首页准备一个正常工作的独立便携安装。复制自己的配置、存档及运行库到训练用副本，避免在训练时覆盖日常存档。确认副本采用当前版本的 `shader-replace`。完成一次完整着色器准备。以下命令均从源码根目录执行，示例中的三个路径需要按实际目录设置。

```powershell
$training = 'D:\TrainingCopy'
$titleDir = 'D:\Title'
$archive = 'D:\Downloads\vodka-win64.zip'
$job = Join-Path $env:TEMP ('vodka-pgo-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $job | Out-Null
rustup component add llvm-tools-preview
$prof = Join-Path (rustc --print sysroot) 'lib\rustlib\x86_64-pc-windows-msvc\bin\llvm-profdata.exe'
$env:CARGO_TARGET_DIR = Join-Path $job 'instrumented'
$raw = Join-Path $job 'capture.profraw'
$env:LLVM_PROFILE_FILE = $raw
$env:VODKA_PGO_CAPTURE_MARKER = Join-Path $job 'scene.ready'
$env:VODKA_BUILD_ID = (git rev-parse --short=12 HEAD).Trim() + '-' + [DateTime]::UtcNow.ToString('yyyyMMddHHmmss')
$env:CARGO_ENCODED_RUSTFLAGS = @('-C', 'target-cpu=x86-64-v3', "-Cprofile-generate=$job") -join [char]31
cargo build --release --locked -p larp --features pgo-flush --target x86_64-pc-windows-msvc
if ($LASTEXITCODE) { throw 'Instrumented build failed' }
Copy-Item "$env:CARGO_TARGET_DIR\x86_64-pc-windows-msvc\release\vodka.exe" -Destination "$training\vodka.exe"
```

## 只采样游戏场景

`pgo-flush` 是训练专用特性。未设置标记路径时沿用上游定期写入方式。设置后仅在指定文件出现时清零计数，并采集接下来 45 秒的场景。首次清空计数前的着色器编译和加载过程不会进入该时间窗。训练运行的性能不能代表发行版。

```powershell
$env:LARP_GAME_DIR = $titleDir
$env:LARP_CACHE_DIR = "$training\cache"
$env:LARP_DATA_DIR = "$training\data"
$env:LARP_SHADER_REPLACE = "$training\shader-replace"
$env:LARP_DLSS_PATH = "$training\dlss"
$env:LARP_STREAMLINE_DIR = "$training\streamline"
$env:LARP_RESOLUTION = '2560x1440'
$env:LARP_OVERLAY_LANG = 'zh-CN'
$env:LARP_LOG = 'info'
$exe = Join-Path $titleDir 'game_scarlett_master.exe'
$process = Start-Process "$training\vodka.exe" -WorkingDirectory $training -ArgumentList @('run', ('"' + $exe + '"'), '--execute', '--console', 'series-x', '--', '-skipToIIS') -RedirectStandardError "$job\train.log" -RedirectStandardOutput "$job\train.out" -PassThru
```

待游戏进入三维场景并稳定渲染后，再运行以下命令。使用独立的训练安装和新的采样目录，避免多个进程写入同一个文件。

```powershell
New-Item -ItemType File -Path $env:VODKA_PGO_CAPTURE_MARKER | Out-Null
while (!(Select-String -Path "$job\train.log" -SimpleMatch 'pgo: scene sample written rc=0' -Quiet)) {
    if ($process.HasExited) { throw 'No complete profile was written' }
    Start-Sleep -Seconds 2
}
Copy-Item -LiteralPath $raw -Destination "$job\scene.profraw"
& $prof merge -o "$job\scene.profdata" "$job\scene.profraw"
if ($LASTEXITCODE) { throw 'Profile merge failed' }
& $prof show --counts "$job\scene.profdata"
```

确认计数非零，检查 `llvm-profdata show --all-functions --counts` 中渲染和提交路径确实执行，再退出训练实例。本次使用单机三维场景样本，不声称复现上游训练路线。

## 生成发行版

在同一 PowerShell 会话中清除训练设置，切换到另一个目标目录。打包脚本在构建运行程序时传入 `-Cprofile-use`，不会开启 `pgo-flush`。如果训练数据无效，应重新采样。没有有效数据时请标明为普通构建。

```powershell
$env:LLVM_PROFILE_FILE = $null
$env:VODKA_PGO_CAPTURE_MARKER = $null
$env:VODKA_BUILD_ID = $null
$env:CARGO_ENCODED_RUSTFLAGS = $null
$env:CARGO_TARGET_DIR = Join-Path $job 'release-build'
.\scripts\build-release.ps1 -SkipInstaller -PgoProfile "$job\scene.profdata" -ShaderArchive $archive
```

核对 Cargo 构建指纹和最终打包文件、检查着色器摘要，最后从实际解压的便携包启动验证。详见 [Rust PGO 指南](https://doc.rust-lang.org/rustc/profile-guided-optimization.html)。
