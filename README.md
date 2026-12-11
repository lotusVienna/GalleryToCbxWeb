# GalleryToCbxWeb (GTB)

独立的 .NET 8 + Playwright 画廊下载服务，保留独立下载管理网页和原登录系统。CBWeb 是日常统一入口，也可以通过 Docker 内部网络调用 GTB API。

## 访问方式

- GTB 管理网页：`http://<iStoreOS-LAN-IP>:8781/`，仅绑定到配置的 LAN IPv4 地址。
- 登录：使用 `APP_PASSWORD` 配置的密码；服务端签发 HttpOnly `gtb_auth` Cookie，默认有效期 12 小时。
- CBWeb 后端 API：通过 Docker 网络访问 `http://gtb:8781`，请求携带 `X-GTB-Service-Token`。
- `APP_PASSWORD` 与 `GTB_SERVICE_TOKEN` 是两套独立凭据。不要把 Service Token 放进浏览器代码。
- `/health` 仅用于容器健康检查；其它 `/api/*` 路由要求有效的登录 Cookie 或 Service Token。

## API

- `GET /health`
- `POST /api/login`、`POST /api/logout`
- `GET /api/state`
- `POST /api/jobs`
- `POST /api/jobs/{id}/pause`、`resume`、`remove`
- `POST /api/settings`
- `GET /api/dirs`、`POST /api/mkdir`

## 环境变量

- `APP_PASSWORD`：GTB 管理网页登录密码，必须设置。
- `GTB_SERVICE_TOKEN`：CBWeb 与 GTB 之间的随机服务密钥，至少 32 字符。
- `DATA_DIR=/staging`：任务输出与断点工作目录。
- `CONFIG_DIR=/config`：下载设置目录。
- `PORT=8781`。

## 网络安全

Compose 使用 `GTB_LAN_BIND_IP` 将宿主机 8781 端口绑定到 iStoreOS 的 LAN 地址，而不是 `0.0.0.0`。请勿配置 WAN 地址、路由器端口转发或 Cloudflare Tunnel 到该端口。还应在 iStoreOS 防火墙中限制 8781 仅允许可信 LAN 网段访问。

GTB 仅写入 staging 和 config volumes，不直接挂载正式漫画库。
