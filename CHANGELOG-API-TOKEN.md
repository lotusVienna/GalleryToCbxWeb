# GTB API Token / 首次登录改造记录

基线：用户上传的 GalleryToCbxWeb.zip。

## 已修改

- 使用持久化 auth-state.json 保存密码哈希、Token 哈希和首次改密标志。
- 首次启动生成随机临时密码并写入首次启动日志一次。
- 首次登录强制修改密码。
- Token 使用 256-bit CSPRNG 生成，保存随机盐 + SHA-256 哈希。
- 下载管理页面设置中加入 Token 重新生成按钮、当前密码确认、一次性展示和复制。
- `/api/v1/*` 仅 Service Token 认证。
- 旧管理 API `/api/*` 仅 HttpOnly Cookie 认证。
- 增加 `/api/v1` 服务接口及中文使用手册。
- Compose 模板改为 staging/config 独立挂载，并使用 LAN IP 绑定。

## 未完成 / 未验证

- 未运行 dotnet build：当前执行环境没有 .NET SDK。
- 未运行 Docker build 或容器测试。
- 未进行 iStoreOS 实机测试。
- 未实现 SQLite 下载任务持久化和完整断点续传。
- 未实现 CB Server 网页配对（属于 CB Server 仓库工作）。

因此该 ZIP 是源码开发版本，不是已验收生产版本。
