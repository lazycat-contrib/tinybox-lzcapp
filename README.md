<p align="center"><img src="icon.png" alt="TinyBox" width="88"></p>

# TinyBox · 懒猫微服应用

`community.lazycat.app.tinybox` 是 [TinyBox](https://github.com/ca-x/tinybox) 的独立打包仓库。每人一个后台服务，浏览器里同时管理多个 Linux 开发实例，自带交互终端。不依赖 LightOS、Docker socket 或 `/dev/kvm`。

[下载 LPK](https://github.com/lazycat-contrib/tinybox-lzcapp/releases/latest) · [独立 Docker 部署、NSGo 和 CLI](https://github.com/ca-x/tinybox#readme) · [上游 v0.1.0 与对应源码](https://github.com/ca-x/tinybox/releases/tag/v0.1.0)

## 使用

1. 在 **x86-64** 懒猫微服（系统 1.6.3+）上通过开发者工具本地安装 `.lpk`，从自己的启动器打开。请先在测试设备验证登录和文稿挂载。
2. 右上角 **设置 → 资源与默认值** 可改内存总预算、新建实例的镜像、内存、联网、自启和交换目录。设置会持久保存，不用重装应用。默认预算 2048 MiB，可同时分配 4 台 512 MiB 的实例，请给宿主预留额外内存。默认离线；可按实例允许访问公网 TCP 80/443。
3. 默认内置 Alpine。**设置 → 镜像管理** 可导入可信的 `docker save` 或 OCI `.tar`（最大 512 MiB）。客机需要 `linux/arm64` 和可执行的 `/bin/sh`，不支持纯 amd64 客机。镜像只用作根文件系统，不执行 `ENTRYPOINT`。详见[镜像准备](https://github.com/ca-x/tinybox#自定义-oci-镜像)。
4. 新建实例，启动后在网页终端开发。通过实例名称旁的设置按钮停机后可换镜像、调内存、网络等。项目存于 `/workspace`，更换镜像仍保留；系统目录和临时安装的软件在关机或重启时重置。移除仅删除配置，不删除文件或复用旧目录。
5. 如果有 `/exchange`，可通过个人网盘 `TinyBox/<实例 ID>/` 与该实例交换文件。复制实例链接得到 `lzc://` 直达链接，不含密钥，不会授予权限。

## 构建

本仓库只包含清单、图标、网关测试和打包脚本。默认下载 `scripts/build.sh` 中指定提交的公开源码，校验 SHA-256，构建包含 Web 资源和许可声明的静态 Linux amd64 服务，再打包内置 Alpine rootfs。无须私有仓库访问权限。

```sh
# Linux 构建机：Go 1.27.5、Node 24+、npm、make、curl、sha256sum
npm install -g @lazycatcloud/lzc-cli@2.0.9
npm test
lzc-cli project lint
mkdir -p dist
lzc-cli project build -o dist/tinybox.lpk
```

本地联调可设 `TINYBOX_SRC=/absolute/path/to/tinybox` 替代固定提交，已在该目录执行 `GOOS=linux GOARCH=amd64 make build` 时可再设 `TINYBOX_PREBUILT=1` 复用已有服务端。脚本会重建 `dist/content`。打包不安装、不上传。

发布维护者需同步更新 `package.yml` 版本、上游提交和摘要、发行说明及对应源码链接。`gh workflow run lazycat.yml --ref main` 运行网关测试后用 [LazyCat GitHub Action](https://github.com/ca-x/lazycat-github-action) 构建并发布版本化的 GitHub Release 附件。两个商店均关闭，不需要配置商店凭证。再分发请保留[第三方许可](https://github.com/ca-x/tinybox/blob/v0.1.0/THIRD-PARTY.md)和对应源码。

## 平台边界

- `multi_instance` + `background_task`，通过 `exec://8080` 在回环地址启动。实例元数据、镜像及工作区位于 `/lzcapp/var/tinybox/<部署 UID 的 SHA-256>/`。**停服务后**备份整个目录，网盘交换文件另备份。
- `injects` 只对登录请求生效。先抹除外来凭据，再校验 `safe_uid`、部署 UID、Origin、方法与路径，最后使用 `stable_secret` 派生的独立网关密钥换取短期 HttpOnly Cookie。没有 `public_path`、通用默认密码或免验证用户头。测试用模拟 ctx 检查该逻辑，不代表已经真机部署。
- 权限为 `net.internet`（按实例选择联网）和 `document.read/write`（网盘交换）。启动脚本只使用可写的个人文稿挂载 `/lzcapp/run/mnt/home`，不可用时不创建伪网盘目录。不向客机挂载整个网盘。
- 这里不额外暴露宿主端口或平台外的密钥入口。独立服务器及 NSGo / CLI 远程连接见上游 Docker 部署说明。
