# wasi-web-workflow

面向 WASI HTTP 0.2（CNCF Spin `4.4+`、`wasmtime serve`、SpinKube）与 `worktools/unionid` 代数数据类型（ADT）数据库的纯 Static-Core Calcit 全栈后端参考工作流模板（Web 路由、Argon2id + HS256 JWT + ChaCha20-Poly1305 双模会话认证、RBAC 角色守卫、幂等写入、游标分页与 Cron 过期任务清理）。

在 <a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/wasi-web-workflow" target="_blank" rel="noopener noreferrer">Calcit Viewer</a> 中在线浏览 `calcit.cirru` 源码。

> [!IMPORTANT]
> 本仓库定位为端到端架构参考工作流与项目脚手架模板（`template`），用于演示和验证 Calcit WASI HTTP 0.2 微服务与 `unionid` 数据库的标准接线契约，**不随具体业务功能迭代版本**。业务项目复制或派生本模板后，应自行管理独立的应用版本号、密钥策略与数据库迁移链。

## 模板状态与契约边界

- **状态**：`template`（`0.1.0`，100% `full` 静态类型覆盖，零 `Dynamic`、零 `@calcit/procs`、零应用侧 Rust/C 本地编译步骤；作为参考模板不随业务功能迭代版本）。
- **职责**：
  - `db/`：`unionid` 声明式 schema（`db/schema.unid`）、单链版本化迁移（`db/migrations/0001_initial.unid`）与离线静态预检查询集（`db/queries/*.unid`），涵盖名义枚举 `TaskState`（`Pending`、`Running`、`Done`、`Expired`）及 `users`、`tasks`、`cron_runs`、`idempotency_slots` 四张表。
  - `wasi.app.config`：基于 `get-env` 的运行时配置加载；生产环境默认 Fail-Closed 校验密钥长度与十六进制格式，仅在显式声明 `APP_ENV=dev` 时启用本地开发默认密钥。
  - `wasi.app.domain`：名义业务模型（`UserRole`、`UserRecord`、`TaskState`、`TaskRecord`、`AdminSummary`）、邮箱规范化、`unionid.wire` 无损列解码与 HTTP JSON 投影。
  - `wasi.app.db`：通过 `unionid.wasi`（受 `CALCIT_HTTP_UPSTREAMS` 约束的有界同步出站 HTTP）执行参数化查询、幂等回执重放、不透明游标分页、ADT `match` 状态流转与汇总统计。
  - `wasi.app.http`：基于 `calcit.web` 的完整 HTTP API、中间件栈与 `calcit wasi --entry http --world http` 入口。
  - `scripts/`：macOS 原生单命令开发进程守护脚本 `scripts/dev-up.sh` 与隔离端口双运行时端到端回归脚本 `scripts/verify-e2e-macos.sh`。
- **非职责**：
  - 不包含前端 UI 或浏览器渲染层（Web 实时前端继续由 Respo / Calcium Workflow 独立仓库承担）。
  - 不提供多节点分布式共识或 TLS 终止网关（生产环境由云原生 Ingress / Envoy / SpinKube 承担 TLS 与外部流量治理）。
- **上游契约与 Source of Truth**：
  - 编译器与 WASI HTTP 0.2 组件打包：[`calcit-lang/calcit`](https://github.com/calcit-lang/calcit) `>=0.80.5`。
  - 零导入预编译密码学、RFC 3339 日期与哈希组件（`crypto`、`date`、`hash`）：[`calcit-lang/calcit.std`](https://github.com/calcit-lang/calcit.std) `0.7.0`。
  - Web 路由、中间件与认证原语：[`calcit-lang/calcit.web`](https://github.com/calcit-lang/calcit.web) `0.1.0`。
  - `unionid` Protocol v1 客户端与 Wire 编解码：[`calcit-lang/unionid.calcit`](https://github.com/calcit-lang/unionid.calcit) `0.1.0`。
  - 数据库存储、迁移与 HTTP v1 引擎：`worktools/unionid` `0.14.0`。
  - 跨仓库职责拆分总索引参见 [calcit#549](https://github.com/calcit-lang/calcit/issues/549)。

## 架构概览

```mermaid
flowchart LR
  Client["HTTP Client / Browser"] -->|"Bearer JWT or Cookie sid"| WasiRuntime["Spin 4.4 / wasmtime serve (build/app.wasm)"]
  Cron["Cron Ticker / K8s CronJob"] -->|"X-Cron-Secret"| WasiRuntime
  subgraph ComposedComponent["Single Composed WASI 0.2 Component"]
    WasiRuntime --> Router["calcit.web Router & Middlewares"]
    Router --> StdComponents["calcit.std 0.7.0 (crypto / date / hash)"]
    Router --> UnidClient["unionid.calcit 0.1.0 (unionid.wasi)"]
  end
  UnidClient -->|"wasi:http/outgoing-handler (Bearer Token)"| UnidServer["unionid server --no-tcp (HTTP v1)"]
  UnidServer --> Redb["redb Durable ADT Ledger (db/migrations)"]
```

## 兼容矩阵

| 组件 / 运行时 | 验证版本 | 接线方式 | 状态 |
| --- | --- | --- | --- |
| Calcit CLI | `>=0.80.5` | `calcit calcit.cirru wasi --entry http --world http -o build/app.wasm` | 已验证 |
| CNCF Spin（macOS Apple Silicon 原生） | `4.4.0` | `spin up --from spin.toml`（无需 Docker / Linux VM） | 已验证 |
| Wasmtime WASI HTTP | `50.0.0` | `wasmtime serve -Scli=y build/app.wasm` | 已验证 |
| Unionid 数据库服务 | `0.14.0` | `unionid server --no-tcp --http-addr ... --http-auth-token-env ...` | 已验证 |

## macOS 原生一键启动

确保本机已安装 `calcit`（`>=0.80.5`）、`unionid`（`0.14.0+`）以及 `spin`（`4.4+`）或 `wasmtime`（`50+`）：

```bash
# 默认使用 CNCF Spin 4.4 原生启动（自动链接模块、编译 build/app.wasm、执行数据库迁移、拉起 unionid 与后台 Cron）
bash scripts/dev-up.sh

# 或切换到 wasmtime serve 运行同一份 build/app.wasm
bash scripts/dev-up.sh --runner wasmtime
```

`scripts/dev-up.sh` 捕获 `SIGINT` / `SIGTERM` / `EXIT` 信号并按序终止 Cron、WASI HTTP 运行时与 `unionid server`，确保 `data/app.redb` 文件锁干净释放。

## API 路由契约

| 方法与路径 | 鉴权守卫 | 行为摘要 |
| --- | --- | --- |
| `GET /health` | 公开 | 调用 `unionid.wasi/health` 探测数据库读写状态，并通过 `calcit.std.date.wit/to-rfc3339-utc` 输出 UTC 时间戳 |
| `POST /api/auth/register` | 公开（`admin` 需 `X-Bootstrap-Admin`） | 规范化邮箱、Argon2id 哈希密码、写入 `users`（唯一索引冲突映射 `409`），签发 HS256 JWT 与 ChaCha20-Poly1305 `HttpOnly` Cookie `sid`（`201`） |
| `POST /api/auth/login` | 公开 | 按邮箱查询用户并校验 Argon2id PHC 哈希，签发新 JWT 与加密 Cookie `sid`（`200` / `401`） |
| `POST /api/auth/logout` | 公开 | 下发 `Max-Age=0` 的 `Set-Cookie` 清除 `sid` |
| `GET /api/auth/me` | `bearer-or-cookie-auth-middleware` | 同时接受 `Authorization: Bearer <jwt>` 或 `Cookie: sid=<sealed>`，返回认证主体与数据库实时账号信息 |
| `POST /api/tasks` | `bearer-or-cookie-auth-middleware` | 创建初始状态为 `Pending` 的任务，透传 `Idempotency-Key` 至 `unionid` 持久幂等回执账本并返回 `replayed` 标记（`201`） |
| `GET /api/tasks` | `bearer-or-cookie-auth-middleware` | 基于 `unionid` `PageSpec`（`?limit=2&cursor=...`）进行稳定游标分页，解码 `TaskState` ADT 变体并附带 SHA-256 `ETag` 条件缓存（`200` / `304`） |
| `POST /api/tasks/:id/start` | `bearer-or-cookie-auth-middleware` | 在 `unionid` 内执行穷尽 `match` 状态迁移（`Pending -> Running` 递增 `attempt`）并通过 `returning` 返回更新行 |
| `POST /api/tasks/:id/complete` | `bearer-or-cookie-auth-middleware` | 在 `unionid` 内将 `Running` 任务原子迁移为 `Done {completed_at_ms}`（非 `Running` 状态返回 `409`） |
| `GET /api/admin/summary` | 双模认证 + `require-role-middleware "admin"` | 普通用户返回 `403`，管理员返回用户总数、按 `TaskState` 分组的任务统计与 `cron_runs` 汇总 |
| `POST /_internal/cron/sweep-expired` | `cron-secret-middleware`（`X-Cron-Secret`） | 常量时间校验密钥后将到期 `Pending` 任务批量迁移为 `Expired`，并以 `X-Cron-Run-Key` 幂等记录 `cron_runs` |

## 领域模型与静态配置校验示例

以下代码块可直接通过 `calcit calcit.cirru docs check-md README.md --dep ./` 静态类型检查与求值：

```cirru
ns doc.workflow-check $ :require
  wasi.app.config :refer $ build-app-config
  wasi.app.domain :refer $ TaskState normalize-email task-state->json

assert= true $ .err? $ build-app-config None None None None None None

assert= true $ .ok? $ build-app-config (Some |dev) None None None None None

assert= (Result :ok |alice@example.com) (normalize-email "|  Alice@Example.COM ")

let
    running-json $ .to-json $ task-state->json (TaskState :running 2 |spin-worker)
  assert= true $ .includes? running-json |Running
```

## 生产环境与 SpinKube / Linux 部署说明

编译生成的 `build/app.wasm` 是与操作系统和 CPU 架构无关的标准 WASI 0.2 HTTP Component（仅导入 `wasi:http/*@0.2.12`、`wasi:cli/*@0.2.12`、`wasi:clocks/*@0.2.12`、`wasi:io/*@0.2.12`、`wasi:random/*@0.2.12`），同一份 `.wasm` 产物可直接运行在 macOS 开发机与 Linux / SpinKube 集群上：

1. **Fail-Closed 密钥注入**：生产环境将 `APP_ENV` 设为 `production`（或不设置 `APP_ENV`），并通过 Spin Runtime Config / Kubernetes Secret 注入 `UNIONID_AUTH_TOKEN`、`APP_JWT_SECRET`（至少 32 字节）、`APP_COOKIE_KEY_HEX`（64 位十六进制字符串，即 32 字节密钥）与 `APP_CRON_SECRET`（至少 16 字符）。任一密钥缺失或强度不足时组件拒绝放行请求。
2. **出站白名单收敛**：在生产 `spin.toml` 中将 `allowed_outbound_hosts` 与 `CALCIT_HTTP_UPSTREAMS` 收敛至内网 `unionid` 服务端点（如 `http://unionid.internal:7879`），`unionid server` 侧必须开启 `--http-auth-token-env UNIONID_AUTH_TOKEN` 与 `--no-tcp`。
3. **外部 Cron 触发**：WASI HTTP 组件遵循按请求实例化的无状态执行模型；生产环境使用 Kubernetes `CronJob`、平台定时触发器或宿主机 `systemd` timer 定期发送携带 `X-Cron-Secret` 与确定性 `X-Cron-Run-Key` 的 `POST /_internal/cron/sweep-expired` 请求。

## 验证与端到端回归命令

```bash
# 1. 数据库 Schema、迁移链与静态查询预检
unionid project check --dir db

# 2. Snapshot 规范格式、100% 静态类型覆盖、纯函数单元测试与文档代码示例检查
calcit calcit.cirru edit format
calcit calcit.cirru --check-only --all-defs --include-tests --deny-migration-warnings
calcit calcit.cirru analyze weak-types --only coverage --summary-only
calcit calcit.cirru test --tag pure --require-match
calcit calcit.cirru docs check-md README.md --dep ./ --failures-only

# 3. 隔离临时目录 + 动态端口下同时在 Spin 4.4 与 Wasmtime 50 上执行完整 9 步端到端回归及 redb 完整性校验
bash scripts/verify-e2e-macos.sh
```

## 限制

- 本仓库作为架构参考模板不随下游业务迭代版本号，也不内置业务特定的多租户隔离策略或外部 OAuth 身份源。
- WASI HTTP 0.2 组件本身不驻留后台线程，定时清理任务需由外部调度器（本地 `scripts/dev-up.sh` ticker 或生产 CronJob）通过受 `X-Cron-Secret` 保护的 HTTP 端点触发。
- `unionid` 单实例通过 `redb` 独占文件锁保证事务与幂等回执一致性，单库写节点不支持多进程同时直接挂载同一 `.redb` 文件。
- `calcit.web` 与 `unionid.calcit` 尚未发布远端 tag 前，新克隆工作区需先通过 `scripts/link-local-modules.sh` 链接同级本地模块目录。
