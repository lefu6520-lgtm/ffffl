# StrongReminder — 设计与交接说明

本文档面向接手实现的工程师（如 OpenClaw），说明当前代码骨架、UI 设计语言与待完成清单。

## 一、项目现状

### 已完成（可直接上 Xcode）

```
StrongReminder/
├── App/StrongReminderApp.swift         入口 + 权限请求 + 全局服务装配
├── DesignSystem/
│   ├── Theme.swift                     设计 tokens（颜色/间距/圆角/字体）
│   └── Components.swift                通用组件（Card / IconBadge / Chip 等）
├── Models/Reminder.swift               数据模型（Codable）
├── Features/
│   ├── Root/RootTabView.swift          顶层 TabView（提醒 / 钱包）
│   ├── ReminderList/ReminderListView   列表（Hero + 卡片）
│   ├── ReminderEdit/
│   │   ├── ReminderEditView            编辑表单
│   │   └── SoundPickerView             铃声选择 + 预览 + 导入
│   └── Wallet/WalletWatchView          钱包监控（占位 UI）
├── Services/
│   ├── ReminderStore                   本地 JSON 持久化（可替换 SwiftData）
│   ├── ReminderScheduler               UNUserNotificationCenter 本地调度
│   ├── CallKitService                  伪来电（强提醒核心）
│   ├── PushKitService                  VoIP 推送接收
│   └── SoundManager                    铃声管理 + 用户导入
├── Resources/Sounds/                   铃声素材目录（放 .caf）
├── Info.plist                          已配置 VoIP / Remote Notifications / Audio
└── StrongReminder.entitlements         VoIP + Critical Alert
```

### 待完成（需要实现）

- [ ] 生成 `.xcodeproj`（推荐 XcodeGen 或 Tuist）
- [ ] CallKit 接听回调 → 深链到提醒详情页
- [ ] 贪睡（Snooze）逻辑
- [ ] 后端服务：VoIP 推送网关 + 钱包链上扫描任务
- [ ] 钱包监控页的真实功能（地址管理、规则引擎、动态流）
- [ ] Critical Alert 的 entitlement 申请（需向 Apple 邮件申请）

---

## 二、设计系统

### 配色

| Token | Hex | 用途 |
|---|---|---|
| `accent` | `#FF4E45` | 强提醒红，主 CTA、强提醒标识 |
| `accentSoft` | `#FFE4E2` | 强提醒相关背景/底色 |
| `wallet` | `#4C6EF5` | 钱包/金融场景辅色 |
| `walletSoft` | `#E7EDFF` | 钱包相关背景 |
| `success` | `#2FB673` | 正向状态 |
| `warning` | `#F5A524` | 警告/关注 |
| `canvas` | `systemGroupedBackground` | 页面底色 |
| `surface` | `secondarySystemGroupedBackground` | 卡片填充 |

所有颜色都来自 `Theme.Colors`，**不要**在视图里直接写色值。

### 度量

| Token | 值 |
|---|---|
| `cardRadius` | 16 |
| `controlRadius` | 12 |
| `hPadding` | 16 |
| `vSpacing` | 12 |
| `iconBadgeSize` | 36 |

### 字体

使用 `Font.system(..., design: .rounded)` 作为主基调，配合 SF Pro。卡片标题用 `headline + rounded + semibold`，大数字用 `largeTitle + rounded + bold`。

### 组件

- **Card**：通用容器，圆角 16，`surface` 背景，`hPadding` 内边距
- **IconBadge**：圆角矩形色块 + SF Symbol，用于列表左侧
- **Chip**：胶囊徽章，带色底，用于状态标签（"强提醒" / "已暂停" / "Beta"）
- **SectionHeader**：标题 + 可选副标题
- **EmptyPlaceholder**：空状态占位，支持 CTA 按钮
- **PrimaryButtonStyle**：主按钮样式（accent 色底 + 白字 + 圆角 12）

---

## 三、页面视觉

### Tab 1 — 提醒

```
┌───────────────────────────────────┐
│  强提醒                   ⊕       │  导航栏 + 加号按钮
├───────────────────────────────────┤
│  ┌─────────────────────────────┐  │
│  │ 📞  3 条提醒                 │  │  Hero 卡片
│  │     其中 1 条强提醒已启用    │  │
│  └─────────────────────────────┘  │
│                                   │
│  ┌─────────────────────────────┐  │
│  │ 📞 吃药时间          08:00 › │  │  提醒卡片
│  │    每天 · [强提醒]           │  │
│  └─────────────────────────────┘  │
│  ┌─────────────────────────────┐  │
│  │ 🔔 会议提醒          14:30 › │  │
│  │    明日 · [已暂停]           │  │
│  └─────────────────────────────┘  │
└───────────────────────────────────┘
  提醒  💳 钱包
```

空状态：`EmptyPlaceholder` + "添加提醒" 主按钮。

### Tab 2 — 钱包

```
┌───────────────────────────────────┐
│  钱包                             │
├───────────────────────────────────┤
│  ┌─────────────────────────────┐  │
│  │ 💳 钱包监控           [Beta] │  │  Hero
│  │    功能开发中                │  │
│  │    关注钱包地址...           │  │
│  └─────────────────────────────┘  │
│                                   │
│  监控                              │
│  关注任意钱包，异常买入时...       │
│  ┌─────────────────────────────┐  │
│  │ ⭐ 关注的钱包          0   › │  │
│  │    添加并管理...             │  │
│  └─────────────────────────────┘  │
│  ┌─────────────────────────────┐  │
│  │ ⚠️ 异常买入提醒     未配置 › │  │
│  │    阈值、新币、链路...       │  │
│  └─────────────────────────────┘  │
│                                   │
│  最近动态                          │
│  ┌─────────────────────────────┐  │
│  │       📉 暂无动态            │  │
│  └─────────────────────────────┘  │
└───────────────────────────────────┘
```

### 编辑页

分节表单：内容 / 时间 / 铃声 / 强度（带说明） / 启用 / 删除。Toggle 左侧配 `IconBadge` 增强语义。

### 铃声选择页

三段：系统默认 / 内置 / 自定义（支持 `fileImporter` 导入，选中即预览）。

---

## 四、关键交互规范

| 场景 | 视觉反馈 |
|---|---|
| 强提醒开关打开 | footer 文案变成操作说明 |
| 提醒处于强提醒状态 | 卡片左侧图标用 `accent` 红 + `phone.fill` |
| 提醒被暂停 | 显示灰色 "已暂停" Chip |
| 按钮按下 | 缩放 0.98 + 透明度 0.85（见 `PrimaryButtonStyle`） |
| 空状态 | Icon 徽章（64pt） + 标题 + 说明 + 可选 CTA |

---

## 五、接入建议

1. **Xcode 工程生成**：推荐加入 `project.yml`（XcodeGen），配置：
   - Bundle ID：`com.yourname.strongreminder`
   - Capabilities：Push Notifications、Background Modes (VoIP/Remote/Audio)、Critical Alerts
   - Deployment Target：iOS 16.0+

2. **真机测试**：CallKit / PushKit 无法在模拟器完整验证，必须真机。

3. **持久化**：当前用 JSON，建议替换为 SwiftData（iOS 17+）或 Core Data，`ReminderStore` 的接口保持不变即可平滑迁移。

4. **钱包模块**：建议先接 Etherscan/Solscan 等公共 API 做 MVP，之后再上自建节点或第三方（Alchemy / QuickNode / Bitquery）。

5. **后端**：建议 Node.js（`@parse/node-apn` 发 VoIP）或 Go（`sideshow/apns2`）。需要的最小接口：
   - `POST /devices` 上传 VoIP token
   - `POST /reminders` 创建/更新服务端提醒
   - 定时任务触发 → APNs VoIP push → App 收到 → CallKit 伪来电

---

## 六、审核注意

- CallKit 用于非通话场景在**中国区**一般可过，**美区**审核严格。
- 申请 Critical Alert entitlement 作为备选：https://developer.apple.com/contact/request/notifications-critical-alerts-entitlement/
- App 描述需明示"以来电形式呈现"，避免被判为误导。
