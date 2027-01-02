# 全站搜索改版：后端交互缺口

本次提交只修改了 `LKM-desktop` 前端，没有修改 `LKM-service`。搜索页已经按九类范围实现，并优先复用了现有接口；下面列出仍需后端补充的交互。

## 状态（2027-01-02）：缺口已全部收敛

后端（LKM-service）与前端接入均已落地；本节为当时的现状记录，保留作背景。

| 缺口 | 状态 | 落点 |
| --- | --- | --- |
| 1. 统一聚合搜索 | **完成** | `/search/counts` 提供九类范围命中数（账号/信息除外——账号检索与聊天消息是独立域，前端沿用各自入口）；范围切换条计数已接入 |
| 2. 板块/项目/专栏服务端搜索 | **完成** | 统一 `/search` 支持 `content_type=board\|project\|column`（1610714） |
| 3. 标签专用搜索 | **完成** | `/search?tag=` 严格 JSON 成员匹配 + `/search/tag-stats`（含共现标签）（bfbfa27）；`#标签` 输入已接入 |
| 4. 板块命中数量 | **完成** | `/search/counts`（bfbfa27） |
| 5. 首页榜单数据 | **完成** | 热议榜 `contentHotTopics`（1610714）；优秀专栏 `/search/featured-columns`、精品榜 `/search/premium`、活跃人员 `/search/active-people`、兴趣推荐 `/search/recommendations`（bfbfa27）；前端本地排序已全部移除 |
| 6. 服务端搜索历史 | **刻意不做** | 本地 `SharedPreferences` 满足隐私+离线诉求 |
| 7. 搜索建议 | **完成** | `/search/suggest?q=`（内容标题命中 + 标签前缀候选）（0405659）；搜索页联想行已接入 |

## 现有前端实现（原始记录）

## 现有前端实现

| 范围 | 当前数据来源 | 说明 |
| --- | --- | --- |
| 全部 | `GET /search?q=...` | 返回已发布内容与公开文件，不包含账号、信息、板块、项目、专栏 |
| 板块 | 前端拉取 `contentApi.boards()` 后本地筛选 | 没有服务端搜索接口 |
| 帖子 | `GET /search?q=...&content_type=discussion` | 复用现有内容检索 |
| 文章 | `GET /search?q=...&content_type=article` | 不含 `blog_post` / `qa` |
| 项目 | 前端拉取 `/projects` 后本地筛选 | 没有服务端搜索接口 |
| 专栏 | 前端拉取 GraphQL `columns` 后本地筛选 | 搜索的是专栏本身，不是 `column_post` 内容 |
| 文件 | `GET /search?q=...&content_type=library_file` | 复用现有内容检索 |
| 账号 | `/accounts/search` + `/sphere/organizations/search` | 原有账号/机构搜索入口 |
| 信息 | 现有聊天消息搜索组件（云端消息接口 + 本地缓存） | 只覆盖聊天消息，不覆盖通知 |

## 需要后端补充的接口

1. **统一聚合搜索**
   - 需求：一次请求返回九类中的一类或全部，并支持分页、排序、九类命中数量。
   - 现状：`GET /search` 只覆盖内容与公开文件；账号、信息、板块、项目、专栏各自为政，前端无法给出真正统一的“全部”结果和板块数量。
   - 建议：`GET /search/aggregate?q=&scope=&page=&limit=` 返回 `{total, counts, items}`；或给现有 `/search` 增加 `scope`、`include` 和 `counts` 字段。

2. **板块 / 项目 / 专栏的服务端搜索**
   - 需求：按标题、描述、标签、作者搜索，并支持分页和权限过滤。
   - 现状：前端只能拉取列表后本地筛选；板块/项目/专栏数量增长后会漏结果，也无法分页。
   - 建议：分别在 `boards`、`projects`、`columns` 增加 `q` 查询参数，或纳入聚合搜索。

3. **标签专用搜索**
   - 需求：`#人工智能` 只返回带该标签的内容，并返回标签统计（相关内容数、关注人数等）。
   - 现状：前端去掉 `#` 后调用普通内容搜索；匹配到标签也只是关键词命中，不是严格的标签筛选，且没有标签聚合信息。
   - 建议：`/search?tag=人工智能` 或 `/tags/{tag}/search`，并考虑标签别名与规范化。

4. **板块命中数量**
   - 需求：结果页九类切换条显示每类命中数，而不是只有当前类总数。
   - 现状：`/search` 只返回当前查询的一个 `total`。
   - 建议：在聚合搜索响应中返回 `counts: {board, post, article, project, column, file, account, info}`。

5. **首页“发现榜单 / 活跃人员 / 兴趣推荐”数据**
   - 需求：本周热议 10 条、优秀专栏 10 条、精品榜 10 条、活跃人员 5 位、兴趣推荐 6 条。
   - 现状：前端用内容列表第一页按互动分做本地排序；专栏用 `columns` 列表；精品榜按内容类型与点赞综合排序；活跃人员从内容作者聚合；兴趣推荐取关注板块和内容标签并带固定兜底词。这些都不是服务端口径，也可能受第一页数据量限制。
   - 建议：提供 `/search/landing` 或分别提供 `/search/trending`、`/search/columns/featured`、`/search/premium`、`/search/active-people`、`/search/recommendations`；至少返回榜单标题、计数和可跳转参数。

6. **服务端搜索历史（可选）**
   - 现状：搜索历史存在本机 `SharedPreferences`（`universal_search_history_v1`），满足本地使用，不跨设备同步。
   - 建议：如果需要登录账号同步/清除，增加 `/search/history` 的读写接口及隐私保留策略。

7. **搜索建议（可选）**
   - 现状：点击搜索框后的“本周热议 TOP 5”复用本地内容热度排序；没有按输入前缀返回的搜索建议接口。
   - 建议：后续可增加 `/search/suggest?q=`，用于联想词、历史合并去重和热搜词回填。

## 前端已知限制

- 桌面壳层的上下文搜索已接入仪表盘、探索、聊天等使用 `WorkbenchHeader` 的根页面；项目/专栏目前通过 `HubRoute` 作为独立页面打开，本次未在 Hub 页内新增上下文搜索框。
- 手机端没有桌面 `WorkbenchHeader`，本次沿用并更新了探索页搜索入口、聊天页“搜索消息”入口及其默认范围；其他页面内的顶部上下文搜索面板尚未补齐。
- “全部”不包含账号、信息和目录型结果，原因见缺口 1；“文章”只匹配 `content_type=article`。
