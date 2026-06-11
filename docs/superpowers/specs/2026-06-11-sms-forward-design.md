# 短信转发 APP 设计文档

## 概述

开发一个 Flutter 跨平台移动 APP（Android + iOS），监控包含指定关键字的短信，触发 Bark 推送。Android 通过原生广播监听短信，iOS 通过 Shortcuts 自动化接收短信内容。

## 核心功能

1. **关键字管理**：用户自定义关键字列表，支持增删改查，每条可独立开关
2. **短信匹配**：任一关键字命中即触发（OR 逻辑），不区分大小写的子串匹配
3. **Bark 推送**：将原始短信全文推送到用户配置的 Bark 地址
4. **推送重试**：失败后自动重试 2 次，间隔 3 秒
5. **推送历史**：记录所有推送记录，显示状态（成功/失败/重试中）
6. **测试功能**：手动输入短信内容，测试匹配和推送是否正常
7. **监控开关**：一键暂停/恢复监控
8. **iOS 快捷指令生成**：一键导入完整的 Shortcuts 自动化流程

## 架构设计

### 整体架构

```
┌─────────────────────────────────────────────┐
│                  Flutter APP                 │
│                                             │
│  ┌───────────┐  ┌───────────┐  ┌─────────┐ │
│  │  配置页面  │  │  历史页面  │  │ 测试页面 │ │
│  └─────┬─────┘  └─────┬─────┘  └────┬────┘ │
│        │              │              │       │
│  ┌─────┴──────────────┴──────────────┴─────┐│
│  │              业务逻辑层                  ││
│  │  · 关键字管理  · 短信匹配  · Bark 推送   ││
│  │  · 推送历史    · 重试队列  · 监控开关    ││
│  └─────────────────┬───────────────────────┘│
│                    │                         │
│  ┌─────────────────┴───────────────────────┐│
│  │              平台桥接层                  ││
│  │  · Android: SMS BroadcastReceiver       ││
│  │  · iOS: SiriKit Intents 接收            ││
│  └─────────────────────────────────────────┘│
│                                             │
│  ┌─────────────────────────────────────────┐│
│  │              数据存储层                  ││
│  │  · SharedPreferences (配置)             ││
│  │  · Hive (历史记录)                      ││
│  └─────────────────────────────────────────┘│
└─────────────────────────────────────────────┘
```

### 技术栈

| 组件 | 选型 | 说明 |
|------|------|------|
| 状态管理 | Riverpod | 轻量、类型安全 |
| 配置存储 | SharedPreferences | 关键字、Bark URL、开关状态 |
| 历史存储 | Hive | 轻量 NoSQL，读写快 |
| HTTP 请求 | Dio | Bark 推送 + 自动重试 |
| Android 桥接 | MethodChannel + EventChannel | 短信广播监听 |
| iOS 桥接 | App Intents (iOS 16+) | Shortcuts 接收 |

## 数据模型

### Keyword

```dart
class Keyword {
  String id;        // UUID
  String name;      // 用户自定义名称，如"违停通知"
  String pattern;   // 匹配文本，如"违停"
  bool enabled;     // 单条开关
  DateTime createdAt;
}
```

### PushRecord

```dart
class PushRecord {
  String id;         // UUID
  String sender;     // 短信发送者
  String body;       // 短信内容
  String keyword;    // 命中的关键字
  PushStatus status; // success / failed / retrying
  DateTime pushedAt;
}

enum PushStatus { success, failed, retrying }
```

### AppSettings

```dart
class AppSettings {
  String barkHost;   // Bark 服务器地址，如 https://api.day.app
  String barkKey;    // Bark 推送 key
  bool monitoringEnabled; // 监控总开关
}
```

## 页面设计

### 底部 Tab 导航（3 个页面）

**Tab 1 - 首页（监控控制）：**
- 监控开关（大按钮卡片，显示当前状态和已启用关键字数量）
- Bark 推送地址配置
- 关键字列表入口（点击进入子页面管理关键字）
- iOS 快捷指令导入按钮（仅 iOS 显示）

**Tab 2 - 历史记录：**
- 推送记录列表，按时间倒序
- 每条显示：时间、发件人、短信内容摘要、命中关键字、推送状态
- 右上角"清空"按钮

**Tab 3 - 测试：**
- 文本输入框（模拟短信内容）
- "测试匹配"按钮：仅测试关键字匹配，不推送
- "测试推送"按钮：走完整流程（匹配 + 推送）
- 测试结果展示区域

**子页面 - 关键字管理：**
- 关键字列表，每条显示：名称、匹配文本、开关
- 右上角"+"添加按钮
- 点击条目进入编辑/删除

### Android 权限引导

首次启动检查短信权限：
- 未授权 → 展示说明页 → 跳转系统设置
- 已授权 → 启动监听

## 平台适配

### Android

- 注册 `SMS_RECEIVED` 广播接收器（Kotlin 原生代码）
- 通过 `EventChannel` 实时推送短信事件到 Dart 层
- 前台通知（Foreground Service）保活
- 监听 `BOOT_COMPLETED` 广播，开机自启
- 所需权限：`RECEIVE_SMS`、`READ_SMS`

### iOS

- 注册 `ForwardSMSIntent`（App Intents, iOS 16+），参数：`sender: String`、`body: String`
- 用户在 Shortcuts 自动化中选择"收到短信时"→ 调用此 Intent
- APP 内一键导入快捷指令（生成 .shortcut 文件或通过 URL Scheme 跳转 Shortcuts）
- 用户需手动关联"收到短信"触发器（iOS 安全限制）

## Bark 推送

**请求格式：**
```
GET {bark_host}/{bark_key}/{title}/{body}

title: "短信转发"
body:  原始短信全文
```

**重试策略：**
- 失败后重试 2 次，间隔 3 秒
- 全部失败标记为 failed 状态

## 错误处理

| 场景 | 处理方式 |
|------|---------|
| Bark 推送失败 | 自动重试 2 次，间隔 3s，全部失败标记为失败状态 |
| Bark URL 未配置 | 首页提示用户配置，阻止启动监控 |
| 关键字列表为空 | 允许启动但提示"未配置关键字，不会触发推送" |
| 短信权限被拒绝（Android） | 首页展示权限缺失提示，引导跳转设置 |
| 网络不可用 | 推送进入失败状态，不重试 |
| iOS Intent 参数为空 | 忽略，不触发匹配流程 |

## 测试策略

- 单元测试：关键字匹配逻辑、Bark 推送构造、重试逻辑
- Widget 测试：各页面核心交互
- 集成测试：完整流程（模拟短信→匹配→推送）
- 手动测试：APP 内测试页面验证端到端流程
