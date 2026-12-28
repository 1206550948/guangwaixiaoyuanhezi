# 广外校园盒子 · Android 原生版（2.1.0）

纯 Java 重写的 Android 客户端，与 iOS 原生液态玻璃版 2.1.0 功能对齐、数据同源。**不依赖 Gradle / AndroidX / 任何第三方库**：界面全部由系统控件与自定义 View 绘制，网络层只用 `java.net`，所以包体只有 400 多 KB，且没有 `.so` 原生库 —— 一个 APK 通吃 ARMv7（32 位）、ARM64、x86 的老新机型。

## 兼容性

| 项 | 值 |
| --- | --- |
| 包名 | `com.nuownqyyy688.campusbox`（与旧版 1.0.1 相同，可直接覆盖升级） |
| 版本 | 2.1.0（versionCode 5） |
| 最低系统 | Android 5.0（API 21）—— 覆盖小米 / 红米、vivo、OPPO、三星、荣耀等仍在用的旧机型 |
| targetSdk | 34 |
| 架构 | 纯 Java + 系统 WebView 以外的原生控件，无 `.so`，全 ABI 通用 |
| 签名 | 与旧版相同的本地自签名证书（SHA-256 `145baa42…b78a37`，`gxufl-campus-box-release.keystore`，别名 `gxufl-campus-box`，密码 `gxufl-campus-2026`） |
| 权限 | 网络、网络状态、通知（Android 13+ 运行时申请）、开机重排闹钟、精确闹钟（`SCHEDULE_EXACT_ALARM` + Android 13+ 自动授予的 `USE_EXACT_ALARM`）、震动；不申请定位 / 蓝牙 / 存储 |

针对旧机型的处理：

- 不使用 `java.time`、`String.join`、`Map.of` 等 API 26+ 才有的方法；日期全部走 `java.util.Calendar`（Asia/Shanghai）。
- 背景是静态渐变 + 三团径向柔光，一次性绘制；没有实时模糊、没有 Lottie、没有 WebView。
- 通知用 `AlarmManager` 本机排程（Android 6+ `setExactAndAllowWhileIdle`，Android 12+ 若无精确闹钟权限自动退回 `setAndAllowWhileIdle`），不依赖 FCM / 国内推送通道。
- 图标提供 `mipmap-anydpi-v26` 自适应图标 + 五档密度 PNG，Android 5/6 机型也有图标。
- `targetSdk 34` 下第三方应用无需 `QUERY_ALL_PACKAGES`：通过 `<queries>` 声明 `pinduoduo://`、`taobao://` 两个 scheme 来判断是否安装。

小米澎湃 OS / 红米机型适配：

- **小米澎湃 OS（HyperOS 1 / 2 / 3，对应 Android 14 / 15 / 16）与红米 K 系列（含 K100 Pro：Android 16 + HyperOS 3、X 轴线性马达）**：APK 纯 Java、无 `.so` 原生库，不受 Android 16 的 16KB 页大小限制；`targetSdk 34` 不触发 Android 15+ 的强制 edge-to-edge；安装即可用。
- **触感反馈**：Android 12+ 走 `VibratorManager` 默认振动器，X 轴线性马达机型走低振幅短脉冲（有振幅控制时 12–28ms），老机型回退 `Vibrator`；遵循澎湃「设置 → 声音与触感 / 触感反馈」总开关与本应用「我的 → 触感反馈」开关。
- **通知提醒**：Android 13+ 首次打开通知开关时走系统运行时权限弹窗；澎湃的「通知管理」里可单独关闭渠道，若关闭则晨间简报与上课提醒不会弹出。
- **省电策略**：已声明 `USE_EXACT_ALARM`（Android 13+ 自动授予）与 `SCHEDULE_EXACT_ALARM`，晨间简报 / 上课提醒优先用 `setExactAndAllowWhileIdle`，被系统收回精确闹钟权限时自动退回 `setAndAllowWhileIdle`（可能晚几分钟）；如仍不准时，在「应用信息 → 省电策略」选「无限制」并允许自启动。

华为机型说明：

- **HarmonyOS 4.x 及更早 / EMUI（仍带 AOSP 兼容层，可安装 APK）**：本 APK 纯 Java、不依赖 Google Play 服务 / GMS / FCM，可直接安装；通知走系统 `NotificationManager` + `AlarmManager` 本机排程。EMUI / 鸿蒙的「应用启动管理」会限制后台，需把本应用设为「手动管理」并允许自启动，晚点提醒才稳定。
- **HarmonyOS NEXT（HarmonyOS 5 / 6 / 7 纯血鸿蒙）**：系统已移除 AOSP 与 Android 运行时，**不能直接安装任何 APK**，只能运行鸿蒙原生 `.hap`。本项目目前没有鸿蒙原生版；只能在华为应用市场安装「卓易通」容器后尝试运行本 APK，兼容性与后台通知（晨间简报 / 上课提醒）不保证。

## 功能（与 iOS 2.1.0 对齐）

- **首页**：动态问候、当前周与学期、正在上课 / 下一节课倒计时、今日课表、天气（Open-Meteo，点击看未来 7 天）、下一场考试、校园通知（调课类以红色「重点」标记）。
- **课表**：秋季 / 春季学期切换、周次切换（回到本周）、周一至周日整周一页网格（默认 12 节，按课表自动扩展），课程块按节次排布并可点开详情，**考试按日期与时间直接排进对应格子**（红色「考试」块）；「考试安排」列表保留。
- **学习**：《新生代英语（第二版）》基础教程 1 / 2 单词练习（每册 8 个单元共 538 词，来自配套课件 Words & Expressions），可选书本 / 单元、英译中 / 中译英，检查答案并展示例句与译文、按天统计；成绩单摘要与完整列表（加权平均、已获学分、挂科标红）。
- **校园**：空港校区离线地图（点击放大、双指缩放）、拼多多 / 淘宝取件身份码（深链优先，未安装回退官方 H5）、热水洗澡入口说明（Android 版不含 BLE 水表控制，见下）、**宿舍电费查询**（统一缴费中心，可按房间号搜索，也可点「选择电表」按校区 → 楼栋 / 园区 → 房间逐级点选，读取实时余额）、今日空档、常用入口。
- **我的**：可点击登录的资料卡、秋季 / 春季学期切换与第 1 周周一日期调整、同步课表 / 刷新成绩 / 退出登录、系统通知总开关、每日晨间简报（时间可选 + 一言鼓励语）、第一节课提前 30 分钟提醒、八套配色（极光 / 晚霞 / 海盐 / 青柠 + 蝴蝶结 / 小狗 / 蜜桃 / 星夜主题，4 列两行色板）、字体颜色（默认 / 墨黑 / 深灰 / 藏蓝 / 咖啡 / 莓紫 / 主题色）、界面透明度（30%–100% 滑杆，调低后卡片更实、背景光斑与图案变淡）、触感反馈开关（点击 / 切换 / 确认时轻震，Android 12+ 用 `VibratorManager`，旧机型回退 `Vibrator`，遵循系统触感开关）、版本与关于。
- **通知**：`AlarmManager` 预排未来 7 天——每天设定时间推送天气 + 当天课程 + 一句鼓励语（有课没课都附），**调课当天追加从学校通知里摘抄的「调课提醒」**；第一节课前 30 分钟推送课程、时间、教室。鼓励语在线抓「一言」并缓存，离线回退内置 120 条。重启手机后由 `BootReceiver` 自动重排。
- **宿舍电费**：用登录教务的学号与密码向统一缴费中心 `https://ipayapi.gxufl.com/api` 换取 JWT（只存在内存），拉取约 7400 个电表并保留层级（校区 → 楼栋 / 园区 → 房间 → 电表），既能按房间号搜索，也能在「请选择电表」弹窗里逐级点选（每级可输入关键词筛选，如 328）；`balanceV2` 读实时余额；只读，不调用任何充值 / 下单接口。退出登录或登录过期后需重新登录教务才能再次查询（密码不落盘）。
- **与 iOS 版的差异**：不含趣智蓝牙水表（BLE）开关水与电费/热水充值等写操作；不含 iOS 专属的深色模式与校园桌面小组件；地图为静态离线图查看（无定位、无导航）。

## 目录

```text
android/
├─ AndroidManifest.xml
├─ build_apk.py                 # 构建 + 对齐 + 签名脚本（aapt2 / javac / d8 / zipalign / apksigner）
├─ gxufl-campus-box-release.keystore
├─ assets/                      # words.json（538 词）、quotes.json（120 条）、campus_map.png
├─ res/                         # 图标（自适应 + 五档 PNG）、通知小图标、主题色
├─ src/com/nuownqyyy688/campusbox/
│  ├─ core/                     # 纯 Java，可在桌面 JVM 上直接单测
│  │  ├─ Json / Dates / Models / Planner / DailyQuotes / WordData
│  │  ├─ WebClient / ApiException
│  │  ├─ CampusClient           # 统一认证 SSO 登录 + 教务课表 / 考试 / 成绩
│  │  ├─ NoticeClient + PdfText # 教育教学事务部通知 + 纯 Java PDF 文本抽取 + 调课摘抄
│  │  ├─ ElectricityClient      # 统一缴费中心电费查询
│  │  └─ PublicApis             # Open-Meteo 天气 + 一言鼓励语
│  ├─ MainActivity / AppState / Notifier / ReminderReceiver / BootReceiver
│  ├─ HomePage / SchedulePage / StudyPage / CampusPage / SettingsPage
│  └─ ScheduleGridView / SegmentedView / ZoomImageView / BackdropView / Dialogs / Theme / Ui
├─ tests/CoreTests.java         # 离线 / 在线自测
└─ tools/make_android_icons.py  # 由极简「合」几何图形生成各密度图标
```

## 构建

需要 JDK 8+ 与 Android SDK（build-tools + 任一 platforms/android-XX）：

```bash
export JAVA_HOME=/path/to/jdk17
export ANDROID_HOME=/path/to/android-sdk
python3 android/build_apk.py
# 输出：dist/GXUFLCampusBox-android-v2.1.0.apk
```

> Windows 上 `aapt2.exe` 打不开含中文的目录路径：请把仓库放到纯英文路径，或在 `android` 目录上做一次 ASCII 联接（例如 `mklink /J C:\build\aw <仓库>\android`）后从联接路径运行脚本。GitHub Actions（Linux）没有这个问题。

CI：`.github/workflows/build-android-apk.yml` 会在 `ubuntu-latest` 上用 `python3 android/build_apk.py` 构建、校验并上传 APK 产物；推送 `v*` 标签时自动附加到同一个 GitHub Release。

## 测试

核心层不依赖 Android，可直接在桌面 JVM 运行：

```bash
# 1) 编译核心 + 测试
javac -encoding UTF-8 -source 8 -target 8 -d .build/core-classes \
  $(find android/src/com/nuownqyyy688/campusbox/core android/tests -name '*.java')

# 2) 离线测试：JSON / 日期 / 课表计算 / 通知排程 / 调课摘抄 / PDF 文本抽取 / 词库与内置文案
java -cp .build/core-classes com.nuownqyyy688.campusbox.core.CoreTests offline \
  <通知 PDF> <教务部列表页 HTML> android/assets

# 3) 在线测试：天气、一言、学校通知（只读公开接口）
java -cp .build/core-classes com.nuownqyyy688.campusbox.core.CoreTests live

# 4) 教务登录 / 课表 / 考试 / 成绩（会向学校系统提交一次登录）
java -cp .build/core-classes com.nuownqyyy688.campusbox.core.CoreTests captcha captcha.png cookies.txt
java -cp .build/core-classes com.nuownqyyy688.campusbox.core.CoreTests login <学号> <密码> <验证码> cookies.txt

# 5) 宿舍电费（登录缴费中心、拉电表树、验证层级筛选、按房间号搜索、读实时余额）
java -cp .build/core-classes com.nuownqyyy688.campusbox.core.CoreTests power <学号> <密码> 1号宿舍楼101
```

## 隐私边界

- 学号与密码只用于当次登录请求：教务 SSO 的密码以 MD5 提交，缴费中心以 HTTPS 明文表单提交（与学校网页版一致），**不写入任何存储或日志**；电费查询所需的学号密码只保留在进程内存，退出登录、登录过期或杀进程即失效。
- 草稿/缓存只落在本机 `SharedPreferences`：课表、考试、成绩、天气、学校通知、鼓励语、词库选择、单词统计、主题、字体颜色、界面透明度、学期与通知设置、上次查询的电费房间号。
- 不收集设备信息、无统计与广告 SDK；网络请求只直连学校系统、统一认证、缴费中心、Open-Meteo 与一言。
- 只读原则：不调用选课、退课、评教、缴费、充值等写接口。
