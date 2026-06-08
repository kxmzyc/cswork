# 数据库设计

## 数据库名称

```sql
cs2_management
```

字符集：

```sql
utf8mb4
```

## 表关系概览

```text
teams 1 ---- N players
players 1 ---- N match_stats
teams 1 ---- N match_stats as team_a
teams 1 ---- N match_stats as team_b
```

含义：

- 一个战队可以拥有多个选手。
- 一个选手可以产生多条比赛统计数据。
- 一条比赛统计数据关联一名选手。
- 一条比赛统计数据关联两支战队：己方战队和对方战队。

## teams 战队表

用途：保存职业战队基础信息。

字段：

| 字段 | 类型 | 说明 |
|---|---|---|
| team_id | INT PK AUTO_INCREMENT | 战队ID |
| team_name | VARCHAR(50) NOT NULL UNIQUE | 战队名称 |
| region | VARCHAR(30) NOT NULL | 所属赛区 |
| world_rank | INT | HLTV世界排名 |
| logo_url | VARCHAR(255) | Logo链接 |
| created_at | DATETIME | 创建时间 |

业务说明：

- `team_name` 不能重复。
- 删除战队时，相关选手不会被删除，选手 `team_id` 会变成 `NULL`。
- 删除战队时，相关比赛数据会被级联删除。

## players 选手表

用途：保存职业选手基础信息。

字段：

| 字段 | 类型 | 说明 |
|---|---|---|
| player_id | INT PK AUTO_INCREMENT | 选手ID |
| team_id | INT FK | 所属战队ID，可为 NULL |
| nickname | VARCHAR(50) NOT NULL | 游戏ID |
| real_name | VARCHAR(80) | 真实姓名 |
| nationality | VARCHAR(30) | 国籍 |
| role | VARCHAR(20) NOT NULL | 队内位置 |
| transfer_status | TINYINT NOT NULL | 转会状态 |
| age | INT | 年龄 |
| created_at | DATETIME | 创建时间 |
| updated_at | DATETIME | 更新时间 |

转会状态：

| 值 | 含义 |
|---|---|
| 1 | 现役 |
| 2 | 挂牌 |
| 3 | 自由人 |
| 4 | 退役 |

外键：

```sql
players.team_id -> teams.team_id ON DELETE SET NULL
```

业务说明：

- `team_id` 为 `NULL` 表示自由人。
- 新增或编辑选手时，如果传入 `team_id`，后端要校验战队是否存在。
- 选手列表页面必须通过 JOIN 查询战队名称。

## match_stats 比赛数据统计表

用途：保存某名选手在某场比赛某张地图上的个人数据。

字段：

| 字段 | 类型 | 说明 |
|---|---|---|
| match_id | INT PK AUTO_INCREMENT | 比赛数据记录ID |
| team_a_id | INT FK | 己方战队ID |
| team_b_id | INT FK | 对方战队ID |
| player_id | INT FK | 选手ID |
| match_date | DATE NOT NULL | 比赛日期 |
| tournament | VARCHAR(100) | 赛事名称 |
| map_name | VARCHAR(30) NOT NULL | 地图名称 |
| kills | INT NOT NULL DEFAULT 0 | 击杀数 |
| deaths | INT NOT NULL DEFAULT 0 | 死亡数 |
| assists | INT NOT NULL DEFAULT 0 | 助攻数 |
| rating | DECIMAL(4,2) | HLTV Rating |
| adr | DECIMAL(6,2) | 回合平均伤害 |
| headshot_pct | DECIMAL(5,2) | 爆头率 |
| created_at | DATETIME | 录入时间 |

外键：

```sql
match_stats.player_id -> players.player_id ON DELETE CASCADE
match_stats.team_a_id -> teams.team_id ON DELETE CASCADE
match_stats.team_b_id -> teams.team_id ON DELETE CASCADE
```

业务说明：

- `team_a_id` 和 `team_b_id` 不能相同。
- `kills`、`deaths`、`assists` 不能小于 0。
- `rating` 范围建议为 0 到 3.00。
- 比赛数据列表页面必须 JOIN `players` 和 `teams`，显示选手昵称和双方战队名称。

## 核心 JOIN 查询

### 选手列表 JOIN 战队

```sql
SELECT p.*, t.team_name
FROM players p
LEFT JOIN teams t ON p.team_id = t.team_id
ORDER BY p.player_id;
```

说明：

- `LEFT JOIN` 可以保证自由人选手也能显示。
- `team_name` 映射到前端 VO 的 `teamName` 字段。

### 比赛数据三表 JOIN

```sql
SELECT ms.*,
       p.nickname AS player_nickname,
       ta.team_name AS team_a_name,
       tb.team_name AS team_b_name
FROM match_stats ms
JOIN players p ON ms.player_id = p.player_id
JOIN teams ta ON ms.team_a_id = ta.team_id
JOIN teams tb ON ms.team_b_id = tb.team_id
ORDER BY ms.match_date DESC;
```

说明：

- `teams` 表需要 JOIN 两次。
- `ta` 表示己方战队。
- `tb` 表示对方战队。
- 这是答辩中最重要的 SQL 之一。

### 比赛数据多条件查询

```sql
SELECT ms.*,
       p.nickname AS player_nickname,
       ta.team_name AS team_a_name,
       tb.team_name AS team_b_name
FROM match_stats ms
JOIN players p ON ms.player_id = p.player_id
JOIN teams ta ON ms.team_a_id = ta.team_id
JOIN teams tb ON ms.team_b_id = tb.team_id
WHERE 1 = 1
  AND ms.player_id = ?
  AND (ms.team_a_id = ? OR ms.team_b_id = ?)
  AND ms.map_name = ?
  AND ms.match_date >= ?
  AND ms.match_date <= ?
ORDER BY ms.match_date DESC;
```

实际 MyBatis XML 中使用 `<where>` 和 `<if>` 动态拼接条件。

### 选手平均数据聚合查询

```sql
SELECT p.player_id,
       p.nickname AS player_nickname,
       ms.map_name,
       COUNT(*) AS total_matches,
       ROUND(AVG(ms.rating), 2) AS avg_rating,
       ROUND(AVG(ms.adr), 2) AS avg_adr,
       ROUND(AVG(ms.kills), 1) AS avg_kills,
       ROUND(AVG(ms.deaths), 1) AS avg_deaths
FROM match_stats ms
JOIN players p ON ms.player_id = p.player_id
WHERE ms.player_id = ?
  AND ms.map_name = ?
GROUP BY p.player_id, p.nickname, ms.map_name;
```

说明：

- 用 `GROUP BY` 和 `AVG` 体现聚合统计能力。
- 平均 K/D 可以在 Service 层根据 `avgKills / avgDeaths` 计算。

## 初始化演示数据口径

初始化数据需要满足：

- `teams` 有 10 条数据。
- `players` 有 17 条数据。
- `match_stats` 至少有 17 条数据。
- `m0NESY + Mirage` 有 5 条数据。
- `m0NESY + Mirage` 平均 Rating 约为 1.87。
- `m0NESY + Mirage` 平均 ADR 约为 118.2。

原父目录 SQL 中存在口径不一致问题：`m0NESY + Mirage` 实际只有 3 条，平均 Rating 约 1.81。当前工作区的 `sql/init.sql` 应使用修正后的数据，保证演示脚本和验收清单一致。

## 推荐演示查询

答辩时演示：

1. 在赛事数据页面选择选手 `m0NESY`。
2. 地图选择 `Mirage`。
3. 查询后显示 5 条比赛记录。
4. 切换到数据分析 Tab。
5. 查询 `m0NESY + Mirage`。
6. 展示平均 Rating 约 `1.87`，平均 ADR 约 `118.2`。

