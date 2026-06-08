# 架构设计

## 总体架构

本项目采用前后端分离架构。

```text
Vue3 前端页面
    |
    | HTTP / JSON
    v
Spring Boot Controller
    |
    v
Service 业务逻辑层
    |
    v
MyBatis Mapper
    |
    v
MySQL 数据库
```

## MVC 对应关系

虽然项目采用前后端分离，但仍然体现 MVC 模式。

### Model 层

Model 层包括：

- `entity`：数据库实体模型
- `dto`：前端请求参数对象
- `vo`：返回给前端的视图对象
- `mapper`：数据访问接口
- `service`：业务逻辑

其中 Service 属于业务模型层，Mapper 属于数据访问模型层。

### View 层

View 层由 Vue3 前端页面承担：

- 登录页
- 首页仪表盘
- 战队管理页
- 选手管理页
- 赛事数据管理页
- 数据分析页

### Controller 层

Controller 层由 Spring Boot 的 `@RestController` 实现：

- 接收 HTTP 请求
- 获取请求参数
- 调用 Service
- 返回统一 JSON 响应

Controller 不写 SQL，也不直接操作数据库。

## 后端目录规划

```text
backend
├── pom.xml
└── src
    └── main
        ├── java
        │   └── com
        │       └── cs2management
        │           ├── Cs2ManagementApplication.java
        │           ├── common
        │           │   ├── Result.java
        │           │   └── PageResult.java
        │           ├── config
        │           │   └── CorsConfig.java
        │           ├── controller
        │           │   ├── DashboardController.java
        │           │   ├── TeamController.java
        │           │   ├── PlayerController.java
        │           │   └── MatchStatsController.java
        │           ├── dto
        │           │   ├── TeamDTO.java
        │           │   ├── PlayerDTO.java
        │           │   └── MatchStatsDTO.java
        │           ├── entity
        │           │   ├── Team.java
        │           │   ├── Player.java
        │           │   └── MatchStats.java
        │           ├── exception
        │           │   ├── BusinessException.java
        │           │   └── GlobalExceptionHandler.java
        │           ├── mapper
        │           │   ├── DashboardMapper.java
        │           │   ├── TeamMapper.java
        │           │   ├── PlayerMapper.java
        │           │   └── MatchStatsMapper.java
        │           ├── service
        │           │   ├── DashboardService.java
        │           │   ├── TeamService.java
        │           │   ├── PlayerService.java
        │           │   ├── MatchStatsService.java
        │           │   └── impl
        │           └── vo
        │               ├── DashboardVO.java
        │               ├── TeamVO.java
        │               ├── PlayerVO.java
        │               ├── MatchStatsVO.java
        │               └── PlayerAvgStatsVO.java
        └── resources
            ├── application.yml
            └── mapper
                ├── DashboardMapper.xml
                ├── TeamMapper.xml
                ├── PlayerMapper.xml
                └── MatchStatsMapper.xml
```

## 前端目录规划

```text
frontend
├── package.json
├── vite.config.js
├── index.html
└── src
    ├── main.js
    ├── App.vue
    ├── api
    │   ├── dashboard.js
    │   ├── team.js
    │   ├── player.js
    │   └── matchStats.js
    ├── layout
    │   └── Layout.vue
    ├── router
    │   └── index.js
    ├── stores
    │   └── user.js
    ├── styles
    │   └── global.css
    ├── utils
    │   └── request.js
    └── views
        ├── dashboard
        │   └── Dashboard.vue
        ├── login
        │   └── Login.vue
        ├── teams
        │   └── TeamManage.vue
        ├── players
        │   └── PlayerManage.vue
        └── matchStats
            └── MatchStats.vue
```

## API 统一响应

所有后端接口返回统一结构：

```json
{
  "code": 200,
  "msg": "success",
  "data": {}
}
```

错误响应：

```json
{
  "code": 500,
  "msg": "错误信息",
  "data": null
}
```

## API 路由设计

### 战队接口

```text
GET    /api/teams
GET    /api/teams/{id}
POST   /api/teams
PUT    /api/teams/{id}
DELETE /api/teams/{id}
```

### 选手接口

```text
GET    /api/players?nickname=&role=&transferStatus=
GET    /api/players/{id}
GET    /api/players/team/{teamId}
POST   /api/players
PUT    /api/players/{id}
DELETE /api/players/{id}
```

### 赛事数据接口

```text
GET    /api/match-stats?playerId=&teamId=&mapName=&startDate=&endDate=
GET    /api/match-stats/avg?playerId=&mapName=
GET    /api/match-stats/top?mapName=&limit=10
POST   /api/match-stats
PUT    /api/match-stats/{id}
DELETE /api/match-stats/{id}
```

### 首页统计接口

```text
GET /api/dashboard/stats
```

## 业务校验

### 战队

- 战队名称不能为空。
- 赛区不能为空。
- 新增战队时，战队名称不能重复。
- 编辑战队时，需要确认目标战队存在。

### 选手

- 游戏 ID 不能为空。
- 队内位置不能为空。
- 如果 `teamId` 不为空，需要确认战队存在。
- 转会状态含义：1 现役，2 挂牌，3 自由人，4 退役。

### 比赛数据

- 己方战队、对方战队、选手、比赛日期、地图不能为空。
- 击杀数、死亡数、助攻数不能为负数。
- Rating 范围为 0 到 3.00。
- 己方战队不能等于对方战队。
- 新增比赛数据时，应确认战队和选手存在。

## 前端设计原则

- 做后台管理系统，不做营销首页。
- 第一屏就是可操作后台。
- 页面中文。
- 使用 Element Plus 的表格、表单、弹窗、标签、日期选择器、下拉框。
- 左侧导航固定，右侧内容区展示页面。
- 风格偏清晰、稳重、数据管理，不做花哨动画。
- 核心目标是可用、可演示、能通过验收。

