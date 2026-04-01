# Just Todo 项目进度报告

> 更新时间：2026-04-01 20:00

---

## 项目概况

| 项目 | 内容 |
|------|------|
| 名称 | Just Todo |
| 定位 | 类 Microsoft To Do 的跨平台待办事项应用 |
| 技术栈 | Flutter + drift (SQLite) + Riverpod + go_router |
| 项目路径 | `G:\Develop\openclaw\workspace\projects\just-todo` |
| Flutter SDK | `G:\Develop\flutter\bin\flutter.bat`（需代理 `127.0.0.1:7890`） |
| 代码文件数 | 66 个 Dart 文件（lib 目录） |
| Git 提交数 | 28 次 |

---

## 已完成功能

### 数据层
- [x] 实体类：TaskList、Task、SubTask、Tag、RepeatRule
- [x] 数据库层：drift + 5 张表 + 5 个 DAO + build_runner 代码生成
- [x] Repository 层：3 个抽象接口 + 3 个本地实现
- [x] 预留字段：ownerId、organizationId（多用户/组织扩展）
- [x] Schema 版本 4，含迁移逻辑

### 状态管理
- [x] Riverpod Providers：database、task_list、task、tag、schedule
- [x] 全局选中任务状态：selectedTaskIdProvider

### UI 布局
- [x] 响应式三栏布局（AdaptiveScaffold）
  - 宽屏 ≥900px：侧边栏(280px) | 任务列表 | 详情面板(360px)
  - 中屏 600-900px：侧边栏 + 任务列表，详情用路由跳转
  - 窄屏 <600px：Drawer + 路由跳转（手机端）
- [x] 侧边栏：我的一天、重要、已完成、用户清单列表、设置
- [x] 清单管理：创建、编辑、删除、主题色选择、排序
- [x] 任务列表页：未完成/已完成分组显示
- [x] 任务详情面板（右侧）：标题编辑、日期选择、备注、子任务
- [x] 底部常驻输入框：直接输入回车添加任务（Microsoft To Do 风格）

### 核心视图
- [x] "我的一天"：聚合所有清单中 dueDate=今天的任务（动态视图）
- [x] "重要"：聚合所有清单中 priority=high 的未完成任务（动态视图）
- [x] "已完成"：聚合所有已完成的任务
- [x] 清单选择器：我的一天/重要页面添加任务时选择目标清单

### 主题与国际化
- [x] 浅色/深色/跟随系统主题
- [x] 8 种预设主题色
- [x] 中英文国际化（ARB 文件）

### 测试
- [x] 实体类测试：3 文件 14 用例
- [x] Repository 测试：2 文件 12 用例
- [x] Widget 测试：3 文件 8 用例
- [x] 集成测试：2 文件 4 用例
- [x] 共 48 个测试用例

### 质量保证
- [x] `flutter analyze` 0 error
- [x] `flutter build windows --debug` 编译通过
- [x] Windows 版本已验证可运行

---

## 已修复的 Bug

| 问题 | 原因 | 修复方案 |
|------|------|---------|
| 添加任务后黑屏 | Navigator.pop 用了外层 context，弹掉了路由栈 | 用 dialogContext 关闭对话框 |
| 侧边栏 tab 无响应 | onTap 是空函数 `{}` | 加上 context.go 路由跳转 |
| 任务详情页无法加载 | _loadTask() 方法为空 | 新增 taskByIdProvider + watchTaskById |
| flutter_quill 不兼容 | 版本 9.x API 变了 | 降级为简单 TextField |
| mockito 不兼容 | 与 analyzer 7.7.1 冲突 | 移除，后续用 mocktail 替代 |
| notification_service 参数缺失 | 缺少 uiLocalNotificationDateInterpretation | 补充参数 |
| DAO update 方法名冲突 | 与 drift 基类同名 | 重命名为 updateTask/updateTag 等 |

---

## 架构设计决策

### 数据模型（对齐 Microsoft To Do API）
- **"我的一天"和"重要"不是清单，是动态聚合视图**
- 任务始终归属于用户清单
- "我的一天" = 所有清单中 dueDate=今天的任务
- "重要" = 所有清单中 importance=high 的未完成任务
- 不创建隐藏的系统清单

### 数据库表结构

| 表 | 字段 |
|---|---|
| TaskLists | id, name, themeColor, backgroundImage, isHidden, sortOrder, ownerId, organizationId, createdAt, updatedAt |
| Tasks | id, listId, title, note, dueDate, reminderAt, repeatRule, priority, isCompleted, completedAt, sortOrder, ownerId, organizationId, createdAt, updatedAt |
| SubTasks | id, taskId, title, isCompleted, sortOrder |
| Tags | id, name, color, ownerId, organizationId |
| TaskTags | taskId, tagId |

---

## 当前目录结构

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/    (db_constants, system_lists)
│   ├── l10n/         (app_en.arb, app_zh.arb)
│   ├── router/       (app_router.dart)
│   ├── services/     (notification_service, repeat_task_service)
│   └── theme/        (app_theme, theme_colors, theme_provider)
├── data/
│   ├── database/     (app_database, DAOs)
│   └── repositories/ (接口 + local 实现)
├── domain/
│   ├── entities/     (TaskList, Task, SubTask, Tag, RepeatRule)
│   └── providers/    (Riverpod providers)
├── features/
│   ├── completed/    (CompletedPage)
│   ├── important/    (ImportantPage)
│   ├── lists/        (ListDrawer, ListDrawerItem, ListEditDialog)
│   ├── schedule/     (SchedulePage)
│   ├── search/       (SearchPage, SearchResultItem)
│   ├── settings/     (SettingsPage, ThemePicker)
│   └── tasks/        (TaskListPage, TaskListItem, TaskDetailPanel, SubTaskList, NoteEditor)
├── platform/         (PlatformService 抽象)
└── shared/
    ├── utils/        (date_utils, uuid_utils)
    └── widgets/      (AdaptiveScaffold, EmptyState, InlineAddTask, ConfirmDialog)
```

---

## 待完成 / 待改进

### 高优先
- [ ] 富文本备注（简单工具栏：加粗、列表、链接）
- [ ] 搜索功能完善（当前页面已创建，但功能基础）
- [ ] 任务完成/删除的动画效果
- [ ] 选中任务高亮效果（当前选中项视觉反馈）

### 中优先
- [ ] 重复任务逻辑（RepeatTaskService 已创建但未接入 UI）
- [ ] 通知功能（NotificationService 已创建但未完整接入）
- [ ] mocktail 替代 mockito
- [ ] 清单排序（拖拽）
- [ ] 子任务在详情面板中的编辑体验

### 低优先
- [ ] 多用户登录（ownerId 已预留）
- [ ] 组织/团队协作（organizationId 已预留）
- [ ] 数据同步（云端）
- [ ] 其他平台测试（Android、iOS、macOS、Web）
- [ ] 暗色主题图标适配

---

## 开发日志

| 时间 | 事件 |
|------|------|
| 03-31 00:16 | 项目初始化，flutter create |
| 03-31 00:29 | 补齐平台目录，flutter pub get |
| 03-31 00:35 | 初始化完成，git commit |
| 04-01 09:00 | 继续开发，执行任务 2-4 |
| 04-01 09:13 | 任务 2-4 完成（数据层） |
| 04-01 09:33 | 派两个子任务并行执行任务 5-10 |
| 04-01 09:39 | 任务 5-7 完成（Provider + 主题 + UI） |
| 04-01 09:43 | 任务 8-10 完成（UI + 设置） |
| 04-01 09:48 | 任务 11-14 完成（国际化 + 通知 + 测试） |
| 04-01 09:50 | 修复 analyze 的 16 个 error |
| 04-01 10:15 | analyze 通过，Windows 版编译运行成功 |
| 04-01 10:48 | 补充 48 个测试用例，全部通过 |
| 04-01 11:03 | 修复添加任务黑屏 bug（Navigator.pop context 错误） |
| 04-01 11:41 | 添加侧边栏 tab 导航（我的一天/重要/已完成/设置） |
| 04-01 12:01 | 底部内联添加任务（Microsoft To Do 风格） |
| 04-01 15:46 | 重构为动态聚合视图（移除系统清单） |
| 04-01 15:52 | 添加 ownerId/organizationId 预留字段 |
| 04-01 16:10 | 对齐 Microsoft To Do API 设计完成 |
| 04-01 18:50 | 底部输入框改为常驻（不再点按钮展开） |
| 04-01 19:55 | 三栏布局改造（右侧详情面板 + 手机端适配） |
| 04-01 19:58 | 备注编辑器简化（移除 flutter_quill 复杂工具栏） |
