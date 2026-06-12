# SMS Forward — 短信转发

基于 Flutter 的 Android 短信转发工具。在 Android 手机上监听短信，匹配关键字后通过 [Bark](https://github.com/Finb/Bark) 推送到 iPhone，实现跨平台短信通知。

## 功能

- **短信监听** — Android 后台实时监听来电短信（需 `RECEIVE_SMS` 权限）
- **关键字匹配** — 支持自定义多个关键字，大小写不敏感模糊匹配
- **Bark 推送** — 匹配成功后通过 Bark API 推送到 iPhone，内置重试机制（2 次重试，3 秒间隔）
- **推送历史** — 完整记录每次转发的时间、发送方、内容、状态（成功/失败）
- **手动测试** — 内置测试页面，可模拟短信并手动推送验证连通性
- **关键字管理** — 支持添加、编辑、删除、启用/禁用关键字

## 页面

| 页面 | 说明 |
|------|------|
| 首页 | 监控开关、Bark 配置（服务器地址 & 推送 Key）、关键字管理入口 |
| 历史记录 | 推送日志列表，支持清空 |
| 关键字管理 | 关键字列表 & 编辑页 |
| 测试页 | 模拟短信输入 & 手动推送测试 |

## 技术栈

| 类别 | 依赖 | 用途 |
|------|------|------|
| UI | [forui](https://github.com/forus-labs/forui) | 统一设计系统（卡片、按钮、导航等） |
| 状态管理 | flutter_riverpod | 响应式状态管理 |
| 本地存储 | hive + hive_flutter | 关键字 & 推送记录持久化 |
| 配置存储 | shared_preferences | Bark 配置 & 监控开关状态 |
| 网络 | dio | Bark API HTTP 请求 |
| 工具 | uuid | 关键字 & 记录唯一 ID 生成 |

## 项目结构

```
lib/
├── app.dart                     # App Shell & 主题配置
├── main.dart                    # 入口，Hive/Riverpod 初始化
├── models/
│   ├── app_settings.dart        # 设置数据模型
│   ├── keyword.dart             # 关键字数据模型
│   └── push_record.dart         # 推送记录数据模型
├── pages/
│   ├── home_page.dart           # 首页（监控开关 + Bark 配置）
│   ├── history_page.dart        # 推送历史
│   ├── keyword_list_page.dart   # 关键字列表
│   ├── keyword_edit_page.dart   # 关键字编辑
│   └── test_page.dart           # 测试页面
├── providers/                   # Riverpod 状态管理
├── services/
│   ├── bark_push_service.dart   # Bark 推送服务（含重试）
│   ├── sms_bridge_service.dart  # Android 原生 EventChannel 桥接
│   ├── sms_match_service.dart   # 关键字匹配逻辑
│   └── storage_service.dart     # Hive & SharedPreferences 封装
└── widgets/
    ├── bark_config_card.dart    # Bark 配置卡片组件
    ├── monitoring_switch_card.dart # 监控开关卡片组件
    └── push_record_tile.dart    # 推送记录列表项组件
```

## 工作流程

```
Android 收到短信
    ↓
SmsReceiver (BroadcastReceiver) 拦截
    ↓
EventChannel 发送到 Flutter 层
    ↓
SmsMatchService 关键字匹配
    ↓ 匹配成功
BarkPushService 推送到 Bark API
    ↓
结果写入 Hive 历史记录
```

## 平台说明

- **Android** — 完整功能支持，短信监听 + Bark 推送
- **iOS** — 仅作为 Bark 推送接收端；iOS 不支持后台短信监听，App 可构建但不包含短信拦截功能

## 快速开始

```bash
# 安装依赖
flutter pub get

# 运行（Android）
flutter run

# 构建 APK
flutter build apk
```

### 使用步骤

1. 在 Android 手机上安装并打开 App
2. 授予短信读取权限
3. 配置 Bark 服务器地址和推送 Key
4. 添加需要匹配的关键字
5. 开启监控开关
6. 当收到包含关键字的短信时，iPhone 上的 Bark 会自动推送通知

## License

MIT
