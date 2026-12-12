# GalleryToCbxWeb (GTB) — API Token / 首次初始化版本

本版本以用户提供的 `GalleryToCbxWeb.zip` 为源码基线，保留原下载管理网页、下载任务逻辑、设置页面和 Playwright/SkiaSharp 依赖，增加独立 Service Token 认证与首次登录强制改密。

## 本版本实现

- 首次启动时自动生成 20 位随机临时登录密码，并仅在首次初始化的进程标准输出显示一次（可用 `docker logs gallerytocbx` 查看首次启动日志）。
- 临时密码使用 PBKDF2-SHA256（310,000 次迭代 + 随机盐）保存，不保存明文。
- 首次登录返回 `mustChangePassword=true`，网页强制修改密码；新密码至少 12 个字符。
- Service Token 首次启动自动生成 256-bit 随机值（64 位十六进制），仅保存带随机盐的 SHA-256 哈希。
- 下载管理页面「设置」中增加重新生成 Token 按钮；要求输入当前管理密码；旧 Token 立即失效；新 Token 仅在本次响应显示一次，可复制。
- 管理网页 API（原 `/api/*`）只接受 HttpOnly Cookie。
- 服务 API（`/api/v1/*`）只接受 `X-GTB-Service-Token`，Cookie 不可替代 Token。
- `APP_PASSWORD` 和 `GTB_SERVICE_TOKEN` 不再是启动必需环境变量；认证状态保存在 `/config/auth-state.json`。

## 重要部署要求

`/config` 必须映射到持久化目录，否则容器重建后会重新初始化并生成新的临时密码和 Token。

GTB 的数据目录建议只映射自己的 staging，不要把整个宿主机 `/mnt` 挂载进 GTB。例：

```yaml
services:
  gallerytocbx:
    build: .
    container_name: gallerytocbx
    restart: unless-stopped
    ports:
      - "${GTB_LAN_BIND_IP}:8781:8781"
    environment:
      PORT: "8781"
      DATA_DIR: /staging
      CONFIG_DIR: /config
    volumes:
      - ./staging:/staging
      - ./config:/config
    shm_size: "1gb"
```

`.env` 中设置真实 iStoreOS LAN IPv4：

```dotenv
GTB_LAN_BIND_IP=192.168.1.1
```

请替换为实际 `br-lan` 地址，并在 iStoreOS 防火墙限制 8781 仅 LAN 可访问。不要为 8781 配置 WAN 端口转发或 Cloudflare Tunnel。

首次启动后查看初始化密码：

```bash
docker logs gallerytocbx
```

只在首次创建 `/config/auth-state.json` 时输出临时密码。请立即登录并修改密码。若首次启动日志丢失且临时密码未知，需按管理员密码重置流程处理；不要删除整个 config 目录，因为其中可能还有设置数据。

## API v1 使用手册

所有服务 API 必须在请求头携带：

```http
X-GTB-Service-Token: <从 GTB 管理页面生成并复制的 Token>
```

### 连接检测

`GET /api/v1/health`

### 服务信息与能力

`GET /api/v1/info`

### 当前状态与任务

`GET /api/v1/state`

响应包括 `settings`、`dataDir`、`jobs`。任务字段遵循现有 Job 模型：`id`、`url`、`gid`、`title`、`done`、`total`、`status`、`message`、`output`。

### 创建任务

`POST /api/v1/jobs`

```json
{"url":"https://example.invalid/gallery/123"}
```

### 暂停、恢复、移除

- `POST /api/v1/jobs/{id}/pause`
- `POST /api/v1/jobs/{id}/resume`
- `POST /api/v1/jobs/{id}/remove`

### 下载设置

- `GET /api/v1/settings`
- `POST /api/v1/settings`

POST 请求体示例：

```json
{
  "saveDir": "/staging",
  "minDelay": 2,
  "maxDelay": 5,
  "deleteTemp": true,
  "autoResumeMinutes": 60
}
```

`saveDir` 必须位于容器内 `DATA_DIR` 根目录之下。

### curl 示例

```bash
curl -H "X-GTB-Service-Token: $GTB_SERVICE_TOKEN" http://gallerytocbx:8781/api/v1/health
```

401 表示 Token 缺失或无效。管理网页登录 Cookie 不能调用 `/api/v1/*`；Service Token 也不能调用管理页面 API。

## 安全说明与当前限制

- Token 哈希持久化；明文只在首次生成/重新生成的响应中出现一次。服务端不会提供读取 Token 的接口。
- Token 轮换会立即使旧 Token 失效，因此 CB Server 必须立即更新保存的新 Token。
- 当前会话 Token 在进程内存中；容器重启后需要重新登录。
- 当前版本尚未实现下载任务 SQLite 持久化、完整断点续传、下载完成 Webhook、CB Server 网页配对 UI。这些不属于本次 Token/认证改动的已完成范围。
- 目前只做源码修改和静态检查；需要在有 .NET 8 SDK/Docker 的环境完成构建、API 集成测试和 iStoreOS 实机验收后，才能标记为正式通过。
