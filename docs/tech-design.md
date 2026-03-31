# 技术设计 — Just Todo

> 版本: 1.0 | 日期: 2026-03-31 | 关联 PRD: docs/prd.md | 状态: Approved

## 1. 概述

### 1.1 设计目标
基于 PRD 需求，设计一款跨平台待办事项应用的完整技术方案，覆盖鸿蒙/iOS/Android/Windows/macOS。

### 1.2 设计原则
- **一套代码多端运行**：Flutter 统一开发
- **数据层抽象**：Repository 模式，本地 SQLite 优先，预留后端切换
- **平台适配**：核心功能不依赖平台特有 API，平台特性通过抽象层按需启用
- **内网友好**：最小化第三方依赖，支持离线包管理

## 2. 系统架构

### 2.1 架构图

```
┌─────────────────────────────────┐
│         Flutter UI 层           │
│   (Material 3 + 自定义主题)      │
│   (自适应布局：手机/平板/桌面)    │
├─────────────────────────────────┤
│       状态管理层 (Riverpod)      │
├─────────────────────────────────┤
│     数据抽象层 (Repository)      │
├──────────────┬──────────────────┤
│ SQLite 本地   │  (Future: API)  │
│ (drift)       │                 │
└──────────────┴──────────────────┘
```

### 2.2 组件说明

| 组件 | 职责 | 技术选型 |
|------|------|---------|
| UI 层 | 页面渲染、用户交互、主题、国际化 | Flutter + Material 3 |
| 状态管理 | 应用状态、数据流 | Riverpod 2.x |
| 数据抽象层 | Repository 接口，屏蔽底层数据源 | Dart 抽象类 |
| 本地存储 | 数据持久化 | drift (SQLite ORM) |
| 富文本 | 任务备注富文本编辑 | flutter_quill |
| 路由 | 页面导航、深链接 | go_router |
| 通知 | 本地推送提醒 | flutter_local_notifications |
| 后台调度 | 重复任务、定时提醒 | workmanager |
| 国际化 | 多语言支持 | flutter_intl + ARB |
| 平台服务 | 平台特有功能（鸿蒙协同等） | 条件导入 |

### 2.3 通信方式
- UI ↔ 状态管理：Riverpod Provider 监听
- 状态管理 ↔ 数据层：Repository 接口调用
- 数据层 ↔ SQLite：drift DAO

## 3. 数据模型

### 3.1 核心实体

**TaskList（清单）**
```
字段名            类型        必填    说明
id               TEXT        是      UUID
name             TEXT        是      清单名称
theme_color      INTEGER     否      ARGB 色值
background_image TEXT        否      本地路径或资源名
sort_order       INTEGER     是      排序序号
created_at       INTEGER     是      创建时间戳
updated_at       INTEGER     是      更新时间戳
```

**Task（任务）**
```
字段名            类型        必填    说明
id               TEXT        是      UUID
list_id          TEXT        是      所属清单 ID (FK)
title            TEXT        是      任务标题
note             TEXT        否      富文本 (HTML/JSON)
due_date         INTEGER     否      截止日期时间戳
reminder_at      INTEGER     否      提醒时间戳
repeat_rule      TEXT        否      JSON: {"type","interval","endDate"}
priority         INTEGER     是      0=普通, 1=重要
is_completed     INTEGER     是      0/1
completed_at     INTEGER     否      完成时间戳
sort_order       INTEGER     是      排序序号
created_at       INTEGER     是      创建时间戳
updated_at       INTEGER     是      更新时间戳
```

**SubTask（子任务）**
```
字段名            类型        必填    说明
id               TEXT        是      UUID
task_id          TEXT        是      所属任务 ID (FK)
title            TEXT        是      子任务标题
is_completed     INTEGER     是      0/1
sort_order       INTEGER     是      排序序号
```

**Tag（标签）**
```
字段名            类型        必填    说明
id               TEXT        是      UUID
name             TEXT        是      标签名 (UNIQUE)
color            INTEGER     否      ARGB 色值
```

**TaskTag（任务-标签关联）**
```
字段名            类型        必填    说明
task_id          TEXT        是      任务 ID (FK)
tag_id           TEXT        是      标签 ID (FK)
PRIMARY KEY: (task_id, tag_id)
```

### 3.2 实体关系
- TaskList 1──N Task
- Task 1──N SubTask
- Task M──N Tag（通过 TaskTag）

### 3.3 存储方案
- 本地 SQLite 数据库，由 drift 管理
- 数据库版本迁移由 drift MigrationStrategy 处理
- 富文本备注存储为 JSON 格式（flutter_quill 原生格式）

## 4. API 设计

第一版无后端 API。数据层通过 Repository 抽象接口预留：

```dart
abstract class TaskRepository {
  Future<List<Task>> getTasks(String listId);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> completeTask(String id);
  Future<List<Task>> searchTasks(String query);
  Future<List<Task>> getTasksByDate(DateTime date);
  // ...
}
```

后续切换后端只需新增 `ApiTaskRepository` 实现。

## 5. 目录结构

```
just-todo/
├── docs/
│   ├── prd.md
│   ├── tech-design.md
│   └── decisions/
├── lib/
│   ├── core/
│   │   ├── theme/           # 主题定义、颜色方案、背景图资源
│   │   ├── router/          # go_router 路由配置
│   │   ├── l10n/            # 国际化 ARB 文件和生成代码
│   │   └── constants/       # 常量
│   ├── data/
│   │   ├── database/        # drift 数据库定义和 DAO
│   │   └── repositories/    # Repository 接口和本地实现
│   ├── domain/
│   │   ├── entities/        # 数据模型类
│   │   └── providers/       # Riverpod providers
│   ├── features/
│   │   ├── lists/           # 清单管理
│   │   ├── tasks/           # 任务列表、详情、子任务
│   │   ├── schedule/        # 日程视图（"我的一天"）
│   │   ├── search/          # 搜索
│   │   ├── settings/        # 设置（主题、语言）
│   │   └── completed/       # 已完成任务归档
│   ├── platform/            # 平台服务抽象层
│   ├── shared/
│   │   ├── widgets/         # 通用 UI 组件
│   │   └── utils/           # 工具函数
│   ├── app.dart             # App 入口
│   └── main.dart            # 主入口
├── test/
│   ├── unit/                # 单元测试
│   ├── widget/              # 组件测试
│   └── integration/         # 集成测试
├── scripts/                 # 构建、部署脚本
├── .github/
│   └── workflows/           # CI 配置
├── README.md
├── CHANGELOG.md
└── pubspec.yaml
```

## 6. 关键技术决策

| 决策 | 选项 | 选择 | 理由 |
|------|------|------|------|
| 跨平台框架 | A: Flutter / B: React Native / C: uni-app | Flutter | 一套代码覆盖所有目标平台，鸿蒙有官方支持 |
| 数据库 ORM | A: drift / B: sqflite / C: isar | drift | Type-safe，迁移方便，编译期检查 |
| 状态管理 | A: Riverpod / B: Bloc / C: GetX | Riverpod | 编译安全，测试友好，社区活跃 |
| 富文本编辑 | A: flutter_quill / B: zefyr / C: 自研 | flutter_quill | 成熟稳定，功能完善 |
| 路由 | A: go_router / B: auto_route / C: 内置 Navigator | go_router | 声明式，深链接支持好 |
| 本地数据优先 | A: 纯本地 / B: 云同步 / C: 局域网同步 | 纯本地 | 第一版简化，Repository 抽象预留切换 |

## 7. 安全设计

| 方面 | 方案 |
|------|------|
| 认证 | 第一版无（本地应用） |
| 数据加密 | SQLite 文件系统权限保护 |
| 输入验证 | UI 层和 Repository 层双重校验 |
| 数据备份 | 后续支持导出/导入 JSON |

## 8. 部署方案

| 环境 | 说明 |
|------|------|
| 开发 | 本地 Flutter 开发环境（内网） |
| 测试 | 模拟器 + 真机调试 |
| 发布 | Android APK/AAB、iOS IPA、鸿蒙 HAP、Windows MSIX |

## 9. 风险与缓解

| 风险 | 概率 | 影响 | 缓解措施 |
|------|------|------|---------|
| ohos_flutter 不稳定 | 中 | 高 | 持续跟进官方更新，准备 WebView 降级方案 |
| 内网依赖管理困难 | 低 | 中 | 搭建 unpub 私有仓库，预缓存关键包 |
| 富文本性能问题 | 低 | 中 | flutter_quill 已优化，按需懒加载 |
| 多端 UI 适配工作量大 | 中 | 中 | 自适应布局封装，参照 Material 3 规范 |

## 10. 自适应布局设计

| 屏幕宽度 | 布局 | 说明 |
|----------|------|------|
| < 600dp | 手机布局 | 抽屉式清单导航 + 单列任务列表 |
| ≥ 600dp | 平板/桌面布局 | 左侧常驻清单栏 + 右侧任务列表 |

使用 `LayoutBuilder` / `MediaQuery` 动态切换。

## 11. 平台服务抽象层

```
lib/platform/
  platform_service.dart          # 抽象接口
  platform_service_default.dart  # 默认实现（空操作/降级）
  platform_service_harmony.dart  # 鸿蒙：分布式协同
  platform_service_windows.dart  # Windows：任务栏集成等
```

通过 Dart 条件导入（conditional imports）按平台启用实现类。

---

## 变更记录

| 日期 | 版本 | 变更内容 | 作者 |
|------|------|---------|------|
| 2026-03-31 | 1.0 | 初始版本 | Jarvis |
