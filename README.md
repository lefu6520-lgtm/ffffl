# 强提醒 (StrongReminder)

一个 iOS 强提醒应用：在静音/勿扰模式下也能响铃振动，支持自定义铃声。

## 核心特性

- 本地提醒（一次/每天/每周）
- **强提醒模式**：通过 CallKit 伪来电 + VoIP 推送，在静音/勿扰下也能响
- 自定义铃声：内置 + 用户导入 `.caf / .aiff / .wav`
- SwiftUI 实现，iOS 16+

## 目录结构

```
StrongReminder/
├── App/                    应用入口
├── Models/                 数据模型
├── Features/
│   ├── ReminderList/       列表页
│   └── ReminderEdit/       编辑页 + 铃声选择
├── Services/
│   ├── ReminderStore        本地 JSON 存储
│   ├── ReminderScheduler    UNUserNotificationCenter 调度
│   ├── CallKitService       伪来电（强提醒核心）
│   ├── PushKitService       VoIP 推送接收
│   └── SoundManager         铃声管理
├── Resources/Sounds/       铃声素材目录
├── Info.plist
└── StrongReminder.entitlements
```

## 在 Xcode 中打开

由于沙箱不生成 `.xcodeproj`，请在本地这样做：

1. 在 Xcode 新建工程：`iOS` → `App` → Interface: **SwiftUI**，Language: **Swift**，Bundle ID 自定义（例如 `com.yourname.strongreminder`）。
2. 把本仓库 `StrongReminder/` 下的文件全部拖进 Xcode 工程，选择 "Copy items if needed"。
3. 用本仓库的 `Info.plist` 和 `StrongReminder.entitlements` 替换 Xcode 默认生成的同名文件（或把其中的 key 合并过去）。
4. 配置 Signing & Capabilities：
   - **Background Modes**：勾选 `Voice over IP`、`Remote notifications`、`Audio`
   - **Push Notifications**：开启
   - **Critical Alerts**：需向 Apple 邮件申请特殊 entitlement，见[官方说明](https://developer.apple.com/contact/request/notifications-critical-alerts-entitlement/)
5. 连真机运行（VoIP/CallKit 无法在模拟器完整测试）。

## 强提醒的实现路径

```
到点触发
  ├─ 前台/活跃：ReminderScheduler 本地通知（Time Sensitive / Critical）
  └─ 被杀死 ：服务器发 VoIP Push → PushKitService 收到
               → CallKitService.reportIncomingReminder 弹出"来电"
               → 静音/勿扰也会响铃振动
```

> **重要**：iOS 13+ 强制规定，VoIP 推送必须立即调用 `CXProvider.reportNewIncomingCall`，否则系统会终止 App 并可能取消 VoIP 证书。

## 自定义铃声

- **内置**：把 `.caf` 文件放到 `StrongReminder/Resources/Sounds/` 并加入 Xcode target。
- **用户导入**：编辑提醒 → 铃声 → "从文件导入"，文件会被复制到 `Library/Sounds/`。
- **限制**：单文件 ≤ 30 秒；格式 `.caf / .aiff / .wav`。推荐用 `afconvert` 转 CAF：
  ```bash
  afconvert input.wav output.caf -d ima4 -f caff -v
  ```

## 服务端（下一步）

强提醒需要一个简单后端，建议实现：
- 用户设备注册：上传 VoIP token
- 定时任务：到点向 APNs VoIP 网关发送 push
- Payload 示例：
  ```json
  { "reminderId": "UUID", "title": "吃药时间", "ringtone": "bell.caf" }
  ```

可选技术栈：Node.js (`@parse/node-apn`) 或 Go (`sideshow/apns2`)。

## 审核注意

- 中国区 App Store 用 CallKit 做非通话用途基本可过。
- 美区审核更严，建议同时申请 Critical Alert 作为备选方案。
- App 描述里要明确告知用户"强提醒以来电形式呈现"，避免误导性描述。

## License

MIT
