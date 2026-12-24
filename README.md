# harmonyos-ports

将 `tzhazuma` 的 Android 移植系列继续移植到 **鸿蒙原生端（HarmonyOS NEXT / OpenHarmony 原生 `.hap` 包，arm64-v8a）**。

> 目标格式为鸿蒙原生 `.hap`（ArkTS/ArkUI 工程 + OHOS NDK `aarch64-linux-ohos` 原生库），不是 Android APK 改名或直接套壳运行 AOSP APK。
> 所有自动构建产物默认在 CI 做编译与打包静态校验；**未经真机安装运行验证的包会在各自 Release 明确标注**。

## 仓库与跟踪目录

- 主仓 `tzhazuma/harmonyos-ports`：总览、上游跟踪清单（`upstream-manifest.json`）、每日定时上游跟踪 workflow（`.github/workflows/track-upstream.yml`）、共享工具链下载/签名经验。
- 首批移植仓（按计划逐步建立）：
  - [`notecraft-harmonyos`](https://github.com/tzhazuma/notecraft-harmonyos)：NoteCraft（上游 `AlienTechSoftware/notecraft`）— 已发布原生 `.hap`（v0.0.42，Rust 核心 + ArkUI 界面）。
  - [`craft-launcher-harmonyos`](https://github.com/tzhazuma/craft-launcher-harmonyos)：Craft Launcher（上游 `storytold/craft-launcher` `v0.21.2`）— 已发布原生 `.hap`（`artcraft-launcher-core` + ArkUI 检查器界面）。
  - [`artcraft-harmonyos`](https://github.com/tzhazuma/artcraft-harmonyos)：ArtCraft 系列应用套件 — 已发布两批共 7 款原生 `.hap`（首批 GridCraft、CADCraft、SoundCraft；第二批 WordCraft、PhotoCraft、VectorCraft、LightCraft），交叉编译上游 Rust 核心 crate 到 `aarch64-unknown-linux-ohos` 并用 ArkUI 原生交互工作台重写界面（非搬移 `egui` UI）。
  - [`ohos-fortran-toolchain`](https://github.com/tzhazuma/ohos-fortran-toolchain)：面向 OHOS musl (`aarch64-unknown-linux-ohos`) 的 Fortran 交叉工具链（调研开源预编译 flang/gfortran 方案 + 自建交叉运行时，服务 Octave/OpenBLAS-LAPACK）。
  - [`blender-harmonyos`](https://github.com/tzhazuma/blender-harmonyos)：Blender 鸿蒙原生移植攻坚 — 已发布 musl 依赖包 `ohos-deps-v1` 与 GHOST 窗口后端/核心静态库 `ohos-core-v1`（尚未链接完整 `libblender.so` 或 `.hap`）。
  - [`qt6-openharmony`](https://github.com/tzhazuma/qt6-openharmony)：参考 OpenHarmony SIG 公开 Qt 移植补丁实现 Qt `6.8.3` 的 OpenHarmony QPA 移植补丁（`libQt6Core`/`libQt6Gui`/`libqohos` 已在本地交叉编出 ELF64 AArch64，CI 复现与 Release 发布推进中）。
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

