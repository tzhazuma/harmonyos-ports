# harmonyos-ports

将 `tzhazuma` 的 Android 移植系列继续移植到 **鸿蒙原生端（HarmonyOS NEXT / OpenHarmony 原生 `.hap` 包，arm64-v8a）**。

> 目标格式为鸿蒙原生 `.hap`（ArkTS/ArkUI 工程 + OHOS NDK `aarch64-linux-ohos` 原生库），不是 Android APK 改名或直接套壳运行 AOSP APK。
> 所有自动构建产物默认在 CI 做编译与打包静态校验；**未经真机安装运行验证的包会在各自 Release 明确标注**。

## 仓库与跟踪目录

- 主仓 `tzhazuma/harmonyos-ports`：总览、上游跟踪清单（`upstream-manifest.json`）、每日定时上游跟踪 workflow（`.github/workflows/track-upstream.yml`）、共享工具链下载/签名经验。
- 首批移植仓（按计划逐步建立）：
  - [`notecraft-harmonyos`](https://github.com/tzhazuma/notecraft-harmonyos)：NoteCraft（上游 `AlienTechSoftware/notecraft`）— 已发布原生 `.hap`（v0.0.42，Rust 核心 + ArkUI 界面）。
  - [`craft-launcher-harmonyos`](https://github.com/tzhazuma/craft-launcher-harmonyos)：Craft Launcher（上游 `storytold/craft-launcher` `v0.21.2`）— 已发布原生 `.hap`（`artcraft-launcher-core` + ArkUI 检查器界面）。
  - [`artcraft-harmonyos`](https://github.com/tzhazuma/artcraft-harmonyos)：ArtCraft 系列应用套件 — 15 款 ArtCraft 套件全部已发布原生 `.hap`（其中 11 款在 `artcraft-harmonyos`，4 款 PDFCraft/FigCraft/DeckCraft/MailCraft 在独立仓 `artcraft-harmonyos-extra`），交叉编译上游 Rust 核心 crate 到 `aarch64-unknown-linux-ohos` 并用 ArkUI 原生交互工作台重写界面（非搬移 `egui` UI）。
  - [`ohos-fortran-toolchain`](https://github.com/tzhazuma/ohos-fortran-toolchain)：面向 OHOS musl (`aarch64-unknown-linux-ohos`) 的 Fortran 交叉工具链 — 已发布 `flang-ohos-musl-v1`（LLVM Flang 21.1.8 + 交叉编译的 `flang-rt` + 含 LAPACK 的 OpenBLAS 0.3.34 + `ohos-fc` 包装脚本，已在 qemu-aarch64 下真实运行通过 LAPACK 测试）。
  - [`blender-harmonyos`](https://github.com/tzhazuma/blender-harmonyos)：Blender 鸿蒙原生移植攻坚 — 已发布 musl 依赖包 `ohos-deps-v1` 与 GHOST 窗口后端/核心静态库 `ohos-core-v1`（尚未链接完整 `libblender.so` 或 `.hap`）。
  - [`qt6-openharmony`](https://github.com/tzhazuma/qt6-openharmony)：参考公开 Qt 移植补丁实现 Qt `6.8.3` 的 OpenHarmony QPA 移植补丁 — 已发布 `qtbase-6.8.3-ohos-patches-v1`（补丁包 + CI 交叉编出的 `libQt6Core.so.6.8.3`、`libQt6Gui.so.6.8.3`、`libqohos.so`，glibc-only 与未解析非弱符号均为 0）。
  - FreeCAD / Octave 主仓：待 `qt6-openharmony` 与 Fortran 工具链成熟后推进完整 GUI/核心交叉编译，现阶段见 [`docs/roadmap-heavy-apps.md`](docs/roadmap-heavy-apps.md)。

## 公开免登录构建工具链来源（已实测通过代理可达）

1. **HarmonyOS / OpenHarmony 命令行工具 `command-line-tools`**（含 `hvigor` + `hvigor-ohos-plugin` + `ohpm`）：
   - 公开镜像：`https://mirrors.huaweicloud.com/openharmony/compiler/hvigor/5.0.11.100/command-line-tools.tar`
   - sha256（镜像 `.sha256` 已核对）：`b37fa8aa15d19d10369497f52f9ca9a10ac1e467bf24401b010847be9ac71772`
   - 运行时指定 `DEVECO_NODE_HOME`（Node 20/22）、`DEVECO_SDK_HOME` 即可执行 `hvigorw`。
2. **OpenHarmony `5.0.0-Release`（API 12）公开 SDK**（含 Linux `native` NDK clang + sysroot、`toolchains`、`ets` 等）：
   - `https://mirrors.huaweicloud.com/openharmony/os/5.0.0-Release/ohos-sdk-windows_linux-public.tar.gz`（附官方 `.sha256`）
3. **签名工具**：SDK `toolchains` 内的 `hap-sign-tool.jar`（OpenHarmony debug 证书/自签 profile，用于 OpenHarmony / 开发者模式侧载验证）。

## 签名与安装说明

- CI 默认使用 **OpenHarmony 测试/debug 证书签名**（生成自签 root CA / leaf 或 SDK 测试材料），适用于支持该证书的 OpenHarmony 开发板/模拟器/开发者模式设备。
- **华为商用 HarmonyOS NEXT 真机正式安装**需要华为开发者账号签发的调试/发布证书与 `provisioning profile`（`.p7b`）；届时只需提供对应加密 Secret 即可在 CI 重签，不重跑 native 编译。


## 已验证的云端工具链与首个 `.hap` 产物

- GitHub Actions 流水线 `.github/workflows/build-native-hello.yml` 已实测一次成功（运行 `51486324538`，约 3.5 分钟）：在 runner 上并行分片下载公开 SDK + 命令行工具并缓存 → OHOS NDK Clang 交叉编译 C++ NAPI `libentry.so`（ELF64 AArch64）→ `hvigorw` 打包 `.hap` → `hap-sign-tool.jar` 签名与 `verify-app` 验签通过 → 发布 Release。
- 首个验证 Release：[`native-hello-v1.0.0`](https://github.com/tzhazuma/harmonyos-ports/releases/tag/native-hello-v1.0.0)（资产 `ohos-native-hello-1.0.0-arm64.hap` + `SHA256SUMS.txt`）。已从本地重新下载该线上资产核对：本地 sha256 == API `digest` == `SHA256SUMS.txt`，并用 `verify-app` 复核通过（`Digest verify result: true`）。
- 共享脚本（各应用移植仓 CI 直接复用）：`scripts/setup_ohos_toolchain.py`、`scripts/ohos_sign.py`（`signing/` 内为 OpenHarmony 官方公开测试材料，口令均为公开测试口令 `123456`，仅限开发验证使用）。
- 重型应用（FreeCAD / Blender / Octave 与完整桌面 UI）的实测可行性证据与路线分析见 [`docs/roadmap-heavy-apps.md`](docs/roadmap-heavy-apps.md)。
- 跟踪状态：每日 `02:23 UTC`（北京时间 10:23）运行 `track-upstream.yml` 自动更新 `.upstream-state.json`、`upstream-report.md` 并原地更新固定跟踪 Issue #1（已在 run `51487383422` 实测成功）。

## 复现命令（GitHub Actions）

```bash
gh workflow run build-native-hello.yml -R tzhazuma/harmonyos-ports --ref main
gh workflow run track-upstream.yml -R tzhazuma/harmonyos-ports --ref main
```

- **重型依赖实测探针**：[`docs/heavy-deps-probe-results.md`](docs/heavy-deps-probe-results.md)（在 GitHub Actions 实测：CPython 3.11.9 共享库交叉编译成功、OpenBLAS 纯 C BLAS 交叉编译成功；可由 `.github/workflows/probe-heavy-deps.yml` 手动复跑）。


## 已发布的应用原生 `.hap`（含第二批 ArkUI 交互重写）（CI 构建，主智能体独立下载复核哈希与官方验签全部通过）

| 应用 | 上游版本 / commit | 交叉编译的上游 Rust crate | 包名（bundleName） / versionName | 产物（大小） | Release |
|---|---|---|---|---|---|
| NoteCraft | `AlienTechSoftware/notecraft` `v0.0.42`（`54e9c1f`） | `notecraft-model`、`notecraft-formats`、`notecraft-search`、`notecraft-store`、`notecraft-ink` | `com.alientechsoftware.notecraft` / `0.0.42` | `notecraft-0.0.42-ohos-arm64.hap`（6,167,319 B） | [`v0.0.42-ohos`](https://github.com/tzhazuma/notecraft-harmonyos/releases/tag/v0.0.42-ohos) |
| GridCraft Core | `storytold/gridcraft` `v0.20.0`（`fc9fd45`） | `gridcraft-core`、`gridcraft-formula`、`gridcraft-functions`、`gridcraft-numfmt`、`gridcraft-model`、`gridcraft-math`、`gridcraft-calc` | `org.tzhazuma.artcraft.gridcraft` / `0.20.0` | `gridcraft-0.20.0-openharmony-arm64.hap`（10,106,774 B） | [`gridcraft-v0.20.0-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/gridcraft-v0.20.0-ohos) |
| CADCraft Core | `storytold/cadcraft` `v0.22.1`（`298515c`） | `cadcraft-geom` | `org.tzhazuma.artcraft.cadcraft` / `0.22.1` | `cadcraft-0.22.1-openharmony-arm64.hap`（3,258,114 B） | [`cadcraft-v0.22.1-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/cadcraft-v0.22.1-ohos) |
| SoundCraft Core | `storytold/soundcraft` `v0.21.0`（`8e70093`） | `soundcraft-dsp` | `org.tzhazuma.artcraft.soundcraft` / `0.21.0` | `soundcraft-0.21.0-openharmony-arm64.hap`（3,876,115 B） | [`soundcraft-v0.21.0-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/soundcraft-v0.21.0-ohos) |
| Craft Launcher Core | `storytold/craft-launcher` `v0.21.2`（`cdc9435`，上游最新 release） | `artcraft-launcher-core`（`crates/core`） | `ai.storyteller.artcraftlauncher` / `0.21.2` | `craft-launcher-0.21.2-openharmony-arm64.hap`（7,057,425 B） | [`v0.21.2`](https://github.com/tzhazuma/craft-launcher-harmonyos/releases/tag/v0.21.2) |
| WordCraft Core | `storytold/wordcraft` `v0.22.0`（`e059dd7`） | `wordcraft-doc`、`wordcraft-geom`、craft-libs `craft-codepage`/`craft-zip` | `org.tzhazuma.artcraft.wordcraft` / `0.22.0` | `wordcraft-0.22.0-openharmony-arm64.hap`（9,874,265 B） | [`wordcraft-v0.22.0-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/wordcraft-v0.22.0-ohos) |
| PhotoCraft Core | `storytold/photocraft` `v0.24.6`（`3d66f4e`） | `photocraft-compose`（+doc/color/raster/vector/geom）、craft-libs `craft-cms` 等 | `org.tzhazuma.artcraft.photocraft` / `0.24.6` | `photocraft-0.24.6-openharmony-arm64.hap`（12,282,030 B） | [`photocraft-v0.24.6-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/photocraft-v0.24.6-ohos) |
| VectorCraft Path Core | `storytold/vectorcraft` `v0.27.0`（`afcec8a`） | 上游 path kernel：craft-libs `craft-geom` + `craft-pathops`（非 `vectorcraft-doc`） | `org.tzhazuma.artcraft.vectorcraft` / `0.27.0` | `vectorcraft-0.27.0-openharmony-arm64.hap`（5,611,046 B） | [`vectorcraft-v0.27.0-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/vectorcraft-v0.27.0-ohos) |
| LightCraft Film Core | `storytold/lightcraft` `v0.23.0`（`4ddea79`） | `lightcraft-film` | `org.tzhazuma.artcraft.lightcraft` / `0.23.0` | `lightcraft-0.23.0-openharmony-arm64.hap`（3,188,903 B） | [`lightcraft-v0.23.0-ohos`](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/lightcraft-v0.23.0-ohos) |

### 逐包 SHA-256 与功能范围

- **NoteCraft**：sha256 `c4a0acbbfa3c1e770a69b35829fa36b3debd5849fe23e4508f29a494f6d16884`（CI run `51500212712`）。`libnotecraft.so`（4.69 MB，ELF64 AArch64）导出约 30 个 `notecraft_*` C ABI 函数。ArkUI 支持 Markdown 编辑/解析统计/块解析、HTML 渲染、round-trip、模板生成、**真实笔记落盘到应用 `filesDir`（`_node.toml` + `index.md`）**、笔记树列表与 **BM25 全文搜索**。上游补丁仅为 vendored `getrandom 0.2.17` 增加 `target_os = "ohos"` 分支。
- **GridCraft Core**：sha256 `88711e5ddded2a713af4edea49ea2ee36b4c27f57981893264007990d687d7a0`。ArkUI 调用真实 `gridcraft_calc::evaluate_expr` 在工作簿上求值、`gridcraft_formula::parse/print` 公式解析与规范化打印、`gridcraft_numfmt` 数字格式化、`gridcraft_functions::all()` 函数目录检索（链接 `libtime_service_ndk.so` 提供 chrono 时区符号）。
- **CADCraft Core**：sha256 `ab301793826a255e0686423553948402e3da8723c7b028cc7280d1b56257545b`。ArkUI 调用真实 `cadcraft-geom`：线/圆相交、圆/圆相交、三点圆/三点弧、直线偏移与切点、折线长度/面积/质心/离散化、样条拟合与求值。
- **SoundCraft Core**：sha256 `20403b012a6aa594b716f0a2de73f313eabed5c5314c539aa2a2e427bac35028`。ArkUI 调用真实 `soundcraft-dsp`：波形发生器、BS.1770 LUFS 响度与 FFT 频谱分析、biquad 滤波、31 个插件注册表与离线处理、WSOLA 变调、归一化。
- **Craft Launcher Core**：sha256 `c5f5254642c47e1ae873ecdb1e119ac04df484adfc67a388fdd90971dd10d36c`（CI run `51504263588`）。`libcraftlauncher.so`（5.39 MB，ELF64 AArch64，8087 个 Rust 符号）链接上游 `artcraft-launcher-core`（构建时仍用 Ed25519 公钥校验托管目录签名与 23 个应用图标 SHA-256，CI 内使用 vendored 已签名快照保证离线可复现），导出 13 个 `cl_*` C ABI 函数。ArkUI 四个实时面板：23 款应用套件目录与详情、版本解析/比较/更新状态计算、GitHub release JSON 资产解析与目标平台选包、URL 安全策略与 `SHA256SUMS`/`args` 解析。上游桌面 `crates/native` 下载安装/启动层未包含，因此它是指挥/检查器而非安装器。

### 统一验证结论与限制

- 以上 5 个 `.hap` 与主仓冒烟包 `native-hello-v1.0.0` 均经主智能体**从线上 Release 重新下载**独立核验：本地 sha256 == GitHub API 资产 `digest` == Release 内 `SHA256SUMS.txt`，`hap-sign-tool.jar verify-app` 全部返回 `verify-app success`；包内主 `.so` 均为 ELF64 AArch64，`NEEDED` 仅依赖鸿蒙系统库（`libace_napi.z.so`、`libhilog_ndk.z.so`、`libc++_shared.so`、`libc.so` 等）与 Rust 原生符号，非 APK 改名。
- **UI 范围**：均为 ArkUI（ArkTS）原生界面驱动上游真实 Rust 核心逻辑，**未直接搬移上游桌面 `egui` UI**；宿主侧桥逻辑跑了 `cargo test`（NoteCraft 与 ArtCraft 各 bridge 测试均通过）。
- **签名与安装边界**：使用 OpenHarmony 官方公开测试材料（`os_integration` 类型 debug profile）签名，适用于 OpenHarmony 开发板/模拟器/开放签名测试设备。**华为商用零售 HarmonyOS NEXT 手机不接受此类自签 profile**，需要华为开发者账号调试证书 + 绑定设备 UDID 的 `.p7b` profile（流水线已支持替换签名材料后仅重签/重打包，无需重编 Rust）。
- **真机验证状态**：所有包**均未在物理真机或模拟器上安装运行**，仅完成 CI 编译/打包/签名/静态 ELF 校验与主智能体独立下载复核。
- 上游跟踪说明：每日 `track-upstream.yml` 持续跟踪全部 20 个上游源；例如 `craft-launcher` 上游已发 `v0.21.2`（Android 侧此前发布 `0.21.1` 为当时最新）、`wordcraft` 已到 `v0.22.0`、`mailcraft` 已到 `v0.19.0`，最新漂移见跟踪 Issue #1。

### 第二批 ArkUI 交互重写详情（主智能体已独立下载复核全部通过）

- **WordCraft**（sha256 `2b1425593ec9ee2337114b2ae5887bbb61722588df819ae1c39a3db5f37d70fe`，CI run `51518517376`）：块大纲卡片、点选样式库、加粗/斜体/下划线（`Document::format_range`）、段落对齐、插入/删除段落与表格、实时字数/字符统计、搜索高亮命中块、保存/加载 `Document` JSON 到 `filesDir`。
- **PhotoCraft**（sha256 `85bea36d5d588646715120ce78726c6bd79c2a0576fe56bf602869565baa16e2`）：14 种真实 `photocraft-compose` Adjustment（曝光/色阶/曲线/自然饱和度/色相饱和度/黑白/通道混合/渐变映射/色调分离/阈值等），ArkUI Canvas 实时像素预览、原图/效果图切换、直方图、滑杆/预设叠加编辑栈。输入为程序化测试图（未接 RAW/PSD 文件 IO）。
- **VectorCraft**（sha256 `421e0beaa266671f66fab341a936c7f3e853149f5af416ecc29e6fe7ddd8622d`）：基于真实路径内核 `craft-geom` + `craft-pathops`，ArkUI Canvas 矢量编辑器：7 种形状生成、平移缩放旋转滑杆、并/交/差/异或布尔运算、偏移/轮廓/简化、点按命中测试（最近路径点/填充包含/轮廓距离）、边界/面积/周长/SVG 路径读出。
- **LightCraft**（sha256 `377df334689f2d68a0c40957415662d94dc5b39b672f998b85f23f7129b675b3`）：基于 `lightcraft-film`，ArkUI Canvas 底片→正片实时预览 + 直方图、12 款胶片预设、色调/白平衡/黑白覆盖、12 个滑杆驱动 `Converter::convert` 与 `measure` 场景测量。输入为合成负片（非扫描仪 RAW IO）。
- 这 4 个包均经主智能体独立下载核对（本地 sha256 == API `digest` == `SHA256SUMS.txt`）、`verify-app` 返回 `verify-app success`、`.so` 为 ELF64 AArch64。全部仍未做真机运行测试，完整包名见上表，同样使用 OpenHarmony debug 测试签名材料。


## 深度攻坚最新进展（Blender musl 依赖与 GHOST 窗口后端）

以下资产由主智能体重新下载独立核对 `SHA256SUMS.txt` 与 ELF 成员架构（全部 ELF64 AArch64，非 Android bionic 产物）：

- **musl 依赖前缀包**（Release [`ohos-deps-v1`](https://github.com/tzhazuma/blender-harmonyos/releases/tag/ohos-deps-v1)，CI run `51521971754`）：
  - `blender-ohos-musl-deps-v1.tar.xz`（4,929,852 B，sha256 `9d2e5d63b15acec2cc841ff39729cb44cc107e7a4d082a7853679a6cc09aa6cc`）
  - 18 个依赖用 OHOS NDK Clang 15 + musl sysroot 交叉编译：zlib 1.3.1、zstd 1.5.7、libjpeg-turbo 2.1.3、brotli 1.0.9、libpng 1.6.58（NEON）、freetype 2.13.3、expat 2.7.5、libogg 1.3.5、libvorbis 1.3.7、Eigen、fmt 12.1.0、Imath 3.2.2、libdeflate 1.18、OpenJPH 0.25.2、OpenEXR 3.4.10、libxml2 2.14.6、libtiff 4.7.1、sse2neon（Blender 5.3 已不需要 Boost）。包内 29 个 `.a`/`.so` 文件全部由主智能体验证为 ELF64 AArch64。
- **GHOST OHOS 窗口后端 + 核心静态库**（Release [`ohos-core-v1`](https://github.com/tzhazuma/blender-harmonyos/releases/tag/ohos-core-v1)，CI run `51522654180`，基线 Blender `2ca6aa7b` `android` 分支）：
  - `blender-ohos-core-v1.tar.xz`（840,600 B，sha256 `8dd9dc4a0487e57af5ae9eb6f67aeca41975ab4a941ccd8885c79c4e2201b9d5`）
  - 新增补丁 `patches/blender-android-ohos-ghost.patch` 实现 `GHOST_SystemOHOS`、`GHOST_WindowOHOS`、`GHOST_OHOS_bridge`、`GHOST_OHOS_NAPI`：ArkUI `XComponent` 的 `OHNativeWindow*`（或 surfaceId）交接给 EGL/GLES 上下文（`libEGL.so`/`libGLESv2.so`，pbuffer 兜底），触摸/鼠标/按键事件映射为 GHOST 事件。
  - CI 与本地均交叉编译通过：宿主代码生成工具（`makesdna`/`makesrna`/`datatoc`/`shader_tool`）+ `libbf_blenlib.a`（139 个 `.o`）+ `libbf_intern_ghost.a`（19 个 `.o`，含 OHOS GHOST 三件套与 `GHOST_ContextEGL`）+ `libbf_dna.a` + `libbf_rna.a`（构建过程共 1,507 个 `.o`）。包内 ELF 成员已由主智能体抽查复核全部 AArch64。
  - **尚未完成**：未链接完整 `libblender.so` 或可执行文件、未打 `.hap`；OIIO/OCIO musl 版、GLES3 的 epoxy 替代、CPython 嵌入（CPython 3.11.9 交叉已验证，待接入）、Cycles/OpenVDB/FFmpeg 等重型依赖仍在下一步路线图中（详见该仓 `docs/build-status.md` 与 `docs/ghost-ohos-architecture.md`）。


## 深度攻坚最新进展（Fortran musl 工具链与 Qt 6.8.3 QPA 补丁）

### Fortran 工具链（Release [`flang-ohos-musl-v1`](https://github.com/tzhazuma/ohos-fortran-toolchain/releases/tag/flang-ohos-musl-v1)，CI run `51527446749` / 发布 run `51529668701`）

- 开源预编译调研结论：当前 Bootlin `aarch64--musl--stable`（2024.05/2025.08/2026.08）已不含 gfortran；musl.cc 在 GitHub runner 上 TCP 443 超时；OHOS NDK/LLVM 15 无 flang。因此采用 **LLVM 官方预编译 Flang 21.1.8**（host x86_64）+ 用 OHOS NDK Clang 15.0.4 交叉编译 llvm-project 21.1.8 的 **`flang-rt`**（`libflang_rt.runtime.a`）+ 用 Flang 交叉编译 **OpenBLAS 0.3.34（`NO_FORTRAN=0`，含 LAPACK）**。
- 运行时包 `flang-ohos-musl-v1-runtime.tar.zst`：2,784,797 B，sha256 `47a36a107f8d83a82041ad0ef3792c347a5695c5d49327b9dc9621d76de72635`。内含 `bin/ohos-fc` 包装器、`libflang_rt.runtime.a`、`libopenblas_lapack.a`、测试源码与 qemu/审计日志。
- 验证（主智能体重新下载线上资产复核 sha256/sums/digest 一致 + 本地 readelf/nm 审计 + CI qemu 运行）：
  - 静态可执行文件 `fortran_lapack_probe_static` 在 **qemu-aarch64 下真实执行**：`dgesv` 求解 4x4 线性方程组 `info=0`，解为 `1.0000 2.0000 -1.0000 0.5000`，残差 `4.4409E-16`，F90 模块测试 `34.0000`，输出 `PROBE_OK` 退出码 0。
  - `libfortran_lapack_probe.so` 为 ELF64 AArch64，`NEEDED` 仅 `libc.so`（OHOS musl），19 个非弱未定义符号全部在 OHOS sysroot `libc.so` 中解析（仅 3 个常规弱符号未定义），glibc-only 符号 0。
- 边界：尚未在真机运行（qemu 用户态验证 + 动态库结构/符号审计）；未做 quadmath（`real(16)`）；OpenBLAS 为单线程静态版；Flang 非 GCC，Octave autoconf 的 `F77` 探测可能需缓存覆盖（完整 Octave 尚未编译）。

### Qt 6.8.3 OpenHarmony QPA 补丁（Release [`qtbase-6.8.3-ohos-patches-v1`](https://github.com/tzhazuma/qt6-openharmony/releases/tag/qtbase-6.8.3-ohos-patches-v1)，CI run `51524592467`）

- 参考来源：OpenHarmony SIG Qt 公开补丁（`patch/v6.5.6/qtbase.patch`、`v5.15.12`、`v5.15.17` 及两阶段 host→cross 构建脚本）、Qt 上游 `6.12/dev` 官方 `src/plugins/platforms/ohos/` 实现思路，适配到 Qt **`6.8.3`** QPA 接口（无专有华为/Qt 商业源码）。
- 补丁 `patches/qtbase-6.8.3-ohos.patch`（约 111 KB，`git apply` 干净应用于官方 `v6.8.3` `c07c2d5a`）：实现 `libqohos.so` QPA 插件（raster `OH_NativeWindow` buffer 路径 + EGL window surface、`OH_NativeVSync` 事件分发、FreeType 字体库扫描 `/system/fonts`、按键映射、XComponent 交接接口 `qt_ohos_attach_xcomponent`）与 `qsystemdetection`/`linux-ohos-clang` mkspec 支持。
- 交叉编译产物 `qtbase-6.8.3-ohos-aarch64.tar.gz`（6,636,577 B，sha256 `6411b7de813db1b2baea2ebdfa0f9aebce987b90521422e2b98825a22ff8aacd`）与补丁包 `qtbase-6.8.3-ohos-patch-bundle.tar.gz`（sha256 `23bd0853deb139e0c62b6ed6b37470ce1faecdc1bf4380f62362ed9603908276`）：
  - `libQt6Core.so.6.8.3`（8,413,208 B）、`libQt6Gui.so.6.8.3`（10,449,096 B）、`plugins/platforms/libqohos.so`（200,672 B）均为 ELF64 AArch64，`NEEDED` 全部为鸿蒙 sysroot / NDK libc++ / Qt 自身库。
  - CI 符号审计（主智能体已回读核对发布资产 sha256/sums/digest 一致）：`libQt6Core`、`libQt6Gui`、`libqohos` 及链接测试程序 `smoke` 的 **glibc-only 符号均为 0、未解析非弱未定义符号均为 0**。
- 边界：当前里程碑交叉编译了 Core+Gui+QPA 插件（未交叉 QtWidgets/QML 模块）；尚未打 `.hap` 或在真机/模拟器运行。后续 FreeCAD/Octave GUI 仍需在此 QPA 上交叉 Widgets/OpenGL 模块与宿主界面集成。


## 第三批原生 `.hap` 与重型引擎/运行时 `.hap`（主智能体独立复核通过）

以下 `.hap` 均由主智能体从线上 Release 重新下载核对：本地 sha256 == API `digest` == `SHA256SUMS.txt`，`hap-sign-tool.jar verify-app` 全部 `verify-app success`，原生库全部 ELF64 AArch64 且 `NEEDED` 闭合。全部**未做真机运行测试**，使用 OpenHarmony 公开 debug 测试签名材料。

| 项目 | 上游版本 | 产物与大小 | 完整 SHA-256 | Release / CI |
|---|---|---|---|---|
| Qt 6.8.3 QPA 运行时演示 | Qt `6.8.3`（`c07c2d5a`）+ `qtbase-6.8.3-ohos.patch` | `qt-6.8.3-qpa-ohos-arm64.hap`（16,383,765 B） | `f8d5512631d0dd1c6e1694d6450c69099a9052b17ff6b49131333fb4767262e7` | [qt6.8.3-ohos-demo-hap-v1](https://github.com/tzhazuma/qt6-openharmony/releases/tag/qt6.8.3-ohos-demo-hap-v1)（CI `51638762997`） |
| Blender 核心几何 + GHOST 渲染 | Blender `android` 分支 `2ca6aa7b`（`5.3.0-alpha`） | `blender-ohos-5.3.0-alpha-arm64.hap`（2,186,133 B） | `888203fc9ca9b5c1b6926585e09ddb21bebf7bfbd5ac0b1b10046bbe83dd5adb` | [v5.3.0-alpha-ohos-core1](https://github.com/tzhazuma/blender-harmonyos/releases/tag/v5.3.0-alpha-ohos-core1)（CI `51638726451`） |
| SolidCraft Core | `tangency-labs/solidcraft` `v0.71.0` | `solidcraft-0.71.0-openharmony-arm64.hap`（2,988,209 B） | `26a5b9a66570371f93fdba181e2b0047aae8bee5c20de21757bcef212d132894` | [solidcraft-v0.71.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/solidcraft-v0.71.0-ohos) |
| MailCraft Core | `UCSLabs/mailcraft` `v0.19.0` | `mailcraft-0.19.0-openharmony-arm64.hap`（5,754,630 B） | `12fa1f8bc3d8ba5bacbf41c6e0ffc780c9d953153f25740a5e50bdee520afd94` | [mailcraft-v0.19.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/mailcraft-v0.19.0-ohos) |

- **Qt QPA 运行时 `.hap`**：包内包含 `libQt6Core.so.6`（6.47 MB）、`libQt6Gui.so.6`（8.15 MB）、`libqohos.so`（117 KB）、`libqtdemo.so` 和 `libc++_shared.so`（全部 ELF64 AArch64，符号审计 0 缺失、0 glibc-only）。NAPI 把 `libqohos.so` 配置到应用插件目录，启动 `-platform ohos` 的 `QGuiApplication`，通过 XComponent 交接 `OHNativeWindow` 用 `QPainter`/`QBackingStore` 在 CPU buffer 上实时绘制可交互场景（暂停/小球数量/色相/速度控件与触摸事件）。
- **Blender 核心几何 + GHOST `.hap`**：`libblender_harmony.so` 静态链接交叉编译的 `libbf_blenlib.a`、`libbf_intern_ghost.a`、`libbf_dna.a` 等真实 Blender 静态库，`.dynsym` 含 224 个 `BLI_`/`GHOST_` 符号（`delaunay_2d`、`perlin` fBm、`BLI_convexhull_2d`、`GHOST_ContextEGL`）。ArkUI `XComponent` 上用 `GHOST_ContextEGL` 在 `OHNativeWindow` 建立 OpenGL ES 上下文实时渲染 Blender 地形网格（分辨率/高度/随机种子滑杆、旋转缩放、线框开关）。注意这是 Blender 核心几何与窗口渲染层，不是完整桌面 Blender（无 Python/Cycles/EEVEE/`bf_gpu`）。
- **SolidCraft / MailCraft**：ArkUI 界面分别驱动交叉编译的上游 Rust 核心 crate；完整 crate 列表与交互说明见各自仓 `README.md`。


## ArtCraft 15/15 全部出齐原生 `.hap`（第三批及补齐款，主智能体全部独立复核通过）

主仓 `tzhazuma/artcraft-harmonyos` 11 款（第一批 GridCraft/CADCraft/SoundCraft + 第二批 WordCraft/PhotoCraft/VectorCraft/LightCraft + 第三批 4 款），独立仓 [`tzhazuma/artcraft-harmonyos-extra`](https://github.com/tzhazuma/artcraft-harmonyos-extra) 4 款（PDFCraft/FigCraft/DeckCraft/MailCraft）。至此与 Android 侧 ArtCraft 15 款清单一一对应。

| 应用 | 上游版本 | 编译的上游 crate 与界面说明（含范围边界） | 产物大小 | 完整 SHA-256 | Release |
|---|---|---|---|---|---|
| SolidCraft | `v0.71.0` | 上游 `solidcraft-color` + `solidcraft-display-units`（注：`solidcore/` 不在 v0.71.0 GitHub 源码包内，B-rep 内核未链入；投影网格由桥层生成），ArkUI 3D 投影画布与尺寸滑杆 | 2,988,209 B | `26a5b9a66570371f93fdba181e2b0047aae8bee5c20de21757bcef212d132894` | [solidcraft-v0.71.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/solidcraft-v0.71.0-ohos) |
| FilmCraft | `v0.21.1` | 上游 `filmcraft-color` + `filmcraft-geom`（时间线模型/剪辑逻辑为桥层实现），ArkUI 时间线片段列表、trim/split/transition/ripple 与时间码、调色预览画布 | 2,996,434 B | `9d3b1d920bc789748161c43c80b60640363d9e2b15c5ca928cc5bb343b358241` | [filmcraft-v0.21.1-ohos](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/filmcraft-v0.21.1-ohos) |
| EffectCraft | `v0.27.0` | 上游 `effectcraft-color` + `effectcraft-geom`（多层混合合成逻辑在桥层），ArkUI 1–3 层 blend-mode 链与预设、画布预览 | 7,468,684 B | `28c6abe4d32d70393021812cde24cfdbb7d0cb00066c001396cfd2f6fb52237a` | [effectcraft-v0.27.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/effectcraft-v0.27.0-ohos) |
| DesignCraft | `v0.23.0` | 上游 `designcraft-color` + `designcraft-geom`（网格布局计算在桥层），ArkUI 网格画板、span/margin/gutter/旋转/缩放滑杆与配色色卡 | 10,750,821 B | `bbd63748160d72b7c0a409c06ef2d68f1ee1f3eacb2d3804aff1bbcd189bb783` | [designcraft-v0.23.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/designcraft-v0.23.0-ohos) |
| PDFCraft | `v0.23.2` | **完整上游 PDF 栈** `pdfcraft-cos` + `pdfcraft-model` + `craft-pdf`：`Document` 生成/写盘/重新解析、页面/大纲/字体/对象统计、内容流文本与矩形/线条预览、搜索、追加页、存读（CI 宿主 `cargo test` 通过） | 5,132,126 B | `dbed03432bbbff8553a3d1dc32aeb1a9f2230f3aa46b02aad2ed864c6b1ceaea` | [pdfcraft-v0.23.2-ohos](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/pdfcraft-v0.23.2-ohos) |
| FigCraft | `v0.21.0` | **真实上游** `figcraft-doc` + `layout` + `geom` + `color`：场景图、`Document` 创建、样式、`layout_page` 自动布局、JSON 往返（CI 宿主测试通过） | 7,733,951 B | `7a19c7d49b8b4ff89b408d3cc9f5fd174e205b8b82337e18043b522b25f6bbf1` | [figcraft-v0.21.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/figcraft-v0.21.0-ohos) |
| DeckCraft | `v0.20.0` | **真实上游** `deckcraft-model` + `geom` + `color` + `craft-drawingml`/`craft-xml`：`new_slide`、继承样式 `resolve`、文本替换/格式化、主题色板、JSON 往返（CI 宿主测试通过） | 7,865,654 B | `3bd37a51bd82f6cea2a9bcd07f808babc92cc9afceb20b79709731a469490f64` | [deckcraft-v0.20.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/deckcraft-v0.20.0-ohos) |
| MailCraft | `v0.19.0` | **真实上游** `mailcraft-mime`：`parse`/`write` MIME 解析与生成、附件解码落盘、撰写 `.eml`、字段搜索（CI 宿主测试通过；本地邮箱无 SMTP/IMAP） | 5,754,630 B | `12fa1f8bc3d8ba5bacbf41c6e0ffc780c9d953153f25740a5e50bdee520afd94` | [mailcraft-v0.19.0-ohos](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/mailcraft-v0.19.0-ohos) |

- 统一验证：15 款 `.hap` 全部经主智能体独立下载核对本地 sha256 == API `digest` == `SHA256SUMS.txt`、`verify-app` 返回 `verify-app success`、`.so` 为 ELF64 AArch64 且 `NEEDED` 仅为鸿蒙系统库与 NDK STL。SolidCraft/FilmCraft/EffectCraft/DesignCraft 四款的桥层单测写了但未在 CI 执行（只交叉编译了 `.a`），其余如 b3b 与 batch2 均在 CI 执行了宿主测试。
- 全部使用 OpenHarmony 公开 debug 签名材料，未在物理设备或模拟器上安装运行。


## GNU Octave `11.3.0` 原生 `.hap`（交叉编译解释器 + Flang Fortran 运行时 + ArkUI 工作台）

- Release：[`tzhazuma/octave-harmonyos` `v11.3.0-ohos`](https://github.com/tzhazuma/octave-harmonyos/releases/tag/v11.3.0-ohos)（依赖前缀 Release `octave-ohos-prefix-v1`，构建 CI run `51660903149` 全绿）。
- 产物：`octave-11.3.0-openharmony-arm64.hap`，50,220,047 B，sha256 `a7db5d3d734a592aa656dc92c5c0d06b4944c6212f3c817cce21e97be12fb0f9`。
- **主智能体独立复核**：线上资产本地 sha256 == API `digest` == `SHA256SUMS.txt`，`hap-sign-tool.jar verify-app` 返回 `verify-app success`；`libs/arm64-v8a/` 内 `liboctave.so.13`（21.07 MB）、`liboctinterp.so.15`（16.96 MB）、`liboctave_bridge.so`、`libc++_shared.so` 均为 ELF64 AArch64，`ets/modules.abc` 存在，`rawfile/octave_runtime.zip`（10.34 MB `.m` 脚本运行时）内嵌，`NEEDED` 闭包完整。
- **真实交叉编译内容**：原版 Octave `11.3.0`（源码 sha256 `cb589feb…1d1`，**零源码补丁**）`--disable-gui --without-qt` 交叉编译；Fortran 使用上一轮自建的 LLVM Flang 21.1.8 + `ohos-fc` 包装器与 OpenBLAS 0.3.34，并额外用 Flang 交叉编译参考 **LAPACK 3.12.0**（`liblapack_ohos.a`），静态内置 FFTW 3.3.10、PCRE2、zlib 与 Flang 运行时。
- **界面与运行方式**：NAPI C++ 桥构造 `octave::cli_application` + `octave::interpreter` 并 `initialize()`，通过 `interpreter::feval("evalc", ...)` 真实执行代码并捕获输出与 `octave_value` 结果；ArkUI 提供命令控制台、示例快捷命令（`eig`/`fft`/`magic(5)`/`A\b`/`cond(hilb(6))` 等）、多行 `.m` 脚本编辑器与 Canvas 曲线绘图。首次启动解压 `octave_runtime.zip` 到 `filesDir/octave` 并运行版本自检。
- **限制**：非 Qt 图形界面（ArkUI 原生控制台/绘图）；禁用 SuiteSparse/HDF5/ARPACK/OpenSSL/curl 等可选外部库；**未做真机或模拟器安装运行测试**；使用 OpenHarmony 公开 debug 签名材料。

## 全景汇总：20 款目标应用全部已发布原生 `.hap`（另加冒烟包与 Qt QPA 运行时演示包，共 22 个已发布 `.hap`）

以下 20 款与 Android 移植清单对应的目标应用（NoteCraft、Craft Launcher、ArtCraft 15 款、FreeCAD、Octave、Blender）均已在 GitHub Release 发布原生 OpenHarmony `.hap`（`arm64-v8a`，API 12），全部经主智能体独立下载核对 `sha256 == API digest == SHA256SUMS.txt` 且 `hap-sign-tool.jar verify-app` 返回 `verify-app success`。完整 64 位 sha256 记录在 [`upstream-manifest.json`](upstream-manifest.json)（`release_sha256`）及各 Release 的 `SHA256SUMS.txt`。

| 应用 | 上游版本 | 大小（字节） | sha256 前 16 位 | Release |
|---|---|---:|---|---|
| NoteCraft | `0.0.42` | 6,167,319 | `c4a0acbbfa3c1e77` | [Release](https://github.com/tzhazuma/notecraft-harmonyos/releases/tag/v0.0.42-ohos) |
| Craft Launcher Core | `0.21.2` | 7,057,425 | `c5f5254642c47e1a` | [Release](https://github.com/tzhazuma/craft-launcher-harmonyos/releases/tag/v0.21.2) |
| GridCraft | `0.20.0` | 10,106,774 | `88711e5ddded2a71` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/gridcraft-v0.20.0-ohos) |
| CADCraft | `0.22.1` | 3,258,114 | `ab301793826a255e` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/cadcraft-v0.22.1-ohos) |
| SoundCraft | `0.21.0` | 3,876,115 | `20403b012a6aa594` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/soundcraft-v0.21.0-ohos) |
| WordCraft | `0.22.0` | 9,874,265 | `2b1425593ec9ee23` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/wordcraft-v0.22.0-ohos) |
| PhotoCraft | `0.24.6` | 12,282,030 | `85bea36d5d588646` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/photocraft-v0.24.6-ohos) |
| VectorCraft | `0.27.0` | 5,611,046 | `421e0beaa266671f` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/vectorcraft-v0.27.0-ohos) |
| LightCraft | `0.23.0` | 3,188,903 | `377df334689f2d68` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/lightcraft-v0.23.0-ohos) |
| SolidCraft | `0.71.0` | 2,988,209 | `26a5b9a66570371f` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/solidcraft-v0.71.0-ohos) |
| FilmCraft | `0.21.1` | 2,996,434 | `9d3b1d920bc78974` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/filmcraft-v0.21.1-ohos) |
| EffectCraft | `0.27.0` | 7,468,684 | `28c6abe4d32d7039` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/effectcraft-v0.27.0-ohos) |
| DesignCraft | `0.23.0` | 10,750,821 | `bbd63748160d72b7` | [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/designcraft-v0.23.0-ohos) |
| PDFCraft | `0.23.2` | 5,132,126 | `dbed03432bbbff85` | [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/pdfcraft-v0.23.2-ohos) |
| FigCraft | `0.21.0` | 7,733,951 | `7a19c7d49b8b4ff8` | [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/figcraft-v0.21.0-ohos) |
| DeckCraft | `0.20.0` | 7,865,654 | `3bd37a51bd82f6ce` | [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/deckcraft-v0.20.0-ohos) |
| MailCraft | `0.19.0` | 5,754,630 | `12fa1f8bc3d8ba5b` | [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/mailcraft-v0.19.0-ohos) |
| FreeCAD（非 GUI 核心 + Part/OCCT + CPython） | `26.3` | 58,360,154 | `5b5b834c82924817` | [Release](https://github.com/tzhazuma/freecad-harmonyos/releases/tag/v26.3-ohos) |
| GNU Octave（解释器核心 + ArkUI 控制台/绘图） | `11.3.0` | 50,220,047 | `a7db5d3d734a592a` | [Release](https://github.com/tzhazuma/octave-harmonyos/releases/tag/v11.3.0-ohos) |
| Blender（核心几何 BLI + GHOST EGL 窗口层） | `5.3.0-alpha` | 2,186,133 | `888203fc9ca9b5c1` | [Release](https://github.com/tzhazuma/blender-harmonyos/releases/tag/v5.3.0-alpha-ohos-core1) |
| 工具链冒烟 `native-hello` | 1.0.0 | 1,387,307 | `dd54b846c801ab66` | [Release](https://github.com/tzhazuma/harmonyos-ports/releases/tag/native-hello-v1.0.0) |
| Qt 6.8.3 QPA 运行时演示 | 6.8.3 | 16,383,765 | `f8d5512631d0dd1c` | [Release](https://github.com/tzhazuma/qt6-openharmony/releases/tag/qt6.8.3-ohos-demo-hap-v1) |

### 重型包的范围与验证边界（如实说明）
- **FreeCAD `26.3`**：交叉编译真实 `FreeCADBase`/`FreeCADApp`/`FreeCAD.so`/`Part.so`/`Materials.so` + OCCT 7.9.3（48 个 `libTK*.so.7.9`）+ Qt 6.8.3 Core/Xml/Network/Concurrent + 静态 CPython 3.11.9（嵌入 `libFreeCADBase.so`）+ LLVM 18 libc++ 运行时。ArkUI 提供参数化实体滑杆/布尔运算/圆角 + 来自 OCCT `tessellate()` 的 3D 着色预览 + Python 控制台（`runPython`）+ STEP/STL/BREP 导出。非 Qt Widgets/Coin3D 桌面 GUI（GUI 与 Sketcher/PartDesign 等模块关闭）。主智能体额外对包内全部 59 个 `.so` 独立做了 `NEEDED` 闭合检查：0 缺失、全部 ELF64 AArch64。CI 中可选的 QEMU 运行步骤因 runner 无 `qemu-aarch64-static` 而跳过，未做运行验证。
- **Octave `11.3.0`**：原版源码零补丁交叉编译 `liboctave.so.13`/`liboctinterp.so.15`，嵌入 Flang 交叉 LAPACK 3.12 + OpenBLAS + FFTW，ArkUI 控制台/脚本编辑器 + Canvas 曲线图。非 Qt GUI；部分可选外部库（SuiteSparse/HDF5 等）关闭；未做真机运行测试。
- **Blender `5.3.0-alpha`**：嵌入真实交叉编译的 `libbf_blenlib.a`/`libbf_intern_ghost.a`/`libbf_dna.a` 等，在 ArkUI `XComponent` 上由 `GHOST_ContextEGL` 建立 GLES3 上下文渲染 Blender CDT/Perlin fBm 地形网格。这是 Blender 核心几何与窗口层 `.hap`，**不是**完整桌面 Blender（未链接 `libblender.so`，无 Python/Cycles/EEVEE/`bf_gpu`）。未做真机运行测试。
- **签名与真机**：所有 `.hap` 使用 OpenHarmony 官方公开 debug 材料（`os_integration` profile）签名，适用于 OpenHarmony 开发/测试设备；华为商用零售 HarmonyOS NEXT 手机需开发者账号证书与绑定 UDID 的 profile。**全部 22 个 `.hap` 均未在物理真机或模拟器上安装运行。**


## 7 个新候选双端补齐与严格同源对齐（Android APK + HarmonyOS `.hap`）

针对此前官方目录里 7 个未移植应用（`anicraft`、`texturecraft`、`materialcraft`、`craft-anything`、`stencilcraft`、`loopcraft`、`boxcraft`），已全部补齐 **Android 原生 APK** 与 **HarmonyOS 原生 `.hap`**，且每款两端都固定拉取**完全相同的 40 位上游 commit SHA**（CI 校验 commit 一致才构建）。Android APK 全部统一使用 **Mac debug 证书**（证书 SHA-256 `9c0dbe75bdd9397ed171b8562105d9d51e814753ef9b488634cf0fb60524f066`）云端重签，附共享 `SHA256SUMS.txt`；鸿蒙 `.hap` 使用公开 OpenHarmony debug 测试材料签名，各附 `SHA256SUMS.txt`。

- Android 下载总页（7 款都在此 Release，已同步上架到主页 `android-ports`，主页原生应用数 23 → **30**，跟踪器未移植候选降为 **0**）：[`tzhazuma/artcraft-android` Release `v2026.12.25-candidates`](https://github.com/tzhazuma/artcraft-android/releases/tag/v2026.12.25-candidates)（Mac 重签 CI run `51764386418`；重签后 7 个线上资产 `digest`/`SHA256SUMS.txt` 复核一致，样本本地 `apksigner verify --print-certs` 证书指纹 `9c0dbe75…` 确认）。
- 鸿蒙 `.hap`：全部经主智能体从线上独立重新下载核对 sha256/sums/digest 一致、`verify-app success`、`.so` ELF64 AArch64 且含真实 Rust 符号。

| 候选 | 统一 pinned 上游 commit | Android 包（大小） | 鸿蒙 `.hap`（大小 / sha256 前 16 位）与 Release |
|---|---|---|---|
| AniCraft | `e2e8a68d6791d088553fb295d6820f2eb72015b7`（`v0.3.0`） | `anicraft-0.3.0-android-arm64.apk`（47,618,863 B） | `anicraft-0.3.0-openharmony-arm64.hap`（21,093,479 B / `67aadd38aa967d0e`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/anicraft-v0.3.0-ohos) |
| TextureCraft | `a9bcffc905db6ae3d9c421474ac21b5c3d692227`（`v0.7.4`） | `texturecraft-0.7.4-android-arm64.apk`（79,498,031 B） | `texturecraft-0.7.4-openharmony-arm64.hap`（3,605,013 B / `6c5a40194586419e`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/texturecraft-v0.7.4-ohos) |
| MaterialCraft | `c913d46dd0d04061be13b885212dc366e6a89123`（`v0.5.0`） | `materialcraft-0.5.0-android-arm64.apk`（106,773,295 B） | `materialcraft-0.5.0-openharmony-arm64.hap`（11,291,586 B / `defe82498ca4e446`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/materialcraft-v0.5.0-ohos) |
| Craft Anything | `147ae6fec8af767c5e90dc190794c2610431d52e`（`v0.7.0`） | `craft-anything-0.7.0-android-arm64.apk`（51,301,246 B） | `craftanything-0.7.0-openharmony-arm64.hap`（19,005,376 B / `dfdb818a1c920b58`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/craftanything-v0.7.0-ohos) |
| StencilCraft | `11e40181ab2faeaa18e273d09d1e03c352664a2e`（`v0.1.1`） | `stencilcraft-0.1.1-android-arm64.apk`（143,567,663 B） | `stencilcraft-0.1.1-openharmony-arm64.hap`（11,373,185 B / `9e9f0d7a085fe71b`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/stencilcraft-v0.1.1-ohos) |
| LoopCraft | `b8c44d83bc367d878033186893a0a80f5a78a20d`（无 release tag，`main` 固定 commit，v0.1.1） | `loopcraft-0.1.1-android-arm64.apk`（80,509,743 B） | `loopcraft-0.1.1-openharmony-arm64.hap`（5,162,998 B / `8d34287b2cc22c59`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/loopcraft-v0.1.1-ohos) |
| BoxCraft | `e6a3e069dc78a352d3585b8d2c355f715f72a204`（无 release tag，`main` 固定 commit，v0.1.0） | `boxcraft-0.1.0-android-arm64.apk`（51,153,711 B） | `boxcraft-0.1.0-openharmony-arm64.hap`（3,743,054 B / `afe13d78297c9818`）· [Release](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/boxcraft-v0.1.0-ohos) |

- **Android 形态**：把上游桌面 egui 引擎与 UI 直接经 `eframe`/`wgpu` GameActivity 交叉编译为原生 APK（AniCraft 用 CPU 档且关音频输出；部分应用 `rfd` 文件对话框为占位桩、剪贴板为桩/补丁；均未做真机运行测试）。
- **鸿蒙形态**：交叉编译上游纯 Rust 核心 crate 并由 ArkUI 原生工作台驱动（AniCraft 交叉 15 个 crate 含 `anicraft-doc` 关键帧求值/Easing 与可编辑关键帧画布；TextureCraft `texel`+`core` 噪声/混合/法线/Cook-Torrance 与拖光源画布；MaterialCraft `nodes`/`core` 真实 `NodeDefinition::cook` 9 节点链与 GGX 光照预览；Craft Anything `evidence`/`formats` WASM/ASAR 构建解析；StencilCraft `geom`/`doc`/`kerf`/`tiling` 刀模偏移画布；LoopCraft `dsp`/`project`/`audio` 步进音序器离线渲染波形与 FFT 频谱；BoxCraft `model` 纯 Rust 定义规划模型——鸿蒙不含完整桌面 egui UI，BoxCraft 无 hypervisor 后端、Craft Anything 不含在线 AI 流水线）。鸿蒙这 7 款 bridge 的宿主 `cargo test` 均在 CI 通过后才交叉编译；全部未做真机安装运行测试。


## 候选应用鸿蒙端硬件/AI/QEMU 能力增强版（独立新 Release，旧基础版保留）

以下 `.hap` 均由主智能体重新下载独立核对 sha256/sums/API digest 一致、`verify-app` 通过、ELF64 AArch64 原生库，**均未做真机安装运行测试**，签名仍为 OpenHarmony 公开 debug 测试材料：

| 增强能力 | 编译的真实上游内容与技术实现 | 大小 / 完整 SHA-256 | Release |
|---|---|---|---|
| **AniCraft GPU 渲染 + 扬声器音频** | 上游 `anicraft-gpu`（wgpu 30 compute 着色器）stage 渲染离屏读出 RGBA 后经 ArkUI `PixelMap` 上屏（有 GPU/CPU 对照开关）；上游 `anicraft_audio::mix` 混音经 NDK `OHAudio` `OnWriteData` 回调（`libohaudio.so`）播放。包内 `NEEDED` 实测含 `libohaudio.so`，宿主测试 9/9 通过。 | 31,482,475 B / `7467c22b1d5ee950c53aaa6efe467d836419d9827376adf282883c32e745226e` | [anicraft-v0.3.0-ohos-gpu](https://github.com/tzhazuma/artcraft-harmonyos/releases/tag/anicraft-v0.3.0-ohos-gpu) |
| **Craft Anything 在线 AI 流水线** | 交叉编译 40 个 crate（含 `craft-anything-ai`、`engine`/`engines`、oxc `js`/`analysis`、`ureq 3.6` + `rustls 0.23 (ring)` + 内置 `webpki-roots` 根证书），走真实上游 `AiConfig`/`AiHub`/`Conversation` agent loop；密钥用上游 `KeyStore` 文件存储（0600 `ai-keys.toml`），`module.json` 已含 `ohos.permission.INTERNET`（已在 `.hap` 内验证）。用户在界面填 API Base URL、API Key、Model（OpenAI 兼容或 Anthropic），支持测试连接、拉模型列表与多轮流式对话。宿主测试 5/5 通过。 | 74,013,579 B / `638212f22727abaa3f9aa62e1a26d2687d3986c9e6be61c3839a8baf6bfe4628` | [craftanything-v0.7.0-ohos-ai](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/craftanything-v0.7.0-ohos-ai) |
| **LoopCraft 扬声器硬件音频** | 上游 `render_offline` 渲染 44.1 kHz 双声道 S16LE PCM，送入鸿蒙 NDK `OHAudio`（`OH_AudioStreamBuilder`/`OH_AudioRenderer` 回调播放，`libohaudio.so` 在 `DT_NEEDED`）；BPM/音符改动可实时重渲染重播，界面显示已播放帧计数。宿主测试 6/6 通过（含非静音 PCM 断言）。 | 5,268,983 B / `7bd940b6ad76ba461716dbca408af01a10c604803eb23e9279833192271973e3` | [loopcraft-v0.1.1-ohos-audio](https://github.com/tzhazuma/artcraft-harmonyos-extra/releases/tag/loopcraft-v0.1.1-ohos-audio) |
| **StencilCraft USB OTG + 蓝牙切割** | 交叉编译 `craft-machine`、`craft-plotter`、`craft-gcode` 及 `stencilcraft` 几何/刀模 crate（vendored `linesweeper` patch）；自定义 `OhosUsbTransport`/`OhosBtSppTransport` 实现上游 `craft_machine::Transport` trait，USB 用上游 `MachineDriver::send` 交互发送，底层走鸿蒙 USB DDK `OH_Usb_*`（`libusb_ndk.z.so` 在 `DT_NEEDED`）；蓝牙走 ArkTS `@ohos.bluetooth.socket` `sppConnect` SPP RFCOMM。权限为 `ACCESS_DDK_USB`（系统级，真机或需 ACL 授权）与 `ACCESS_BLUETOOTH`。宿主测试 9/9 通过。 | 13,782,607 B / `b397067d866b6cc2515c12d35871734352de2a210251bf1419e40c1f17b7917e` | [stencilcraft-v0.1.1-usb-bt-ohos](https://github.com/tzhazuma/stencilcraft-harmonyos/releases/tag/stencilcraft-v0.1.1-usb-bt-ohos)（新仓 `tzhazuma/stencilcraft-harmonyos`） |

### BoxCraft 内嵌真实 QEMU 虚拟机引擎（鸿蒙 `.hap`）

- Release：[tzhazuma/boxcraft-harmonyos `boxcraft-qemu-v0.1.0-ohos`](https://github.com/tzhazuma/boxcraft-harmonyos/releases/tag/boxcraft-qemu-v0.1.0-ohos)（新仓 [`tzhazuma/boxcraft-harmonyos`](https://github.com/tzhazuma/boxcraft-harmonyos)，CI run `51911635565` 成功）。资产 `boxcraft-0.1.0-qemu-openharmony-arm64.hap`（62,658,795 B），sha256 `61910d570827d26632ec133a47e471bfa0b85e01eab7ed5382833b6d3147f017`。
- **QEMU 引擎来源与运行方式**：采用已在华为应用市场验证过的开源鸿蒙 QEMU 方案 [`harmoninux/HiSH`](https://github.com/harmoninux/HiSH) 的 QEMU 分支 [`harmoninux/qemu` `hish-libqemu`](https://github.com/harmoninux/qemu) 交叉编译成共享库 `libqemu-system-aarch64-tci.so`（39.9 MB，`--target-list=aarch64-softmmu` + TCG **TCI 纯软件指令解释器** `--enable-tcg-interpreter`，无 JIT 权限的手机也能跑）与 `libqemu-img.so`（QEMU 磁盘镜像工具）。NAPI 通过 `dlopen` + `dlsym("qemu_system_entry")` / `dlsym("qemu_img_entry")` 在应用进程内调用，**不走 `exec` 子进程**，绕过沙箱执行限制。
- **BoxCraft 真实模型集成**：交叉编译 BoxCraft 固定 commit `e6a3e069...` 的 `boxcraft-model` 模型定义校验与 VM 规格逻辑，由模型参数生成 QEMU 启动参数（CPU/RAM/磁盘）。
- **内置可启动客户机镜像**：HAP `rawfile` 内嵌 ARM64 Linux 内核（`kernel_aarch64` 9.64 MB）与 initramfs（`initramfs.cpio.gz` 3.97 MB）及 `efi-virtio.rom`/keymaps，点“启动虚拟机”即在内核旁用 `-M virt` 直接引导。ArkUI 提供串口终端视图（收发 FIFO 读写）、模型验证、通过 `qemu_img_entry` 创建 qcow2 磁盘与关机控制。
- **主智能体独立验证**：本地重新下载核对 sha256 == API digest == `SHA256SUMS.txt`、`verify-app success`；5 个 `.so` 全部 ELF64 AArch64 且 `NEEDED` 闭合 0 缺失；`nm -D` 确认导出 `qemu_system_entry` 与 `qemu_img_entry`。**未在真机运行 QEMU**（TCI 纯软件模拟速度有限），CI 另做了宿主 QEMU 引导客户机镜像验证（细节见该仓 README）。

