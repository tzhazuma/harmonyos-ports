# harmonyos-ports

将 `tzhazuma` 的 Android 移植系列继续移植到 **鸿蒙原生端（HarmonyOS NEXT / OpenHarmony 原生 `.hap` 包，arm64-v8a）**。

> 目标格式为鸿蒙原生 `.hap`（ArkTS/ArkUI 工程 + OHOS NDK `aarch64-linux-ohos` 原生库），不是 Android APK 改名或直接套壳运行 AOSP APK。
> 所有自动构建产物默认在 CI 做编译与打包静态校验；**未经真机安装运行验证的包会在各自 Release 明确标注**。

## 仓库与跟踪目录

- 主仓 `tzhazuma/harmonyos-ports`：总览、上游跟踪清单（`upstream-manifest.json`）、每日定时上游跟踪 workflow（`.github/workflows/track-upstream.yml`）、共享工具链下载/签名经验。
- 首批移植仓（按计划逐步建立）：
  - `notecraft-harmonyos`：NoteCraft（上游 `AlienTechSoftware/notecraft`）— Rust 原生支持 `aarch64-unknown-linux-ohos` target，优先打通端到端 `.hap`。
  - `craft-launcher-harmonyos`：Craft Launcher（上游 `storytold/craft-launcher`）— Rust core + ArkUI 壳。
  - `artcraft-harmonyos`：ArtCraft 15 款应用套件（上游 `storytold/*`、`tangency-labs/solidcraft`、`UCSLabs/mailcraft`）— 基于 `egui`/`craft-runtime` 的 Rust 应用，原生库交叉到 `aarch64-unknown-linux-ohos` + ArkUI/XComponent 壳。
  - `octave-harmonyos`：GNU Octave（Qt / C++ / Fortran 依赖链移植，需评估 Qt for HarmonyOS / musl 依赖）。
  - `freecad-harmonyos`：FreeCAD（Qt / OCCT / Coin3D 依赖链移植，需评估 Qt for HarmonyOS / musl 依赖）。
  - `blender-harmonyos`：Blender（大型 C++ / OpenGL/Vulkan 窗口后端适配，后续攻坚）。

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
