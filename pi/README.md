# Pi

这套配置安装 `pi-codex-app-server@0.1.2`，支持可选的代理，并让手机端新对话沿用上次选用的模型。没有历史选择时，使用 Pi 的默认模型。

## 安装

先安装 Pi 1.7.x。需要 Git、npm 和支持 `http.setGlobalProxyFromEnv` 的 Node.js 24（Pi 自带的 Node 也可以）。在仓库根目录运行：

```sh
sh pi/install.sh
```

如果以前安装过 npm 版，在旧 Pi 会话中运行 `/codex-server stop` 并退出，再运行 `pi remove npm:pi-codex-app-server`，然后执行上面的安装脚本。

## 使用 Remote

1. 若需要代理，在启动 Pi **前**设置 `export PI_CODEX_PROXY=http://127.0.0.1:7890`，端口按本机配置修改。不设则不额外指定代理；改完后需重启 Pi 和后台服务。
2. 启动 `pi`，用 `/login` 选择 **OpenAI Codex**，登录你的 ChatGPT 账号。**Remote 必须使用 OpenAI Codex OAuth 登录，API Key 不可替代。**
3. 在 Pi 中运行 `/codex-server pair`，用手机上的 ChatGPT 扫码。每台新主机分别配对。

凭据、会话和运行状态只保存在本机。本配置不提供 Codex 沙箱或「替我批准」。
