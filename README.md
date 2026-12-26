# wasi-web-workflow

面向 WASI HTTP 0.2（CNCF Spin `4.4+`、`wasmtime serve`、SpinKube）、Respo 浏览器原生 ES Modules 与 `unionid` 代数数据类型（ADT）数据库的**零打包器纯 Calcit 同构全栈参考工作流模板**（同源 Respo SPA、共享名义类型与双向 `JsonValue` 编解码、Argon2id + HS256 JWT + ChaCha20-Poly1305 双模会话认证、WASI HTTP 0.2 实时 SSE 事件流、RBAC 角色守卫、幂等写入、游标分页、Cron 过期任务清理，以及 macOS `wk3s` / Linux `k3s` SpinKube 声明式集群清单）。

在 <a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/wasi-web-workflow" target="_blank" rel="noopener noreferrer">Calcit Viewer</a> 中在线浏览 `calcit.cirru` 源码。

> [!IMPORTANT]
> 本仓库定位为端到端架构参考工作流与项目脚手架模板（`template`），用于演示和验证零 JS 打包器同构全栈 Calcit 应用（Respo 浏览器端 + WASI HTTP 0.2 服务端 + `unionid` 数据库）的标准接线契约，**不随具体业务功能迭代版本**。业务项目复制或派生本模板后，应自行管理独立的应用版本号、密钥策略与数据库迁移链。

## 模板状态与契约边界

- **状态**：`template`（`0.1.0`，全仓 10 个命名空间 100% `full` 静态类型覆盖，零 `Dynamic`、零 TypeScript、零 Vite/Webpack、`0` 个 `node_modules`、零 `@calcit/procs`、零应用侧 Rust/C 本地编译步骤；作为参考模板不随业务功能迭代版本）。
- **多入口静态隔离（Static-Core Reachability Isolation）**：
  - `:default`（`wasi.app.main/main!`）：共享纯函数与同构编解码自检及 Native/JS 双后端单元测试入口。
  - `:http`（`wasi.app.http/handle-request`）：WASI 0.2 HTTP 服务端组件入口；其静态可达闭包仅包含 `wasi.app.http`、`wasi.app.assets`、`wasi.app.db`、`wasi.app.config` 与 `wasi.app.domain`，**零 JS FFI 宿主节点**，可直接编译为单个自包含 `build/app.wasm`。
  - `:web`（`wasi.app.web/main!`）：浏览器 Respo SPA 入口；直接复用 `wasi.app.domain` 中的同一套名义类型、双向 JSON 编解码与业务校验函数，并通过 `calcit --entry web --emit-path build/js-out js` 生成 100% 仅含相对路径 `./*.mjs` 的浏览器原生 ES Modules。
- **职责**：
  - `db/`：`unionid` 声明式 schema（`db/schema.unid`）、单链版本化迁移（`db/migrations/0001_initial.unid`）与离线静态预检查询集（`db/queries/*.unid`），涵盖名义枚举 `TaskState`（`Pending`、`Running`、`Done`、`Expired`）及 `users`、`tasks`、`cron_runs`、`idempotency_slots` 四张表。
  - `wasi.app.domain`：前后端同构共享名义模型（`UserRole`、`UserRecord`、`AuthUser`、`TaskState`、`TaskRecord`、`TaskListPage`、`HealthInfo`、`AdminSummary`）、双向 `JsonValue` 编解码（`task-state->json` / `json->task-state`、`task->json` / `json->task`、`json->task-list-page`、`json->auth-user`、`admin-summary->json` / `json->admin-summary`）、邮箱与任务标题校验。
  - `wasi.app.web` / `wasi.app.web-types` / `wasi.app.web-api` / `wasi.app.web-ui`：基于 `Respo` + `js-ffi` 的同源单页 Web 应用，通过 `credentials: "same-origin"` 自动携带 `HttpOnly` ChaCha20-Poly1305 会话 Cookie `sid`，支持登录/注册、逾期任务快速创建、ADT 状态机推进（`Pending -> Running -> Done` / Cron `Expired`）、游标分页与管理员 RBAC 汇总面板。
  - `public/index.html` + `wasi.app.assets`：编译期通过 `include-text` 将 HTML5 外壳与 `build/js-out/*.mjs` 直接嵌入 `build/app.wasm`，由同源路由 `GET /` 与 `GET /assets/*filepath` 附带 SHA-256 `ETag`（`200` / `304`）直接提供服务，确保 `spin up` 与 `wasmtime serve` 零外部静态服务器即可运行完整 Web 应用。
  - `wasi.app.config` / `wasi.app.db` / `wasi.app.http`：生产 Fail-Closed 配置加载、`unionid.wasi` 有界同步出站 HTTP 访问、`calcit.web` 路由中间件栈与 `calcit.web.sse` + UUIDv7 实时 Server-Sent Events 流式推送（`GET /api/events/stream`）。
  - `k8s/`：macOS 零虚拟机本地集群清单 [`k8s/local-cluster.yaml`](k8s/local-cluster.yaml)（`wk3s` + Caddy Ingress）与由 `wk3s export-k8s` 导出的标准 Linux `k3s` + SpinKube 清单 [`k8s/spinkube-k3s.yaml`](k8s/spinkube-k3s.yaml)（`SpinApp` 直接运行同一份 `build/app.wasm`）。
  - `scripts/`：全栈零打包器构建脚本 `scripts/build-fullstack.sh`、macOS 原生单命令守护脚本 `scripts/dev-up.sh` 与 11 阶段双运行时端到端回归脚本 `scripts/verify-e2e-macos.sh`。
- **非职责**：
  - 不引入 `package.json`、`node_modules` 或前端 JS 打包构建链。
  - 不提供多节点分布式共识或 TLS 终止网关（生产环境由云原生 Ingress / Envoy / SpinKube 承担 TLS 与外部流量治理）。
- **上游契约与 Source of Truth**：
  - 编译器、Typed Core JS ESM 生成与 WASI HTTP 0.2 组件打包：[`calcit-lang/calcit`](https://github.com/calcit-lang/calcit) `>=0.80.6`。
  - 浏览器虚拟 DOM 与 UI 组件库：[`Respo/respo.calcit`](https://github.com/Respo/respo.calcit) `0.20.25`、[`Respo/respo-ui.calcit`](https://github.com/Respo/respo-ui.calcit) `0.16.26`。
  - 类型化浏览器宿主 FFI 边界：[`calcit-lang/js-ffi`](https://github.com/calcit-lang/js-ffi) `0.2.55`。
  - 零导入预编译密码学、RFC 3339 日期、哈希与 RFC 9562 UUIDv7 组件（`crypto`、`date`、`hash`、`uuid`）：[`calcit-lang/calcit.std`](https://github.com/calcit-lang/calcit.std) `0.8.0`。
  - Web 路由、中间件、双模认证与 WASI HTTP 0.2 SSE 流式响应原语：[`calcit-lang/calcit.web`](https://github.com/calcit-lang/calcit.web) `0.2.0`。
  - `unionid` Protocol v1 客户端与 Wire 编解码：[`calcit-lang/unionid.calcit`](https://github.com/calcit-lang/unionid.calcit) `0.1.0`。
  - 数据库存储、迁移与 HTTP v1 引擎：`unionid` `0.14.0`。
  - 跨仓库职责拆分总索引参见 [calcit#549](https://github.com/calcit-lang/calcit/issues/549)。

## 架构概览

```mermaid
flowchart LR
  subgraph Browser["Browser (Zero Bundler Native ESM)"]
    RespoSPA["Respo SPA (/assets/wasi.app.web.mjs)"] --> SharedBrowser["wasi.app.domain (Shared ADT & JSON Codecs)"]
  end
  RespoSPA -->|"GET / & /assets/*.mjs + REST / SSE + Cookie sid"| WasiRuntime["Spin 4.4 / wasmtime serve / SpinKube (build/app.wasm)"]
  Cron["Cron Ticker / K8s CronJob"] -->|"X-Cron-Secret"| WasiRuntime
  subgraph ComposedComponent["Single Composed WASI 0.2 Component"]
    WasiRuntime --> Router["calcit.web 0.2.0 (Router + SSE) + wasi.app.assets"]
    Router --> SharedWasi["wasi.app.domain (Shared ADT & Validators)"]
    Router --> StdComponents["calcit.std 0.8.0 (crypto / date / hash / uuid)"]
    Router --> UnidClient["unionid.calcit 0.1.0 (unionid.wasi)"]
  end
  UnidClient -->|"wasi:http/outgoing-handler (Bearer Token)"| UnidServer["unionid server --no-tcp (HTTP v1)"]
  UnidServer --> Redb["redb Durable ADT Ledger (db/migrations)"]
```

## 兼容矩阵

| 组件 / 运行时 | 验证版本 | 接线方式 | 状态 |
| --- | --- | --- | --- |
| Calcit CLI（ESM + WASI） | `>=0.80.6` | `calcit --entry web js` + `calcit wasi --entry http --world http` | 已验证 |
| `calcit.std` / `calcit.web` | `0.8.0` / `0.2.0` | WASI 预编译组件（`crypto`/`date`/`hash`/`uuid`）+ `calcit.web.sse` 流式 SSE | 已验证 |
| Respo + `js-ffi` | `0.20.25` / `0.2.55` | 纯相对路径 `./*.mjs` 浏览器原生 ES Modules（零 `node_modules`） | 已验证 |
| CNCF Spin（macOS Apple Silicon 原生） | `4.4.0` | `spin up --from spin.toml`（同源提供 SPA + REST + SSE） | 已验证 |
| Wasmtime WASI HTTP | `50.0.0` | `wasmtime serve -Scli=y build/app.wasm`（同源提供 SPA + REST + SSE） | 已验证 |
| Unionid 数据库服务 | `0.14.0` | `unionid server --no-tcp --http-addr ... --http-auth-token-env ...` | 已验证 |

## macOS 原生一键构建与启动

确保本机已安装 `calcit`（`>=0.80.6`）、`caps`、`node`（用于 `node --check` 语法校验）、`unionid`（`0.14.0+`）以及 `spin`（`4.4+`）或 `wasmtime`（`50+`）：

```bash
# 仅构建全栈产物（生成 build/js-out/*.mjs -> 校验零裸导入 -> 内嵌打包为单个 build/app.wasm）
bash scripts/build-fullstack.sh

# 默认使用 CNCF Spin 4.4 原生启动（自动构建全栈产物、执行迁移、拉起 unionid 与后台 Cron，浏览器访问 http://127.0.0.1:8080/）
bash scripts/dev-up.sh

# 或切换到 wasmtime serve 运行同一份自包含 build/app.wasm
bash scripts/dev-up.sh --runner wasmtime
```

`scripts/dev-up.sh` 捕获 `SIGINT` / `SIGTERM` / `EXIT` 信号并按序终止 Cron、WASI HTTP 运行时与 `unionid server`，确保 `data/app.redb` 文件锁干净释放。

### 使用 `wk3s` 本地声明式多域名集群运行（并导出 Linux `k3s` + SpinKube 清单）

若本机已安装 `wk3s` 与 `caddy`，可直接应用仓库附带的声明式清单 [`k8s/local-cluster.yaml`](k8s/local-cluster.yaml)，在独立命名空间 `wasi-tasks` 中一次性拉起 `StatefulSet/unionid-db`、`Deployment/tasks-web`、Caddy `Ingress`（`tasks.wasi.localhost`）与 `@every 5s` 定时清理 `CronJob`，零 Linux 虚拟机或 Docker 容器即可与其他本地 WASI 应用共享 `:8080` 网关：

```bash
wk3s apply -f k8s/local-cluster.yaml
wk3s get all -n wasi-tasks
curl -fsS http://tasks.wasi.localhost:8080/health

# 从同一份本地清单一键导出标准 Linux k3s + SpinKube (SpinApp) 多文档清单
wk3s export-k8s -f k8s/local-cluster.yaml \
  --image-prefix ghcr.io/example/wasi-web-workflow \
  -o k8s/spinkube-k3s.yaml
```

## 页面与 API 路由契约

| 方法与路径 | 鉴权守卫 | 行为摘要 |
| --- | --- | --- |
| `GET /`、`GET /index.html` | 公开 | 返回内嵌 `public/index.html`（`text/html; charset=utf-8`、`Cache-Control: no-cache` 与 SHA-256 `ETag` `304`） |
| `GET /assets/*filepath` | 公开 | 返回内嵌的纯 Calcit 浏览器原生 ES Module（`text/javascript; charset=utf-8` + SHA-256 `ETag` `304`），阻断路径穿越并对未知模块返回 `404` |
| `GET /health` | 公开 | 调用 `unionid.wasi/health` 探测数据库读写状态，并通过 `calcit.std.date.wit/to-rfc3339-utc` 输出 UTC 时间戳 |
| `POST /api/auth/register` | 公开（`admin` 需 `X-Bootstrap-Admin`） | 规范化邮箱、Argon2id 哈希密码、写入 `users`（唯一索引冲突映射 `409`），签发 HS256 JWT 与 ChaCha20-Poly1305 `HttpOnly` Cookie `sid`（`201`） |
| `POST /api/auth/login` | 公开 | 按邮箱查询用户并校验 Argon2id PHC 哈希，签发新 JWT 与加密 Cookie `sid`（`200` / `401`） |
| `POST /api/auth/logout` | 公开 | 下发 `Max-Age=0` 的 `Set-Cookie` 清除 `sid` |
| `GET /api/auth/me` | `bearer-or-cookie-auth-middleware` | 同时接受 `Authorization: Bearer <jwt>` 或同源 `Cookie: sid=<sealed>`，供 Respo SPA 刷新自动恢复登录态 |
| `GET /api/events/stream` | `bearer-or-cookie-auth-middleware` | 基于 `calcit.web.sse` 与 `calcit.std.uuid/uuid-v7!` 增量刷写 WASI HTTP 0.2 `text/event-stream`：先推送带时间序 UUIDv7 `id` 的 `event: connected` 认证身份帧，再查询 `unionid` 推送 `event: tasks-snapshot` 首屏任务快照帧（支持 `?limit=&cursor=`） |
| `POST /api/tasks` | `bearer-or-cookie-auth-middleware` | 创建初始状态为 `Pending` 的任务，透传 `Idempotency-Key` 至 `unionid` 持久幂等回执账本并返回 `replayed` 标记（`201`） |
| `GET /api/tasks` | `bearer-or-cookie-auth-middleware` | 基于 `unionid` `PageSpec`（`?limit=5&cursor=...`）进行稳定游标分页，解码 `TaskState` ADT 变体并附带 SHA-256 `ETag` 条件缓存（`200` / `304`） |
| `POST /api/tasks/:id/start` | `bearer-or-cookie-auth-middleware` | 在 `unionid` 内执行穷尽 `match` 状态迁移（`Pending -> Running` 递增 `attempt`）并通过 `returning` 返回更新行 |
| `POST /api/tasks/:id/complete` | `bearer-or-cookie-auth-middleware` | 在 `unionid` 内将 `Running` 任务原子迁移为 `Done {completed_at_ms}`（非 `Running` 状态返回 `409`） |
| `GET /api/admin/summary` | 双模认证 + `require-role-middleware "admin"` | 普通用户返回 `403`，管理员返回用户总数、按 `TaskState` 分组的任务统计与 `cron_runs` 汇总 |
| `POST /_internal/cron/sweep-expired` | `cron-secret-middleware`（`X-Cron-Secret`） | 常量时间校验密钥后将到期 `Pending` 任务批量迁移为 `Expired`，并以 `X-Cron-Run-Key` 幂等记录 `cron_runs` |

## 同构领域模型、双向编解码与 SSE 帧校验示例

以下代码块直接验证 WASI 后端与浏览器 Respo 前端共享的 `TaskState` 名义 ADT、JSON 编解码往返以及 `calcit.web.sse` 双帧流式组装，可通过 `calcit calcit.cirru docs check-md README.md --dep ./` 静态类型检查与求值：

```cirru
ns doc.workflow-check $ :require
  calcit.web.auth :refer $ AuthPrincipal
  unionid.protocol :refer $ PageDirection PageInfo
  wasi.app.config :refer $ build-app-config
  wasi.app.domain :refer $ TaskPageResult TaskRecord TaskState json->task-state normalize-email task-state->json task-state-label validate-task-title
  wasi.app.http :refer $ build-sse-connected-event build-sse-tasks-snapshot-event stream-sse-snapshot-frames!

assert= true $ .err? $ build-app-config None None None None None None

assert= true $ .ok? $ build-app-config (Some |dev) None None None None None

assert= (Result :ok |alice@example.com) (normalize-email "|  Alice@Example.COM ")

assert= (Result :ok "|Rotate token") (validate-task-title "|  Rotate token  ")

let
    running $ TaskState :running 2 |spin-worker
    wire-jv $ task-state->json running
    principal $ AuthPrincipal :subject |alice@example.com :roles ([] |user) :issued-at-ms 1000 :expires-at-ms 9000 :session-id |sid-doc
    pg $ PageInfo :limit 20 :direction (PageDirection :forward) :snapshot-sequence |1 :next-cursor None :previous-cursor None :has-more false
    page-res $ TaskPageResult :items ([] (TaskRecord :id 1 :owner-email |alice@example.com :title "|Rotate token" :state running :due-at-ms None :created-at-ms 1000)) :page pg
    ev1 $ build-sse-connected-event |01900000-0000-7000-8000-000000000001 |req-doc principal
    ev2 $ build-sse-tasks-snapshot-event |01900000-0000-7000-8000-000000000002 |req-doc |alice@example.com page-res
  assert= (Result :ok running) (json->task-state wire-jv)
  assert= "|Running (attempt 2 · spin-worker)" (task-state-label running)
  assert= true $ .ok? $ stream-sse-snapshot-frames! ([]) ev1 ev2
```

## 生产环境与 SpinKube / Linux `k3s` 部署说明

`bash scripts/build-fullstack.sh` 生成的 `build/app.wasm` 是与操作系统和 CPU 架构无关的标准 WASI 0.2 HTTP Component（同时内嵌同源 Respo 前端静态资源，仅导入 `wasi:http/*@0.2.12`、`wasi:cli/*@0.2.12`、`wasi:clocks/*@0.2.12`、`wasi:io/*@0.2.12`、`wasi:random/*@0.2.12`），同一份 `build/app.wasm` 产物可直接运行在 macOS 开发机（[`k8s/local-cluster.yaml`](k8s/local-cluster.yaml) + `wk3s`）与 Linux `k3s` / SpinKube 集群（[`k8s/spinkube-k3s.yaml`](k8s/spinkube-k3s.yaml)）上：

1. **SpinKube OCI 组件分发与 `k3s` 部署**：将同一份 `build/app.wasm`（连同 `spin.toml`）通过 `spin registry push ghcr.io/<org>/wasi-web-workflow/tasks-web:<tag>` 推送为 OCI Artifact，在安装了 `containerd-shim-spin` 与 Spin Operator 的 Linux `k3s` 集群中更新 [`k8s/spinkube-k3s.yaml`](k8s/spinkube-k3s.yaml) 镜像地址与生产 `Secret/tasks-secrets` 后执行 `kubectl apply -f k8s/spinkube-k3s.yaml` 即可拉起 `SpinApp/tasks-web`、`StatefulSet/unionid-db`（含 `initContainers` 自动迁移）、Traefik `Ingress` 与定时清理 `CronJob`。
2. **Fail-Closed 密钥注入**：仓库清单中的 `Secret/tasks-secrets` 仅包含显式标记的开发占位值；生产环境须将 `APP_ENV` 设为 `production`（或不设置 `APP_ENV`），并通过 Kubernetes Secret / Spin Runtime Config 注入高熵随机 `UNIONID_AUTH_TOKEN`、`APP_JWT_SECRET`（至少 32 字节）、`APP_COOKIE_KEY_HEX`（64 位十六进制字符串，即 32 字节密钥）与 `APP_CRON_SECRET`（至少 16 字符）。任一密钥缺失或强度不足时组件拒绝放行请求。
3. **出站白名单收敛**：在生产 `spin.toml` / `SpinApp` 中将 `allowed_outbound_hosts` 与 `CALCIT_HTTP_UPSTREAMS` 收敛至集群内网 `unionid` 服务端点（如 `unionid=http://unionid-db.wasi-tasks.svc.cluster.local:7879`），`unionid server` 侧必须开启 `--http-auth-token-env UNIONID_AUTH_TOKEN` 与 `--no-tcp`。
4. **外部 Cron 触发**：WASI HTTP 组件遵循按请求实例化的无状态执行模型；生产环境使用 [`k8s/spinkube-k3s.yaml`](k8s/spinkube-k3s.yaml) 中的 Kubernetes `CronJob`、平台定时触发器或宿主机 `systemd` timer 定期发送携带 `X-Cron-Secret` 与确定性 `X-Cron-Run-Key` 的 `POST /_internal/cron/sweep-expired` 请求。

## 验证与端到端回归命令

```bash
# 1. 全栈构建（浏览器原生 ESM 生成、零裸导入检查、node --check 与 WASI HTTP 0.2 组件打包）
bash scripts/build-fullstack.sh

# 2. 数据库 Schema、迁移链与静态查询预检
unionid project check --dir db

# 3. Snapshot 规范格式、100% 静态类型覆盖、Native+JS 双后端纯函数测试与文档代码示例检查
calcit calcit.cirru edit format
calcit --entry web calcit.cirru --check-only --all-defs --include-tests --deny-migration-warnings --summary-only
calcit --entry http calcit.cirru --check-only
calcit calcit.cirru analyze weak-types --only coverage --summary-only
calcit calcit.cirru test --backend native,js --tag pure --require-match
calcit calcit.cirru
calcit calcit.cirru docs check-md README.md --dep ./ --failures-only

# 4. 隔离临时目录 + 动态端口下同时在 Spin 4.4 与 Wasmtime 50 上执行完整 11 步端到端回归（含递归 HTTP ESM 爬取与双模认证 SSE 实时流校验）及 redb 完整性校验
bash scripts/verify-e2e-macos.sh
```

## 限制

- 本仓库作为架构参考模板不随下游业务迭代版本号，也不内置业务特定的多租户隔离策略或外部 OAuth 身份源。
- WASI HTTP 0.2 组件本身不驻留后台线程，定时清理任务需由外部调度器（本地 `scripts/dev-up.sh` ticker 或生产 CronJob）通过受 `X-Cron-Secret` 保护的 HTTP 端点触发。
- `unionid` 单实例通过 `redb` 独占文件锁保证事务与幂等回执一致性，单库写节点不支持多进程同时直接挂载同一 `.redb` 文件。
- 新增或重命名 `:web` 入口可达命名空间后，需同步更新 `wasi.app.assets/registered-js-modules` 与 `lookup-js-module-body`（`scripts/build-fullstack.sh` 会在不一致时自动阻断构建）。
