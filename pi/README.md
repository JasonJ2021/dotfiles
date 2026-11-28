# Pi 默认插件

先[安装 Pi](https://pi.dev/)，再在本仓库根目录运行：

```sh
sh pi/install.sh
```

脚本按 [`plugins.txt`](plugins.txt) 中的列表为当前用户安装插件。每行一个 Pi 软件包来源，例如 `npm:remote-pi`；空行和以 `#` 开头的注释行会被跳过。npm 插件不固定版本，默认安装最新发布版。用 `pi list` 查看已安装的插件。

## Remote Pi

安装后重新启动 `pi`，输入 `/remote-pi` 完成首次设置。只在本机使用时可不启用 relay；如需手机连接，启用 relay 后运行 `/remote-pi pair`，使用 [Remote Pi 手机端](https://remote-pi.jacobmoura.work/#get-the-app)扫码。

## 从旧版迁移

安装脚本不会卸载已有插件。如果旧会话还在运行 Codex App Server，先在其中运行 `/codex-server stop` 并退出。用 `pi list` 确认旧插件的来源，再用 `pi remove <来源>` 移除：npm 版通常是 `npm:pi-codex-app-server`，旧脚本安装的则是 Pi 用户配置目录下的 `dotfiles-pi-codex-app-server` 本地路径。
