# CS2职业电竞赛事管理系统 - 项目记忆文档

## 使用方式

这是后续开发时最重要的恢复上下文文档。新会话开始后，优先阅读本文件，再根据需要阅读同目录下的其他文档。

后续开发只以当前目录 `G:\claudeproject\cs\cswork` 为项目根目录，不再依赖上一级目录中的旧文档、压缩包或提示词文件。

## 项目名称

CS2职业电竞赛事管理系统

## 项目性质

这是一个 Java Web 课程设计项目，目标是构建一个基于 MVC 模式的 Web 信息管理系统。

课程设计原始要求：

> 利用所学的web应用系统相关知识点，以Java语言和MYSQL数据库为基础，构建一个基于MVC模式的web信息管理系统，主要实现系统数据库设计以及系统功能的增加、删除、修改和查询等界面。

## 最终目标

实现一个可运行的前后端分离后台管理系统。管理员通过浏览器登录后，可以直接在网页中维护数据库中的战队、选手、比赛数据，不需要手动修改 SQL 文件，也不需要直接进入 MySQL 逐条增删改。

最终访问入口：

```text
http://localhost:5173
```

默认登录信息：

```text
账号：admin
密码：123456
```

## 已确认的开发决策

- 项目根目录使用 `G:\claudeproject\cs\cswork`。
- 后端放在 `backend` 目录。
- 前端放在 `frontend` 目录。
- 数据库脚本放在 `sql/init.sql`。
- 登录采用简单管理员登录，账号 `admin`，密码 `123456`。
- 只实现一个管理员角色，不做复杂权限系统。
- 删除操作使用真实删除，不做软删除。
- 页面使用中文界面。
- 前端采用安静、清晰的后台管理风格，可以带少量深色电竞视觉，但不要做营销落地页。
- 初始化数据允许修正，目标是让答辩演示数据、验收清单和 SQL 实际计算结果一致。

## 技术栈

后端：

- Java 17
- Spring Boot 3.2.x
- MyBatis，不使用 MyBatis Plus
- MySQL 8.0
- Maven 3.x
- Lombok
- Spring Validation

前端：

- Vue 3.4
- Vite 5
- Element Plus 2.x
- Axios
- Vue Router 4
- Pinia

## 核心功能

### 1. 登录

管理员进入登录页，输入 `admin / 123456` 后进入系统。

课设不要求复杂认证，因此不引入 JWT、不设计多用户权限表。前端保存一个简单登录标记即可。

### 2. 首页仪表盘

展示系统关键数据：

- 战队总数
- 选手总数
- 现役选手数
- 比赛数据条数或比赛场数
- 平均 Rating 最高的选手
- 最近比赛记录

### 3. 战队管理

管理 `teams` 表，实现：

- 查询战队列表
- 按战队名称搜索
- 新增战队
- 编辑战队
- 删除战队

### 4. 选手管理

管理 `players` 表，实现：

- 查询选手列表
- 按昵称、位置、转会状态筛选
- 新增选手
- 编辑选手
- 删除选手
- 显示所属战队名称

重点：选手列表必须通过 `players LEFT JOIN teams` 查询出战队名称，体现多表 JOIN。

### 5. 赛事数据管理

管理 `match_stats` 表，实现：

- 查询比赛数据
- 按选手、战队、地图、开始日期、结束日期组合筛选
- 新增比赛数据
- 编辑比赛数据
- 删除比赛数据
- 显示选手昵称、己方战队名称、对方战队名称

重点：比赛数据查询必须通过 `match_stats JOIN players JOIN teams` 实现，其中 `teams` 需要 JOIN 两次，分别查询己方和对方战队。

### 6. 选手数据分析

基于比赛数据实现聚合统计：

- 按选手和地图查询比赛场数
- 平均 Rating
- 平均 ADR
- 平均击杀
- 平均死亡
- 平均 K/D

重点：使用 `GROUP BY` 和 `AVG`，体现数据库聚合查询能力。

## 数据库核心设计

三张核心表：

- `teams`：战队表
- `players`：选手表
- `match_stats`：比赛数据统计表

关系：

```text
teams 1 ---- N players
players 1 ---- N match_stats
teams 1 ---- N match_stats as team_a
teams 1 ---- N match_stats as team_b
```

外键：

- `players.team_id -> teams.team_id`
- `match_stats.player_id -> players.player_id`
- `match_stats.team_a_id -> teams.team_id`
- `match_stats.team_b_id -> teams.team_id`

删除策略：

- 删除战队时，选手的 `team_id` 变成 `NULL`，选手变为自由人。
- 删除选手时，该选手的比赛数据级联删除。
- 删除战队时，该战队相关比赛数据级联删除。

## 课设要求对应关系

| 课设要求 | 本项目对应实现 |
|---|---|
| Java语言 | 后端使用 Spring Boot + Java |
| MySQL数据库 | 使用 MySQL 8.0，提供初始化脚本 |
| MVC模式 | Controller、Service、Mapper、Entity 分层，Vue 作为视图层 |
| Web信息管理系统 | 管理战队、选手、赛事数据 |
| 数据库设计 | 三张表，主键、外键、索引、测试数据 |
| 增加 | 页面弹窗新增战队、选手、比赛数据 |
| 删除 | 页面按钮删除对应数据 |
| 修改 | 页面编辑弹窗修改数据 |
| 查询 | 列表查询、条件筛选、JOIN 查询、聚合查询 |
| 界面 | Vue + Element Plus 后台管理界面 |

## 项目目录规划

```text
cswork
├── PROJECT_CONTEXT.md
├── REQUIREMENTS.md
├── ARCHITECTURE.md
├── DATABASE.md
├── TODO.md
├── ACCEPTANCE.md
├── DEMO_SCRIPT.md
├── sql
│   └── init.sql
├── backend
└── frontend
```

## 后续开发成功标准

1. MySQL 执行 `sql/init.sql` 后可以创建数据库、三张表和演示数据。
2. 后端 `mvn spring-boot:run` 可以启动在 `8080`。
3. 前端 `npm run dev` 可以启动在 `5173`。
4. 浏览器访问 `http://localhost:5173` 可以看到登录页。
5. 使用 `admin / 123456` 可以进入后台。
6. 战队、选手、比赛数据页面均能完成增删改查。
7. 选手列表能显示 JOIN 得到的战队名称。
8. 比赛数据列表能显示 JOIN 得到的选手昵称和双方战队名称。
9. 数据分析能展示聚合统计。
10. 答辩时可以清楚展示 MVC 分层、外键关联、JOIN 查询和 CRUD 页面。

