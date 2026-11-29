# insmtr：自用 Arch Linux 源

自用修改版软件包的 pacman 源。GitHub Actions 每天 04:17（北京时间）用 [nvchecker](https://github.com/lilydjwg/nvchecker) 检查每个包的上游版本，有新版就在 Arch 容器里构建，发布到本仓库的 `repo` Release。

| 包 | 说明 |
|---|---|
| [magpie-gtk4](magpie-gtk4/) | archlinuxcn 的 magpie 改用 GTK 4 / WebKitGTK 6.0 构建，界面跟随屏幕刷新率（[yetone/magpie#8116](https://github.com/yetone/magpie/issues/8116)）。版本跟随 archlinuxcn。 |

## 使用

加到 `/etc/pacman.conf`，放在 `[core]` 之前或至少在 `[archlinuxcn]` 之前：同名包 pacman 取最先列出的源。

```ini
[insmtr]
SigLevel = Optional TrustAll
Server = https://github.com/invinciblesmalltree/arch-repo/releases/download/repo
```

包没有签名，来源靠 HTTPS 和 GitHub 账号保证。

## 加一个包

1. 新建目录，目录名就是包名，放 `PKGBUILD` 和补丁。
2. 在 `nvchecker.toml` 里加同名一节，写上游版本从哪里查（GitHub release、AUR、PyPI、网页正则等）。不加就只在手动改 `pkgver` 时重新构建。
3. 版本变了还要做别的事（比如同步补丁），放一个可执行的 `update.sh`，参数是新版本号。

删掉目录，下次运行就会把它从源里移除。

本次运行里新构建的包互相依赖时，被依赖的包要先发布一次。
