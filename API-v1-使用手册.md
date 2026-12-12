# GTB Service API v1 使用手册

## 1. 认证方式

服务 API 统一使用 HTTP Header：

```http
X-GTB-Service-Token: <GTB 管理页面生成的 Token>
```

不要把 Token 放进 URL、Cookie、浏览器前端代码或日志。服务 API 只接受 Service Token；管理 API 只接受 GTB 登录 Cookie。

## 2. 接口清单

| 方法 | 路径 | 用途 |
|---|---|---|
| GET | `/api/v1/health` | 验证 GTB 在线和 Token |
| GET | `/api/v1/info` | 服务版本接口与能力列表 |
| GET | `/api/v1/state` | 获取下载状态、配置和任务 |
| POST | `/api/v1/jobs` | 创建下载任务 |
| POST | `/api/v1/jobs/{id}/pause` | 暂停任务 |
| POST | `/api/v1/jobs/{id}/resume` | 恢复任务 |
| POST | `/api/v1/jobs/{id}/remove` | 移除任务 |
| GET | `/api/v1/settings` | 读取下载设置 |
| POST | `/api/v1/settings` | 更新下载设置 |

## 3. 示例

### 健康检查

```bash
curl -i \
  -H 'X-GTB-Service-Token: <TOKEN>' \
  http://gallerytocbx:8781/api/v1/health
```

### 创建下载任务

```bash
curl -X POST \
  -H 'Content-Type: application/json' \
  -H 'X-GTB-Service-Token: <TOKEN>' \
  -d '{"url":"https://example.invalid/gallery/123"}' \
  http://gallerytocbx:8781/api/v1/jobs
```

### 获取任务状态

```bash
curl -H 'X-GTB-Service-Token: <TOKEN>' \
  http://gallerytocbx:8781/api/v1/state
```

## 4. 状态值

现有 Job 状态：`queued`、`running`、`paused`、`waiting`、`done`、`error`。

## 5. 错误处理

- `401 Unauthorized`：Token 缺失或无效；检查 Token 是否复制完整、是否刚刚轮换。
- `400 Bad Request`：请求参数、URL 或路径不合法。
- `5xx`：GTB 内部错误；检查 `docker logs gallerytocbx`。

## 6. Token 轮换

在 GTB 管理页面「设置」中输入当前管理密码并点击「重新生成 Token」。旧 Token 立即失效。复制页面显示的新 Token，并在 CB Server 网页配对设置中更新。GTB 不提供再次读取旧 Token 的 API。
