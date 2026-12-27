<p align="center"><img src="icon.png" alt="TinyBox" width="88"></p>

# TinyBox · 懒猫微服应用

`community.lazycat.app.tinybox` 是 [TinyBox](https://github.com/ca-x/tinybox) 的独立打包仓库。每人一个后台服务，浏览器里同时管理多个 Linux 开发实例，自带交互终端。不依赖 LightOS、Docker socket 或 `/dev/kvm`。

[下载 LPK](https://github.com/lazycat-contrib/tinybox-lzcapp/releases/latest) · [独立 Docker 部署、NSGo 和 CLI](https://github.com/ca-x/tinybox#readme) · [上游 v0.1.2 与对应源码](https://github.com/ca-x/tinybox/releases/tag/v0.1.2)

## 应用截图

| 多实例与网页终端 | 在线拉取镜像 | 实例设置 |
| --- | --- | --- |
| ![PC：切换到 Debian 实例，运行脚本并导出文件](screenshots/pc-01-terminal.png) | ![PC：选用 Ubuntu LTS 镜像和 AMD64 架构](screenshots/pc-02-online.png) | ![PC：设置账户、内存、网络和网盘](screenshots/pc-03-settings.png) |
| ![手机：终端与底部快捷键](screenshots/mobile-01-terminal.png) | ![手机：选用 Arch Linux 或填写镜像地址](screenshots/mobile-02-online.png) | ![手机：配置实例并开启自动启动](screenshots/mobile-03-settings.png) |
| [终端竖屏原图](screenshots/portrait/01-terminal.png) | [镜像竖屏原图](screenshots/portrait/02-online.png) | [设置竖屏原图](screenshots/portrait/03-settings.png) |

[打包下载截图（ZIP）](https://github.com/lazycat-contrib/tinybox-lzcapp/releases/download/v0.1.2/tinybox-screenshots-v0.1.2.zip) · 截图来自解包运行的 v0.1.2 LPK，使用模拟网关和演示数据。手机画面由 Chromium 模拟触屏设备截取。发布工具会将图片居中裁为 16:9，因此[商店配置](.github/lazycat-action.yml)引用保留完整手机画面的横版图，不直接上传竖图。

## 使用

1. 在 **x86-64** 懒猫微服（系统 1.6.3+）上通过开发者工具本地安装 `.lpk`，从自己的启动器打开。请先在测试设备验证登录和文稿挂载。首次进入控制台会弹出重启说明。点「我知道了」后，同一浏览器不再自动提示，右上角问号可随时重看。
2. 右上角 **设置 → 资源与默认值** 可改内存总预算、新建实例的镜像、内存、联网、自启和交换目录。设置会持久保存，不用重装应用。默认预算 2048 MiB，可同时分配 4 台 512 MiB 的实例，请给宿主预留额外内存。默认离线；可按实例允许访问公网 TCP 80/443。
3. **新建实例 → 在线拉取**：选择 Arch Linux（滚动版）、Ubuntu 最新稳定版、Ubuntu LTS 或 Debian stable，或直接填公开 OCI 镜像地址，如 `ubuntu:24.04`。地址可编辑，点「拉取并启动」即可。自动模式优先 ARM64、其次 AMD64，也可手动指定。AMD64 客机支持为实验性功能。离线时可用两种架构的内置 Alpine 3.23.8。
4. 在 **设置 → 资源与默认值** 填可信 Docker Hub 镜像源（例如 `public.ecr.aws/docker`），留空直连。服务端仅从公网 HTTPS 仓库匿名拉取，不需要给实例联网。**设置 → 镜像管理** 可提前拉取、查看来源和摘要或从 `docker save` / OCI `.tar` 导入。限 512 MiB 归档，需含 `/bin/sh`。仅用可信镜像，不执行 `ENTRYPOINT`。重启复用本地归档。详见[镜像说明](https://github.com/ca-x/tinybox#自定义-oci-镜像)。
5. **实例账户**：用户名和密码均可选，默认留空沿用镜像用户。填入用户名后可设置密码，只保存加盐哈希，不替代懒猫登录。启动时会恢复实例设置中的账户；终端里手动修改的密码只在本次运行期间有效。停机后可修改密码或明确清除；更换镜像或用户名不会沿用旧密码。自定义账户需要镜像提供[相应工具](https://github.com/ca-x/tinybox#实例用户名和密码)。
6. 启动后直接在网页终端开发。停机后通过实例名旁的设置按钮可换镜像、调内存和网络等。项目存于 `/workspace`，更换镜像仍保留；系统目录和临时安装的软件在关机或重启时重置。移除仅删除配置，不删除文件或复用旧目录。
7. 如果有 `/exchange`，可通过个人网盘 `TinyBox/<实例 ID>/` 与该实例交换文件。复制实例链接得到 `lzc://` 直达链接，不含密钥，不会授予权限。

## 构建

本仓库包含清单、图标、商店截图、网关测试和打包脚本。默认下载 `scripts/build.sh` 中指定提交的公开源码，校验 SHA-256，构建包含 Web 资源和许可声明的静态 Linux amd64 服务，再打包 ARM64 和 AMD64 两种 Alpine rootfs。无须私有仓库访问权限。

```sh
# Linux 构建机：Go 1.27.5、Node 24+、npm、make、curl、sha256sum
npm install -g @lazycatcloud/lzc-cli@2.0.9
npm test
lzc-cli project lint
mkdir -p dist
lzc-cli project build -o dist/tinybox.lpk
```

本地联调可设 `TINYBOX_SRC=/absolute/path/to/tinybox` 替代固定提交，已在该目录执行 `GOOS=linux GOARCH=amd64 make build` 时可再设 `TINYBOX_PREBUILT=1` 复用已有服务端。脚本会重建 `dist/content`。打包不安装、不上传。

## 发布到喵喵社区商店与官方商店

发布新版本前，同步更新 `package.yml` 版本、上游提交和摘要、发行说明及对应源码链接。推送到 `main` 后手动运行[发布工作流](.github/workflows/lazycat.yml)：

```sh
gh workflow run lazycat.yml -R lazycat-contrib/tinybox-lzcapp --ref main
```

网关测试通过后，[LazyCat GitHub Action](https://github.com/ca-x/lazycat-github-action) 默认发布到**喵喵社区商店**（配置中的 `stores.private`），并向**懒猫官方商店**提审。工作流直接使用组织 Secrets，无需在仓库中填写凭据。

- GitHub Release 已有同版 `community.lazycat.app.tinybox-v<版本>.lpk` 时，下载并核验 SHA-256 后提交原包；新版本则先构建并发布 LPK。
- [v0.1.2 首次提审](https://github.com/lazycat-contrib/tinybox-lzcapp/actions/runs/52039811989)已按[商店配置](.github/lazycat-action.yml)提交应用介绍和 PC、手机各 3 张截图。后续发布前请确认仓库中的介绍与截图仍适用于新版本。
- 两个商店各自跳过已上线的相同或更高版本。官方提审成功不代表已上架；已有版本待审时，默认流程会整体暂停。

**只补发社区商店**：在 Actions 勾选 `community_only`，或执行下面的命令。只使用 `package.yml` 当前版本对应的正式 Release，校验原包后提交下载地址与 SHA-256，再回查社区目录。缺少原包时停止，不重建、不修改 Release，也不触发官方审核。

```sh
gh workflow run lazycat.yml -R lazycat-contrib/tinybox-lzcapp --ref main -f community_only=true
```

再分发请保留[第三方许可](https://github.com/ca-x/tinybox/blob/v0.1.2/THIRD-PARTY.md)和对应源码。

## 平台边界

- `multi_instance` + `background_task`，通过 `exec://8080` 在回环地址启动。实例元数据、镜像及工作区位于 `/lzcapp/var/tinybox/<部署 UID 的 SHA-256>/`。**停服务后**备份整个目录，网盘交换文件另备份。
- `injects` 只对登录请求生效。先抹除外来凭据，再校验 `safe_uid`、部署 UID、Origin、方法与路径，最后使用 `stable_secret` 派生的独立网关密钥换取短期 HttpOnly Cookie。没有 `public_path`、通用默认密码或免验证用户头。测试用模拟 ctx 检查该逻辑，不代表已经真机部署。
- 权限为 `net.internet`（在线拉取镜像、按实例选择联网）和 `document.read/write`（网盘交换）。启动脚本只使用可写的个人文稿挂载 `/lzcapp/run/mnt/home`，不可用时不创建伪网盘目录。不向客机挂载整个网盘。
- 这里不额外暴露宿主端口或平台外的密钥入口。独立服务器及 NSGo / CLI 远程连接见上游 Docker 部署说明。
