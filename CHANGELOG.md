# Changelog

本文件记录「广外校园盒子 · 原生液态玻璃版」的所有重要变更。
格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/)。

## [1.1.0] - 2026-12-28

界面与流畅度修复版本。

### Added

- 课表恢复整周一页网格：左侧节次与上课时间，周一至周日 7 列，课程块按起止节次占位、同课固定配色，点开看课程详情
- 课表页底部新增「考试安排」入口卡（显示考试场数与最近一场），与顶部「考试安排」分段一起留在课表页内

### Changed

- 校园页重新排版：空港校区离线地图置顶，依次为拼多多、淘宝取件身份码，再接热水洗澡、今日空档、提醒中心 / 今日单词、常用入口
- 取件入口文案统一为「取件身份码」（原「快递取件码」与实际打开的身份码不一致）
- 极光背景改为静态径向渐变，移除三块大半径实时模糊与常驻漂移动画
- 玻璃卡片不再叠加 `.interactive()` 手势，按压反馈统一由 `PressableStyle` 提供；Tab 切换取消整页重建与过渡动画

### Fixed

- 修复点热水洗澡右侧偶尔打开离线地图：地图卡改用固定高度布局与显式圆角点击区域，不再用 `GeometryReader` 撑开按钮命中范围
- 修复拼多多取件码按钮中间点不开：移除 `GlassEffectContainer` 对身份码按钮的包裹，按钮整卡使用显式 `contentShape`
- 修复滑动 / 切页掉帧：背景不再每帧重算整屏模糊，减少交互式玻璃与切页动画开销

## [1.0.0] - 2026-12-28

首个公开版本：SwiftUI 原生重写（iOS 26），源码直接入库，成品 IPA 只发布在 GitHub Releases。

### Added

- 原生 SwiftUI / iOS 26 应用骨架：`project.yml`（XcodeGen）+ 32 个 Swift 源文件，界面使用系统 Liquid Glass（`glassEffect`、`GlassEffectContainer`、`.glass` / `.glassProminent` 按钮）与 Taptic Engine 触感反馈
- 首页：动态问候、当前周、下一节 / 正在上的课与倒计时、天气卡、最近一条备忘录、下一场考试、提醒角标
- 课表：秋季 / 春季学期切换、本周 / 前后周、周一至周日；紧凑单日课程列表与课程详情；「考试安排」独立成栏
- 学习：成绩摘要与完整成绩面板（学期筛选、加权平均、已获学分）、备忘录增删改 / 完成 / 恢复 / 到期提醒、20 个内置四六级风格单词练习
- 校园：空港校区离线地图、热水洗澡（原生趣智蓝牙水表：`CoreBluetooth` 扫描 `KLCXKJ`、`FF00/FF01/FF02`、开阀 / 关阀 / 采集 / 结算、云端预扣与回滚）、拼多多 / 淘宝取件身份码深链、按课表估算的今日空档、提醒中心、教务 / 官网快捷入口
- 我的：四套配色（极光 / 晚霞 / 海盐 / 青柠）、浅色 / 深色 / 跟随系统、触感开关、系统通知权限与开关、教务登录状态、同步、退出并清除教务缓存、学期第 1 周周一日期
- 教务原生直连：统一认证（`sso.gxufl.edu.cn`，图形验证码 + MD5 登录 + 确认授权），课表 / 考试 / 成绩接口（`jwxt.gxufl.com`）
- 天气：Open-Meteo，无需 API Key
- 隐私清单 `PrivacyInfo.xcprivacy`（声明无跟踪，UserDefaults 原因 `CA92.1`）
- GitHub Actions 工作流 `build-native-unsigned-ipa`：`macos-26-intel` + Xcode 26 构建无签名 IPA，上传 Artifact，推送 `v*` 标签自动发布 Release
- 脚本：`scripts/make_icon.py`（生成 1024 应用图标）、`scripts/validate_project.py`（静态校验）、`design-preview/`（静态设计稿源与截图 / 合成脚本）
- 文档：`docs/设计说明.md`、`docs/数据使用与字段说明.md`、`CHANGELOG.md`、`LICENSE`（MIT）

### Changed

- 2026 秋季第 1 周周一锚定为 2026-08-31（旧版误存 2026-09-07，旧值一次性迁移，其他手动日期保留）
- 课程行精简为起止时间、课程名与一行「地点 · 节次」；考试独立成栏，不占课程列表，也不要求先选中某一天
- 仓库改为源码直接入库（不再打包成 zip 提交），成品 IPA 只发布在 GitHub Releases
- 设计稿 PNG 与校验日志移出源码树（设计稿可由 `design-preview` 脚本重新生成，已加入 `.gitignore`）

### Fixed

- 成绩请求 `queryModel.sortName` 恢复为旧版 H5 已验证的单个空格（不再写成 `+`）
- 成绩解析兼容 `{items:[…]}`、顶层成绩数组与 `data` 包装，避免 HTTP 200 的非对象 JSON 被误报为「成绩返回格式异常」
- 课表周次从归一化后的周一计算，设置中修改日期自动落到所在周周一

[1.1.0]: https://github.com/1206550948/guangwaixiaoyuanhezi/releases/tag/v1.1.0
[1.0.0]: https://github.com/1206550948/guangwaixiaoyuanhezi/releases/tag/v1.0.0
