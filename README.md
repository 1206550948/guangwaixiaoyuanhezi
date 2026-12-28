# 广外校园盒子 · 原生版（iOS 液态玻璃 + Android 原生）

> 广外（广西外国语学院）校园生活助手，**2.1.0** 双端原生：iOS 用 **SwiftUI 原生重写**（iOS 26 Liquid Glass，不是 H5 套壳），Android 用**纯 Java 重写**（Android 5.0+，全机型兼容）。教务 / 成绩 / 电费 / 校园通知全部原生直连，不经过任何自建服务器。

[![Build iOS](https://github.com/1206550948/guangwaixiaoyuanhezi/actions/workflows/build-unsigned-ipa.yml/badge.svg)](https://github.com/1206550948/guangwaixiaoyuanhezi/actions/workflows/build-unsigned-ipa.yml)
[![Build Android](https://github.com/1206550948/guangwaixiaoyuanhezi/actions/workflows/build-android-apk.yml/badge.svg)](https://github.com/1206550948/guangwaixiaoyuanhezi/actions/workflows/build-android-apk.yml)
[![Release](https://img.shields.io/github/v/release/1206550948/guangwaixiaoyuanhezi)](https://github.com/1206550948/guangwaixiaoyuanhezi/releases)
[![License](https://img.shields.io/github/license/1206550948/guangwaixiaoyuanhezi)](LICENSE)

> ⚠️ 本项目是个人非官方客户端，与广西外国语学院官方无关。成绩 / 课表接口沿用旧版 H5 已验证的教务协议，具体以学校系统为准。

## 下载 v2.1.0（APK / IPA / 源码 一起发布）

全部产物都在 [Releases · v2.1.0](https://github.com/1206550948/guangwaixiaoyuanhezi/releases/tag/v2.1.0) 的 **Assets** 区，按“安装包不进 Git”的原则与源码分开存放；Git 分支里只有源码与文档。

| 附件 | 适用平台 | 说明 |
| --- | --- | --- |
| `GXUFLCampusBox-android-v2.1.0.apk` | Android 5.0+（小米 / 红米澎湃 OS、vivo、OPPO、三星等；华为鸿蒙 5/6/7 需用「卓易通」安装） | **已签名 APK**，下载后直接安装；与 1.0.1 起使用同一自签名证书，可覆盖升级。纯 Java、无 `.so`，含系统通知、精确闹钟与触感反馈 |
| `GXUFLCampusBox-native-unsigned.ipa` | iPhone · iOS 26.0+（arm64） | **未签名 IPA**，需用 AltStore / Sideloadly / 爱思助手等工具自签安装；由 GitHub Actions 在 Xcode 26 上编译 |
| `GXUFLCampusBox-source-v2.1.0.zip` | 开发者 | **完整源码包**：iOS（SwiftUI，37 个 Swift 文件）+ Android（纯 Java）+ 文档 + GitHub Actions 工作流 + 校验脚本；与仓库 `v2.1.0` 标签内容一致，解压即可按本 README 构建 |
| `GXUFLCampusBox-iOS-promo-v2.1.0.mp4` | 展示 | **iPhone 版宣传视频**（1080×1920）：课表、成绩查询、考试时间地点、电费查询、热水洗澡、取件身份码、校园地图、八套主题切换 |

校验值（SHA-256）：

```text
60d0da54d3d0bb89983ba51e51487c871635bb316ce9ab0030bedc627d3735d3  GXUFLCampusBox-android-v2.1.0.apk
760c17912c0e660c351d8ddf3f9cc306241fe9b82b5e3ef853556a9ec2d21020  GXUFLCampusBox-native-unsigned.ipa
```

> GitHub 还会在 Release 页底部自动附带 `Source code (zip)` / `Source code (tar.gz)` 两个链接；需要“下载即用、带中文说明与完整工程”的源码请取 `GXUFLCampusBox-source-v2.1.0.zip`。

## 功能

| 页面 | 内容 |
| --- | --- |
| 首页 | 动态问候、当前周、下一节 / 正在上的课与倒计时、天气卡、最近一条备忘录、下一场考试、提醒角标、校园通知（调课重点标记） |
| 课表 | 秋季 / 春季学期切换、本周 / 前后周；周一至周日整周一页网格，课程块按节次排布并点开详情，考试按日期与时间排进对应格子；「考试安排」列表保留；下拉同步 |
| 学习 | 成绩摘要与完整成绩面板（学期筛选、加权平均 / 已获学分）、备忘录增删改 / 完成 / 恢复 / 到期提醒、《新生代英语（第二版）》基础教程 1 / 2 单词练习（可按书本、单元选择，英译中 / 中译英，按天统计） |
| 校园 | 空港校区离线地图（置顶）、拼多多 / 淘宝取件身份码深链、热水洗澡（原生趣智蓝牙水表，扫描后按蓝牙名称手动配对，二维码设备码可选）、**宿舍电费查询**（统一缴费中心，可按房间号搜索，也可点「选择电表」按校区 → 楼栋 / 园区 → 房间逐级点选，查实时余额）、按课表估算的今日空档、提醒中心、教务 / 官网快捷入口 |
| 我的 | 可点击登录的资料卡、八套配色（极光 / 晚霞 / 海盐 / 青柠 + 蝴蝶结 / 小狗 / 蜜桃 / 星夜主题）、浅色 / 深色 / 跟随系统、触感开关、通知权限与开关、每日晨间简报（时间可选，附一言鼓励语）与第一节课提前 30 分钟提醒、教务登录状态、秋季 / 春季学期切换、同步、退出并清除教务缓存、学期第 1 周周一日期 |

### 实现要点

- **教务原生直连**：`URLSession` 走统一认证 `sso.gxufl.edu.cn`（图形验证码 → MD5 登录 → 确认授权），落回 `jwxt.gxufl.com` 会话；课表 / 考试 / 成绩分别对应 `POST /kbcx/xskbcx_cxXsgrkb.html?gnmkdm=N2151`、`POST /kwgl/kscx_cxXsksxxIndex.html?doType=query`、`POST /cjcx/cjcx_cxXsgrcj.html?doType=query&gnmkdm=N305005`。
- **成绩口径**：加权平均只统计百分制成绩，等级制成绩照常显示但不计入；已获学分按未挂科课程累计；挂科 / 缺考标红。请求参数 `queryModel.sortName` 必须为**单个空格**；解析兼容 `{items:[…]}`、顶层数组与 `data` 包装。
- **课表周次**：2026 秋季第 1 周周一锚定为 `2026-08-31`（旧版误存的 `2026-09-07` 一次性迁移）；周次从归一化后的周一计算，手动改日期自动落到所在周周一。
- **热水洗澡**：`CoreBluetooth` 只扫描 `KLCXKJ` 广播，连接 `FF00/FF01/FF02`。登录后扫描附近水表，列表直接显示蓝牙广播名称（如 `KLCXKJ-328`），点选「配对」后用只读 `0x23` 读出 6 字节设备码，再向趣智云端核对设备名称与位置（如「某宿舍 328」）；二维码 / 12 位设备码折叠为可选的备用方式。开阀走「查空闲 → 云端预扣单 `downData` → BLE `0x21`」，关阀 `0x22` 后 `0x85` 采集 → 云端算费 → AES-128-ECB 解密 `clData` → `0x86` 写回结算；超时只重查状态、不盲目重发，明确拒绝自动回滚预扣，结算失败保留「已关阀、待补结算」。
- **每日晨间通知**：`NotificationScheduler` 用本机 `UNCalendarNotificationTrigger` 预排未来 7 天通知——每天设定时间（默认 07:00）推送天气 + 当天课程，**有课没课都附一句鼓励语**；没课的日子则推送天气 + 鼓励语；调课当天的简报会追加从学校通知里摘抄的「调课提醒」；每天第一节课前 30 分钟单独推送课程、时间、教室与当天课程数。鼓励语由 `QuoteService` 从「一言」Hitokoto 公开 API（`v1.hitokoto.cn`，文学 / 诗词 / 哲学 / 原创分类）在线抓取，按日期缓存未来 7 天、互不重复，排通知前自动补抓；离线或抓取失败时回退内置 120 条文案按日期轮换。课表、天气（Open-Meteo 7 天逐日预报）或设置变化后自动重排。
- **主题配色**：八套配色。四套基础配色（极光 / 晚霞 / 海盐 / 青柠）保持纯净渐变；四套主题配色各自带静态点缀图案——蝴蝶结（粉嫩猫系 + 小蝴蝶结）、小狗（奶油焦糖 + 爪印）、蜜桃（蜜桃粉 + 爱心）、星夜（靛紫星光 + 五角星）。图案由 `AuroraBackdrop` 的 `Canvas` 与 Android `BackdropView` 的 `Path` 一次性绘制，位置与形状两端一致，不参与动画、不影响帧率。
- **字体颜色与界面透明度**：设置 → 外观可切换字体颜色（默认 / 墨黑 / 深灰 / 藏蓝 / 咖啡 / 莓紫 / 主题色），并拖动「界面透明度」滑杆（30%–100%，默认 100% 纯液态玻璃；调低后卡片更实、背景光斑与图案变淡）；iOS 与 Android 双端同步。
- **触感反馈（Android）**：切换标签、点选配色 / 字体颜色、开关、电表选择与电费查询时轻震一下（`Haptics`，Android 12+ 用 `VibratorManager`，旧机型回退 `Vibrator`，遵循系统触感开关）；「我的 → 触感反馈」可单独关闭。
- **小米澎湃 OS / 红米适配（Android）**：纯 Java 无 `.so`，不受 Android 16 的 16KB 页大小与强制 edge-to-edge 影响；澎湃 OS 1/2/3 与红米 K 系列（含 K100 Pro）可直接安装；已声明 `USE_EXACT_ALARM` + `SCHEDULE_EXACT_ALARM` 让提醒更准时，若系统省电策略限制后台可在应用信息里设为「无限制」并允许自启动。
- **天气**：Open-Meteo，无需 API Key。
- **校园通知**：`NoticeService` 抓取 `https://jwc.gxufl.edu.cn/node/tzgg` 列表与详情，正文为 PDF 附件时用 `PDFKit` 提取文字；调课 / 停课 / 补课 / 课程调整类通知标记为重点，并摘抄涉及日期，在当天晨间简报中推送。
- **宿舍电费**：`ElectricityService` 用登录教务时的学号与密码向学校统一缴费中心 `https://ipayapi.gxufl.com/api` 换取查询凭据（JWT，约 10 天有效，只存在内存），`POST /user/ele/tree` 拉取约 7400 个电表并保留「校区 → 楼栋 / 园区 → 房间 → 电表」的层级：既能按「名称完全匹配 → 名称包含 → 其他」搜索房间，也能点「选择电表」逐级点选（每一级都带关键词筛选，输入 328 可一路筛到对应房间），`POST /user/ele/balanceV2` 读取实时余额与读表时间。只读查询，不调用充值 / 下单接口；学号密码与 JWT 不落盘，退出登录或登录过期后需重新登录教务才能再次查询。

## 目录结构

```text
.
├─ project.yml                  # XcodeGen 工程定义（iOS 26.0 / arm64 iPhone）
├─ GXUFLCampusBox/              # iOS 原生源码（37 个 Swift 文件）
│  ├─ App/                      # 入口、AppModel、主题、根视图、通用玻璃组件
│  ├─ Features/                 # Home / Schedule / Study / Campus / Settings / Sheets
│  ├─ Services/                 # 教务 SSO、电费、天气、通知、外链、热水 BLE 与趣智云
│  ├─ Assets.xcassets/          # 应用图标、离线校园地图、启动底色
│  ├─ Info.plist
│  └─ PrivacyInfo.xcprivacy
├─ android/                     # Android 原生源码（纯 Java，Android 5.0+，见 android/README.md）
├─ scripts/                     # 图标生成与静态校验脚本
├─ design-preview/              # 静态设计稿源（HTML）与截图 / 合成脚本
├─ docs/                        # 设计说明、数据使用与字段说明
├─ .github/workflows/           # GitHub Actions：iOS 无签名 IPA + Android 签名 APK
├─ requirements.txt             # Python 脚本依赖
├─ CHANGELOG.md
└─ LICENSE
```

## 环境要求

| 用途 | 要求 |
| --- | --- |
| 编译 / 运行 | macOS + Xcode 26（iOS 26 SDK）+ [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.49+ |
| 真机 | iPhone，iOS 26.0 及以上（使用了 iOS 26 Liquid Glass API，无旧系统降级） |
| 静态校验脚本 | Python 3.11+、Pillow；可选 PyYAML、tree-sitter、tree-sitter-swift |
| 设计稿脚本（可选） | Node.js 18+、`playwright-core` |

## 快速开始

```bash
git clone https://github.com/1206550948/guangwaixiaoyuanhezi.git
cd guangwaixiaoyuanhezi

# 1. 安装 XcodeGen（macOS）
brew install xcodegen

# 2. 生成 Xcode 工程
xcodegen generate

# 3. 打开并运行
open GXUFLCampusBox.xcodeproj
```

在 Xcode 26 里选择一台 iOS 26+ 的真机，到 Target → Signing & Capabilities 选择自己的 Team 开启自动签名即可运行。模拟器可以预览界面，但 Liquid Glass 与 Taptic 的最终表现以真机为准。

### Android 原生版（2.1.0，Android 5.0+）

Android 版与 iOS 版功能对齐（首页 / 课表含考试块 / 新生代英语单词 / 校园含电费与身份码 / 我的含晨间简报与第一节课提醒），源码在 [`android/`](android/README.md)：纯 Java，不依赖 Gradle / AndroidX / 任何第三方库，无 `.so`，一个 APK 通吃 ARMv7 / ARM64 老新机型（`minSdk 21`，targetSdk 34）。

```bash
export JAVA_HOME=/path/to/jdk17 ANDROID_HOME=/path/to/android-sdk
python3 android/build_apk.py          # 输出 dist/GXUFLCampusBox-android-v2.1.0.apk
```

推送 `main` 或手动触发 Actions → **build-android-apk** 会在 `ubuntu-latest` 上构建、校验并上传产物；推送 `v*` 标签时，APK 与 IPA 会一起附加到同一个 GitHub Release（`GXUFLCampusBox-android-v2.1.0.apk` / `GXUFLCampusBox-native-unsigned.ipa`）。APK 使用与旧版 1.0.1 相同的自签名证书，可直接覆盖安装；旧机型兼容处理、核心层自测命令见 [android/README.md](android/README.md)。

### 云端打包无签名 IPA（没有 Mac 也能用）

推送到 `main` 或手动触发 Actions → **build-native-unsigned-ipa**：在 `macos-26-intel` runner 上用 Xcode 26 归档 arm64 设备版，产物在运行页底部 Artifacts（`gxufl-campus-box-native-unsigned-ipa`，保留 30 天）。

推送 `v*` 标签会自动创建 Release 并附上 `GXUFLCampusBox-native-unsigned.ipa`：

```bash
git tag -a v2.1.0 -m "v2.1.0"
git push origin v2.1.0
```

下载地址见 [Releases](https://github.com/1206550948/guangwaixiaoyuanhezi/releases)。这是**未签名 IPA**，需用 Sideloadly / AltStore / 爱思助手等工具重签后安装。

## 常用命令

```bash
# 静态校验：Swift 语法树、project.yml、工作流、Info.plist / 隐私清单、资源、凭据扫描
python scripts/validate_project.py

# 重新生成 1024 应用图标（极简「合」图标，需要 Pillow）
python scripts/make_icon.py

# 可选：重新截图 / 合成静态设计稿（输出到 设计稿/，已被 .gitignore 忽略）
node design-preview/capture.mjs
python design-preview/compose.py
```

可选环境变量：`APP_ICON_FONT`、`DESIGN_FONT`、`DESIGN_FONT_BOLD`（中文字体路径），`PLAYWRIGHT_MODULE`、`CHROME_PATH`（playwright 模块与浏览器路径）。

## 文档

- [docs/数据使用与字段说明.md](docs/数据使用与字段说明.md)：本地存储键、字段含义、清理方式
- [docs/设计说明.md](docs/设计说明.md)：视觉与交互设计说明
- [CHANGELOG.md](CHANGELOG.md)：版本变更记录

## 数据与隐私

- 不收集、不上传账号密码到任何自建服务器，不使用统计 / 广告 SDK；
- 教务密码、趣智校园密码与短信验证码只在登录面板内存中保留到登录成功或关闭面板，不落盘、不写日志；
- 退出教务会删除本机课表 / 考试 / 成绩缓存与学校域 Cookie，不影响备忘录、外观与设置；
- 网络请求只直连学校系统、统一认证与统一缴费中心（电费）、Open-Meteo、一言（Hitokoto）与趣智校园云；热水设备控制通过本机 BLE 直连水表；
- 电费查询复用登录教务时的学号与密码换取缴费中心查询凭据，只保留在进程内存，不写入磁盘；本机只保存上次查询的宿舍房间号；
- 身份码入口只做跳转，不读取或保存取件信息；
- Android 版使用同等的隐私边界：`SharedPreferences` 仅存数据缓存与设置，学号密码与电费凭据不落盘，权限只申请网络、通知与开机重排闹钟。

## 许可

[MIT](LICENSE) © 2026 1206550948

本项目仅供个人学习与校园生活便利使用。使用本软件访问学校系统时请遵守学校相关管理规定；因使用本软件产生的任何后果由使用者自行承担。
