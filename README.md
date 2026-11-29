# magpie-gtk4

[Magpie](https://github.com/yetone/magpie) 的 Arch Linux 包：版本、源码和不自动更新补丁都跟 [archlinuxcn 的 magpie](https://github.com/archlinuxcn/repo/tree/master/archlinuxcn/magpie) 一致，只是改用 **GTK 4 + WebKitGTK 6.0** 构建，并关闭 WebKit 的 `PreferPageRenderingUpdatesNear60FPS`，让界面跟随屏幕刷新率，不再锁在 60 fps。原因和实测见 [yetone/magpie#8116](https://github.com/yetone/magpie/issues/8116)。

GitHub Actions 每天检查 archlinuxcn 的版本，有新版就构建并发布到本仓库的 `repo` Release，作为一个 pacman 仓库。

## 安装

在 `/etc/pacman.conf` 末尾加上：

```ini
[magpie-gtk4]
SigLevel = Optional TrustAll
Server = https://github.com/invinciblesmalltree/magpie-gtk4/releases/download/repo
```

然后：

```bash
sudo pacman -Sy magpie-gtk4
```

它和 `magpie` 冲突，安装时会提示移除官方包。以后 `pacman -Syu` 会正常更新它。包没有签名，只靠 HTTPS 和 GitHub 账号保证来源。

也可以自己构建：`git clone` 本仓库后运行 `makepkg -si`。

## 补丁

- `no-auto-update.patch`：取自 archlinuxcn，禁止 Magpie 自己下载更新替换 `/usr/bin/magpie`。
- `native-refresh.patch`：打在 Magpie 所用的 Wails v3 上，创建 WebView 时关闭 `PreferPageRenderingUpdatesNear60FPS`。设 `MAGPIE_KEEP_NEAR60=1` 启动可恢复 WebKit 默认，用来对比。

## 回到官方包

```bash
sudo pacman -S archlinuxcn/magpie
```
