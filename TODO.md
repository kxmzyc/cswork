# 开发任务清单

## 使用原则

后续开发以本清单为准。每完成一个阶段，需要运行对应验证命令或手动检查页面。

## 阶段 0：项目记忆与数据库脚本

- [x] 在 `cswork` 下建立项目记忆文档。
- [x] 建立 `sql`、`backend`、`frontend` 目录。
- [x] 生成修正后的 `sql/init.sql`。
- [x] 确认文档中演示数据口径一致。

验证：

- `rg --files` 能看到所有记忆文档和 `sql/init.sql`。

## 阶段 1：后端基础骨架

- [ ] 创建 Maven Spring Boot 项目。
- [ ] 配置 `pom.xml`。
- [ ] 配置 `application.yml`。
- [ ] 创建启动类 `Cs2ManagementApplication.java`。
- [ ] 创建统一响应类 `Result`。
- [ ] 创建分页响应类 `PageResult`。
- [ ] 创建业务异常 `BusinessException`。
- [ ] 创建全局异常处理 `GlobalExceptionHandler`。
- [ ] 创建 CORS 配置 `CorsConfig`。

验证：

- 在 `backend` 目录执行 `mvn spring-boot:run`，后端能启动在 `8080`。

## 阶段 2：Team 后端模块

- [ ] 创建 `Team` entity。
- [ ] 创建 `TeamDTO`。
- [ ] 创建 `TeamVO`。
- [ ] 创建 `TeamMapper.java`。
- [ ] 创建 `TeamMapper.xml`。
- [ ] 创建 `TeamService`。
- [ ] 创建 `TeamServiceImpl`。
- [ ] 创建 `TeamController`。

接口：

- [ ] `GET /api/teams`
- [ ] `GET /api/teams/{id}`
- [ ] `POST /api/teams`
- [ ] `PUT /api/teams/{id}`
- [ ] `DELETE /api/teams/{id}`

验证：

- 能查询全部战队。
- 新增重复战队名称时返回错误。
- 修改和删除接口正常。

## 阶段 3：Player 后端模块

- [ ] 创建 `Player` entity。
- [ ] 创建 `PlayerDTO`。
- [ ] 创建 `PlayerVO`，包含 `teamName`。
- [ ] 创建 `PlayerMapper.java`。
- [ ] 创建 `PlayerMapper.xml`，包含 `LEFT JOIN teams`。
- [ ] 创建 `PlayerService`。
- [ ] 创建 `PlayerServiceImpl`。
- [ ] 创建 `PlayerController`。

接口：

- [ ] `GET /api/players?nickname=&role=&transferStatus=`
- [ ] `GET /api/players/{id}`
- [ ] `GET /api/players/team/{teamId}`
- [ ] `POST /api/players`
- [ ] `PUT /api/players/{id}`
- [ ] `DELETE /api/players/{id}`

验证：

- 选手列表返回 `teamName`。
- 自由人选手也能显示。
- 按角色和转会状态筛选正常。

## 阶段 4：MatchStats 后端模块

- [ ] 创建 `MatchStats` entity。
- [ ] 创建 `MatchStatsDTO`。
- [ ] 创建 `MatchStatsVO`，包含 `playerNickname`、`teamAName`、`teamBName`、`kdRatio`。
- [ ] 创建 `PlayerAvgStatsVO`。
- [ ] 创建 `MatchStatsMapper.java`。
- [ ] 创建 `MatchStatsMapper.xml`，包含三表 JOIN 和聚合查询。
- [ ] 创建 `MatchStatsService`。
- [ ] 创建 `MatchStatsServiceImpl`。
- [ ] 创建 `MatchStatsController`。

接口：

- [ ] `GET /api/match-stats?playerId=&teamId=&mapName=&startDate=&endDate=`
- [ ] `GET /api/match-stats/avg?playerId=&mapName=`
- [ ] `GET /api/match-stats/top?mapName=&limit=10`
- [ ] `POST /api/match-stats`
- [ ] `PUT /api/match-stats/{id}`
- [ ] `DELETE /api/match-stats/{id}`

验证：

- 比赛数据列表返回选手昵称和双方战队名称。
- `m0NESY + Mirage` 查询结果为 5 条。
- `m0NESY + Mirage` 聚合结果平均 Rating 约 1.87。
- `teamAId == teamBId` 时新增失败。
- 负数击杀数新增失败。

## 阶段 5：Dashboard 后端模块

- [ ] 创建 `DashboardVO`。
- [ ] 创建 `DashboardMapper.java`。
- [ ] 创建 `DashboardMapper.xml`。
- [ ] 创建 `DashboardService`。
- [ ] 创建 `DashboardServiceImpl`。
- [ ] 创建 `DashboardController`。

接口：

- [ ] `GET /api/dashboard/stats`

返回：

- [ ] `totalTeams`
- [ ] `totalPlayers`
- [ ] `activePlayers`
- [ ] `totalMatches`
- [ ] `topPlayer`
- [ ] `latestMatches`

验证：

- 首页统计接口返回非空数据。

## 阶段 6：前端基础骨架

- [ ] 创建 Vue3 + Vite 项目。
- [ ] 配置 `package.json`。
- [ ] 配置 `vite.config.js`，代理 `/api` 到 `http://localhost:8080`。
- [ ] 创建 Axios 封装 `src/utils/request.js`。
- [ ] 创建路由 `src/router/index.js`。
- [ ] 创建 Pinia store。
- [ ] 创建全局样式。
- [ ] 创建 `Layout.vue`。
- [ ] 创建 `Login.vue`。

验证：

- `npm install` 成功。
- `npm run dev` 启动在 `5173`。
- 登录页可见。
- `admin / 123456` 可以进入系统。

## 阶段 7：前端功能页面

- [ ] 创建首页仪表盘 `Dashboard.vue`。
- [ ] 创建战队管理页 `TeamManage.vue`。
- [ ] 创建选手管理页 `PlayerManage.vue`。
- [ ] 创建赛事数据页 `MatchStats.vue`。

验证：

- 所有页面可以通过左侧菜单访问。
- 所有列表能显示后端数据。
- 新增、编辑、删除弹窗可用。
- 筛选条件可用。
- 数据分析 Tab 可用。

## 阶段 8：联调与验收

- [ ] 后端启动。
- [ ] 前端启动。
- [ ] 导入数据库。
- [ ] 按 `ACCEPTANCE.md` 完整验收。
- [ ] 修复发现的问题。

验证：

- 系统可完整演示。
- 答辩重点 SQL 和 MVC 分层能清楚展示。

## 阶段 9：收尾文档

- [ ] 生成项目 `README.md`。
- [ ] 补充启动说明。
- [ ] 补充答辩说明。
- [ ] 如需要，生成中期报告内容。
