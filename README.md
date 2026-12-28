# 广外校园盒子 · 原生液态玻璃版

> 用 **SwiftUI 原生重写**的广外校园生活助手（iOS 26），不是 H5 套壳：界面直接使用系统 Liquid Glass，交互使用 Taptic Engine，教务 / 成绩 / 热水全部原生直连，不经过任何自建服务器。

[![Build](https://github.com/1206550948/guangwaixiaoyuanhezi/actions/workflows/build-unsigned-ipa.yml/badge.svg)](https://github.com/1206550948/guangwaixiaoyuanhezi/actions/workflows/build-unsigned-ipa.yml)
[![Release](https://img.shields.io/github/v/release/1206550948/guangwaixiaoyuanhezi)](https://github.com/1206550948/guangwaixiaoyuanhezi/releases)
[![License](https://img.shields.io/github/license/1206550948/guangwaixiaoyuanhezi)](LICENSE)

> ⚠️ 本项目是个人非官方客户端，与广西外国语学院官方无关。成绩 / 课表接口沿用旧版 H5 已验证的教务协议，具体以学校系统为准。

## 功能

| 页面 | 内容 |
| --- | --- |
| 首页 | 动态问候、当前周、下一节 / 正在上的课与倒计时、天气卡、最近一条备忘录、下一场考试、提醒角标、校园通知（调课重点标记） |
| 课表 | 秋季 / 春季学期切换、本周 / 前后周；周一至周日整周一页网格，课程块按节次排布并点开详情，考试按日期与时间排进对应格子；「考试安排」列表保留；下拉同步 |
| 学习 | 成绩摘要与完整成绩面板（学期筛选、加权平均 / 已获学分）、备忘录增删改 / 完成 / 恢复 / 到期提醒、《新生代英语（第二版）》基础教程 1 / 2 单词练习（可按书本、单元选择，英译中 / 中译英，按天统计） |
| 校园 | 空港校区离线地图（置顶）、拼多多 / 淘宝取件身份码深链、热水洗澡（原生趣智蓝牙水表，扫描后按蓝牙名称手动配对，二维码设备码可选）、按课表估算的今日空档、提醒中心、教务 / 官网快捷入口 |
| 我的 | 可点击登录的资料卡、四套配色（极光 / 晚霞 / 海盐 / 青柠）、浅色 / 深色 / 跟随系统、触感开关、通知权限与开关、每日晨间简报（时间可选，附一言鼓励语）与第一节课提前 30 分钟提醒、教务登录状态、秋季 / 春季学期切换、同步、退出并清除教务缓存、学期第 1 周周一日期 |

### 实现要点

- **教务原生直连**：`URLSession` 走统一认证 `sso.gxufl.edu.cn`（图形验证码 → MD5 登录 → 确认授权），落回 `jwxt.gxufl.com` 会话；课表 / 考试 / 成绩分别对应 `POST /kbcx/xskbcx_cxXsgrkb.html?gnmkdm=N2151`、`POST /kwgl/kscx_cxXsksxxIndex.html?doType=query`、`POST /cjcx/cjcx_cxXsgrcj.html?doType=query&gnmkdm=N305005`。
- **成绩口径**：加权平均只统计百分制成绩，等级制成绩照常显示但不计入；已获学分按未挂科课程累计；挂科 / 缺考标红。请求参数 `queryModel.sortName` 必须为**单个空格**；解析兼容 `{items:[…]}`、顶层数组与 `data` 包装。
- **课表周次**：2026 秋季第 1 周周一锚定为 `2026-08-31`（旧版误存的 `2026-09-07` 一次性迁移）；周次从归一化后的周一计算，手动改日期自动落到所在周周一。
- **热水洗澡**：`CoreBluetooth` 只扫描 `KLCXKJ` 广播，连接 `FF00/FF01/FF02`。登录后扫描附近水表，列表直接显示蓝牙广播名称（如 `KLCXKJ-328`），点选「配对」后用只读 `0x23` 读出 6 字节设备码，再向趣智云端核对设备名称与位置（如「某宿舍 328」）；二维码 / 12 位设备码折叠为可选的备用方式。开阀走「查空闲 → 云端预扣单 `downData` → BLE `0x21`」，关阀 `0x22` 后 `0x85` 采集 → 云端算费 → AES-128-ECB 解密 `clData` → `0x86` 写回结算；超时只重查状态、不盲目重发，明确拒绝自动回滚预扣，结算失败保留「已关阀、待补结算」。
- **每日晨间通知**：`NotificationScheduler` 用本机 `UNCalendarNotificationTrigger` 预排未来 7 天通知——每天设定时间（默认 07:00）推送天气 + 当天课程，**有课没课都附一句鼓励语**；没课的日子则推送天气 + 鼓励语；调课当天的简报会追加从学校通知里摘抄的「调课提醒」；每天第一节课前 30 分钟单独推送课程、时间、教室与当天课程数。鼓励语由 `QuoteService` 从「一言」Hitokoto 公开 API（`v1.hitokoto.cn`，文学 / 诗词 / 哲学 / 原创分类）在线抓取，按日期缓存未来 7 天、互不重复，排通知前自动补抓；离线或抓取失败时回退内置 120 条文案按日期轮换。课表、天气（Open-Meteo 7 天逐日预报）或设置变化后自动重排。
- **天气**：Open-Meteo，无需 API Key。
- **校园通知**：`NoticeService` 抓取 `https://jwc.gxufl.edu.cn/node/tzgg` 列表与详情，正文为 PDF 附件时用 `PDFKit` 提取文字；调课 / 停课 / 补课 / 课程调整类通知标记为重点，并摘抄涉及日期，在当天晨间简报中推送。
- **尚未迁入**：宿舍电费查询。没有做假按钮。

## 目录结构

```text
.
├─ project.yml                  # XcodeGen 工程定义（iOS 26.0 / arm64 iPhone）
├─ GXUFLCampusBox/              # 原生 App 源码（36 个 Swift 文件）
│  ├─ App/                      # 入口、AppModel、主题、根视图、通用玻璃组件
│  ├─ Features/                 # Home / Schedule / Study / Campus / Settings / Sheets
│  ├─ Services/                 # 教务 SSO、天气、通知、外链、热水 BLE 与趣智云
│  ├─ Assets.xcassets/          # 应用图标、离线校园地图、启动底色
│  ├─ Info.plist
│  └─ PrivacyInfo.xcprivacy
├─ scripts/                     # 图标生成与静态校验脚本
├─ design-preview/              # 静态设计稿源（HTML）与截图 / 合成脚本
├─ docs/                        # 设计说明、数据使用与字段说明
├─ .github/workflows/           # GitHub Actions：云端构建无签名 IPA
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

### 云端打包无签名 IPA（没有 Mac 也能用）

推送到 `main` 或手动触发 Actions → **build-native-unsigned-ipa**：在 `macos-26-intel` runner 上用 Xcode 26 归档 arm64 设备版，产物在运行页底部 Artifacts（`gxufl-campus-box-native-unsigned-ipa`，保留 30 天）。

推送 `v*` 标签会自动创建 Release 并附上 `GXUFLCampusBox-native-unsigned.ipa`：

```bash
git tag -a v1.1.0 -m "v1.1.0"
git push origin v1.1.0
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
- 网络请求只直连学校系统、统一认证、Open-Meteo、一言（Hitokoto）与趣智校园云；热水设备控制通过本机 BLE 直连水表；
- 身份码入口只做跳转，不读取或保存取件信息。

## 许可

[MIT](LICENSE) © 2026 1206550948

本项目仅供个人学习与校园生活便利使用。使用本软件访问学校系统时请遵守学校相关管理规定；因使用本软件产生的任何后果由使用者自行承担。
