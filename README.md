# fnOS iVentoy（fnos-iventoy，非官方原生 FPK 封装）

在飞牛 fnOS 上以**原生方式**运行 iVentoy 1.0.52 的 FPK 应用，不使用 Docker。PXE 服务和 ISO 镜像都在 fnOS 本机，不再需要 dev2 挂载 fnOS 的镜像目录。

## 工作原理

- `app/iventoy/`：iVentoy 1.0.52 Linux x86_64 免费版（闭源，仅限非商业个人使用，许可证见 `app/iventoy/doc/EULA_CN.txt`）；不随仓库提交，通过 `./scripts/fetch-iventoy.sh` 从官方发布页下载。
- 应用以 `run-as: root` 运行（iVentoy 需要监听 67/69 端口并进行底层挂载操作）。
- 访问端口可配置：安装时或应用设置里修改 `wizard_access_port`（默认 26000）。iVentoy 内部管理端口固定为 26000；填写其他端口时，应用自动用 `socat` 在自定义端口转发到 `127.0.0.1:26000`，桌面入口端口也会随配置更新。
- `cmd/main` 负责启停：
  - 启动前在 `${TRIM_PKGVAR}/runtime` 准备软链接：`data/log/user` 指向持久化目录，`iso` 指向用户在 **应用设置 → 授权目录** 中授权的文件夹（读取 `TRIM_DATA_ACCESSIBLE_PATHS`），`lib/driver` 指向应用安装目录。
  - 调用 iVentoy 的 `./iventoy.sh -R start`，并检查 `/var/run/iventoy.pid` 确认进程存活。
- `AUTO_START_PXE` 由 `-R` 自动启动：首次安装时 `config.dat` 不存在，iVentoy 会自动退回 WebUI 手动启动；在 WebUI 配置 ProxyNet 并启动 PXE 后，以后重启会自动恢复。
- 数据目录：
  - `${TRIM_PKGVAR}/data`：WebUI 配置、授权状态（持久化）
  - `${TRIM_PKGVAR}/log`：iVentoy 日志
  - `${TRIM_PKGVAR}/user`：用户数据
  - `${TRIM_PKGVAR}/runtime`：运行时软链接工作目录

## 从源码构建

仓库不包含 iVentoy 二进制（遵循 iVentoy 的 EULA，不随仓库分发）。构建前先下载官方免费版：

```bash
./scripts/fetch-iventoy.sh
```


```bash
# macOS ARM64 版 fnpack 可在 https://developer.fnnas.com/docs/cli/fnpack 下载
./fnpack build --nosign
```

生成的 `iventoy.fpk` 可直接在 fnOS 应用中心手动安装，或：

```bash
# 在 fnOS 上
sudo appcenter-cli install-fpk fnos-iventoy.fpk
```

## 安装后首次配置（重要）

1. 打开 fnOS 应用中心 → **iVentoy** → **应用设置** → **授权目录**，添加存放 ISO 镜像的文件夹（例如 `/vol4/1000/public/image`，即共享目录 `public/image`），保存后启动应用。
2. 打开桌面 **fnOS iVentoy**（WebUI：`http://192.168.31.16:26000`）。
3. 进入 **参数配置**：
   - DHCP 服务器模式选择 **ProxyNet**（与路由器 `192.168.31.2` 的 DHCP 共存，不抢 IP）。
   - PXE 服务器 IP 选择 `192.168.31.16`（不要选第二个网卡 `192.168.31.17`，避免重复响应）。
   - 保存配置后，点击启动 PXE 服务。
4. 客户端机器设置为从网卡（PXE/UEFI Network Boot）启动即可看到 ISO 菜单。

## 注意事项

- `run-as: root` 一般只允许本地手动安装，不适用于应用商店公开发布审核。
- 免费版禁止商业用途，最多 20 个客户端；如需商业使用或解除限制，请向 iVentoy 作者购买专业版。
- 当前只包含 x86_64 版本；ARM 设备需要替换对应架构的 iVentoy。
- 修改 ISO 目录：在应用设置的“授权目录”里调整路径并保存，应用会自动重启并重新扫描 ISO；如未自动生效，手动停止再启动应用即可。若授权多个目录，iVentoy 使用其中第一个存在的目录。
