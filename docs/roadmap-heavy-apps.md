# 重型应用（FreeCAD / Blender / Octave 及完整 ArtCraft 桌面 UI）鸿蒙原生移植可行性路线

本文结论均基于 2026-12-24 在已下载的 **OpenHarmony `5.0.0-Release`（API 12，版本 `5.0.0.71`）官方公开 SDK** 与上游仓库源码上的**实际检查**（非猜测）。

## 1. 已核实的 OpenHarmony 5.0 NDK 事实

- **交叉编译器**：`native/llvm/bin/aarch64-unknown-linux-ohos-clang` 与 `clang++`（Clang 15）可直接产出标准 **ELF64 AArch64** `.so` / 可执行文件（已在本机实测编译通过）。
- **musl libc**：鸿蒙 NDK sysroot 使用 musl libc（不同于 Android bionic），sysroot 位于 `native/sysroot/usr/include` 和 `native/sysroot/usr/lib/aarch64-linux-ohos`。
- **图形 API 齐备**：sysroot 中存在 `libEGL.so`、`libGLESv2.so`、`libGLESv3.so`、`libvulkan.so` —— 底层 GLES/Vulkan 图形接口可用，但应用窗口生命周期与表面创建需通过 **ArkUI `XComponent` / NativeWindow** 原生接口接入。
- **无内置 Fortran 编译器**：`native/llvm/bin` 中不存在 `flang` / `flang-new` / `gfortran`（已实测 grep 为空）。
- **无内置 Python**：sysroot 不包含 Python 头文件或 `libpython`，CPython 需要像 Android 移植那样单独交叉编译（但目标 libc 变为 musl）。

## 2. Qt GUI 路线现状（影响 FreeCAD 与 Octave 图形界面）

- **Qt 官方 `qtbase`（`6.8` 分支）`src/plugins/platforms/` 没有鸿蒙/OpenHarmony QPA 插件**：目录仅含 `android`、`ios`、`cocoa`、`xcb`、`wayland`（未列出）、`wasm`、`qnx` 等标准平台，无 `openharmony`/`ohos`/`harmonyos`。
- **OpenHarmony SIG 社区 Qt 移植**：
  - Gitee `openharmony-sig/qt`（已归档，新地址 `https://gitcode.com/openharmony-sig/qt`）README 明确：采用 `patch/v5.15.12/` 补丁形式维护 **`Qt v5.15.12`** 的 `qtbase`、`qtdeclarative`、`qtwebview`、`qtmultimedia` 等子模块补丁。
  - 社区已有基于该 `Qt 5.12.12 / 5.15.x for OpenHarmony` 栈的 **HarmonyOS PC（2in1）** 移植案例（如 KLayout on Harmony PC）。
  - 而本系列 Android 移植中 **FreeCAD 26.3 与 Octave 11.3.0 Qt GUI 均基于 Qt 6.8.3**。

### 对 FreeCAD `26.3` 的含义

- FreeCAD 依赖 Qt 6（`Qt6::Widgets` 等 Qt6 API 在 FreeCAD 26.x 中广泛使用）、OCCT 7.9.3、Coin3D（Open Inventor 系 OpenGL 场景图）、ICU、Xerces、Boost、CPython 3.11。
- 可选路线：
  1. **Qt for HarmonyOS（华为商业版 Qt 6 分支）**：若可获取商业 SDK 则评估 Qt6 for OHOS QPA；公开免登录渠道未提供可直接下载的 Qt6 鸿蒙 SDK。
  2. **OpenHarmony SIG `Qt 5.15.12` 补丁栈降级适配**：需要先交叉编译整套 Qt 5.15.12 到 musl OHOS，再让 FreeCAD 26.3 兼容 Qt5 或改回 Qt5 分支基线 —— 改动面极大，优先级低。
  3. **中间里程碑（推荐先做）**：先把 FreeCAD 核心与 **`FreeCADCmd` 无 Qt GUI 命令行核心**（或核心计算库）交叉编译到 `aarch64-unknown-linux-ohos`（musl），验证 OCCT/musl 依赖链，再决定 GUI 承载方式（ArkUI 自定义渲染 / OpenGL XComponent 桥接 Coin3D）。这一步即使要做也需先交叉 Python 3.11 到 musl（无 bionic 的 `-lpthread`/`-lrt` 桩问题，musl 原生支持 pthread/dlopen/rt，反而少一类 Android 特有链接坑）。

### 对 GNU Octave `11.3.0` 的含义

- 核心计算依赖：C++ Octave 解释器 + **Fortran（libcruft 等大量 Fortran 77 源码）** + BLAS/LAPACK（OpenBLAS 源码可交叉编译，含 Fortran LAPACK）+ FFTW + Qt 6 GUI。
- **首要硬阻塞**：OpenHarmony 5.0 NDK **不带 Fortran 前端**。在 Android 上我们使用 Termux 的 flang r30 交叉工具链（bionic 环境 runtime）解决；鸿蒙 musl 没有现成的 flang runtime。可选方案：
  - 单独构建支持 `aarch64-linux-ohos` musl target 的 LLVM Flang 交叉工具链（与 OHOS musl libc 头文件/库配套）；或
  - 用 `f2c` 等转换路径（维护成本与正确性风险高，不推荐优先）。
- GUI 同样面临 Qt 6 鸿蒙平台插件缺失问题。
- **中间里程碑（推荐先做）**：验证 BLAS/LAPACK（OpenBLAS 纯 C 部分或 C-only lapack 配置）+ Octave 纯 C/C++ 核心在 musl 下的可编译性；Fortran 前端打通之前不宣称 Octave 原生引擎已移植。

## 3. Blender `5.3.0-alpha`（官方 `android` 分支 `2ca6aa7b`）

- **优势**：底层 sysroot 有 `libvulkan.so` 和 `libEGL.so`/`libGLESv3.so`；我们 Android 移植时官方 `android` 分支已用 NDK 28 Clang 19 成功交叉编出 `libblender.so`。
- **主要工作量**：
  1. 窗口与事件后端：Blender GHOST 层需要新增 OpenHarmony 后端（通过 ArkUI `XComponent` 的 NativeWindow / OH_NativeWindow 接口和 ArkUI 触摸/键鼠事件输入，接到 GLES/Vulkan surface）——Android 分支已有 `GHOST_SystemAndroid`/`GHOST_WindowAndroid` 可参考其接口结构，但不能直接复用 NDK Android 代码。
  2. 依赖交叉编译：官方预编译 `lib-android_arm64` 二进制不可用于 musl 鸿蒙；Blender 在 musl（ Alpine/OpenHarmony 系）下需要从源码交叉编译 OCIO、OIIO、OpenEXR、OpenImageDenoise、Embree、OSL、FFmpeg、USD、CPython 3.13 等大型依赖 —— 依赖交叉工作量比 Android 预编译包大得多。
  3. 编译体量：单包 `libblender` 在我们 Android CI（ccache 预热后）仍需数十分钟链接，在 16GB 内存 runner 上需控制并发并加 swap。
- **结论**：属于最重的一档原生移植，建议排在 Rust 系与核心计算库打通之后作为专项长期攻坚；不建议在第一阶段用“空壳 HAP 调用 hello”冒充 Blender 已移植。

## 4. ArtCraft 系列完整桌面 UI vs 核心逻辑

- ArtCraft 15 款应用主体 UI 基于 **`egui` / `eframe`（winit + wgpu/glutin 桌面窗口栈）**，Rust 核心模型/引擎在 `crates/` 下大多独立。
- 两条路线：
  - **近期现实路线（正在推进）**：把每款的 **Rust 核心模型/引擎 crate** 原生交叉编译到 `aarch64-unknown-linux-ohos`，用 ArkUI 原生界面通过 NAPI 调用真实 Rust 核心能力并发布 `.hap`。这保证核心逻辑 100% 来自上游 Rust 代码、产物为真实鸿蒙原生包，但界面是 ArkUI 重写而非原 `egui` 桌面布局。
  - **远期路线（若保留原 egui 渲染）**：需为 `winit` 增加 `ohos` 后端（`winit` 社区有第三方 OpenHarmony backend 草案，成熟度需验证）并适配 `wgpu` 的 OHOS Vulkan/GLES surface（`raw-window-handle` 支持），工程量与风险均显著高于 ArkUI 壳方案。

## 5. 签名与真机安装边界

- 当前 CI 统一使用 OpenHarmony 官方公开测试材料签名的 **`app-distribution-type: os_integration` profile**（`verify-app` 验证签名与摘要通过）。
- 这类签名面向 **OpenHarmony 标准开发板 / 模拟器 / 开放本地签名的设备**；**华为商用 HarmonyOS NEXT 手机（非开放 root/商用零售签名策略）不会接受此类自签 os_integration profile**，商用设备安装必须改用华为开发者账号申请的调试证书 + AppGallery 调试 provisioning profile（绑定设备 UDID）或正式上架 profile。
- 本仓所有未真机验证的产物均如实标注“未做真机安装/运行验证”。

## 补充：已在 GitHub Actions 实测交叉编译的底层依赖（2026-12-24）

见 [`heavy-deps-probe-results.md`](heavy-deps-probe-results.md)（workflow `probe-heavy-deps.yml` 实测）：

- **CPython 3.11.9 `libpython3.11.so` 交叉编译到 OHOS musl NDK：实测通过**（`cross configure` 与 `cross make` 均 rc=0）。对 FreeCAD / Blender 来说，嵌入 Python 运行时的最大不确定性之一已经排除；仍需适配 C 扩展与标准库打包。
- **OpenBLAS `NO_FORTRAN=1` 纯 C BLAS：实测通过**（产出 ELF64 AArch64 对象文件）。仅覆盖纯 C BLAS，不含 Fortran LAPACK；Octave 完整数值栈仍卡在 **NDK 无 Fortran 前端** + Qt6 鸿蒙 QPA 缺失这两项。


---

## 2026-12-24 后续实测更新（上述路线已部分落地）

- **Fortran 阻塞已打通工具链层**：`tzhazuma/ohos-fortran-toolchain` 发布 `flang-ohos-musl-v1`（LLVM Flang 21.1.8 + 交叉 `flang-rt` + 含 LAPACK 的 OpenBLAS 0.3.34），qemu-aarch64 实跑 `dgesv` 通过，共享库仅依赖 OHOS `libc.so`。Octave 剩余阻塞转为：autoconf 对 LLVM Flang 的 F77 探测适配 + libcruft 编译 + Qt 6.8.3 Widgets/QPA 真机验证。
- **Qt 6.8.3 QPA 补丁已产出**：`tzhazuma/qt6-openharmony` 发布 `qtbase-6.8.3-ohos-patches-v1`，Core/Gui/`libqohos.so` 交叉链接成功且符号审计 0 缺失。FreeCAD/Octave GUI 下一步是在该补丁基础上交叉 Qt Widgets/OpenGL 模块并接入 ArkUI `XComponent`。
- **Blender**：`tzhazuma/blender-harmonyos` 已发布 musl 依赖 18 个与 GHOST OHOS 窗口后端（`libbf_intern_ghost.a`）+ `libbf_blenlib.a` 等静态库（Release `ohos-deps-v1`、`ohos-core-v1`）；完整 `libblender.so` 仍需 OIIO/OCIO musl 交叉、GLES3 epoxy 替代与链接阶段验证。
