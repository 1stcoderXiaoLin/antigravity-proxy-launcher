# 反重力代理启动器 · Antigravity Proxy Launcher

双击启动 macOS 上的 Antigravity，并为应用及继承其环境变量的后台进程指定本机 Clash HTTP 代理，方便在关闭 TUN 时使用。

默认代理地址：`http://127.0.0.1:7897`。启动器会检查应用是否存在、是否已经运行，以及代理端口是否可以连接。

## 下载与使用

从 [Releases](https://github.com/1stcoderXiaoLin/antigravity-proxy-launcher/releases) 下载 `Antigravity-Proxy-Launcher-macOS-v1.0.0.zip`，解压得到 **反重力代理启动器.app**。

1. 将 Antigravity 安装到 `/Applications/Antigravity.app`。
2. 启动 Clash Verge 或兼容的 HTTP 代理，确认本机混合代理端口为 `7897`。
3. 保存工作，在 Antigravity 中按 `⌘Q` 完全退出。
4. 双击 **反重力代理启动器.app**，以后可将启动器拖到 Dock 使用。

已有 Antigravity 实例运行时，启动器会提示先退出。代理环境需要在应用启动时传入，正在运行的实例不会读取这次设置。

发布包使用本机临时签名（ad hoc），没有 Apple Developer ID 签名和公证。如果 macOS 阻止打开，可在确认下载来源后，按系统提示通过“系统设置 → 隐私与安全性 → 仍要打开”确认；也可以从源码自行构建。

## 代理行为

- 设置 `HTTP_PROXY`、`HTTPS_PROXY` 及其小写变量，值均为 `http://127.0.0.1:7897`。
- `NO_PROXY` 和 `no_proxy` 设置为 `localhost,127.0.0.1,::1`，供应用界面与本机后台服务直接通信。
- 变量随启动的进程传递，不写入 Shell 配置或系统代理设置。
- 启动器不修改 Clash 规则，也不自动选择代理节点。
- 端口检测通过只说明本机代理入口可连接；实际登录、模型列表及对话需要在 Antigravity 内确认。
- 后台进程是否采用这些代理变量，取决于所安装的 Antigravity 版本。

应用启动输出保存在：

```text
~/Library/Logs/Antigravity/proxy-launcher.log
```

分享日志前请检查其中是否包含账号、工作目录或请求内容。

## Clash 规则示例

将以下规则放在其他可能匹配的直连规则和 `MATCH` 前面，并将 `你的代理组` 替换成 Clash 中实际存在的代理组名称：

```yaml
# 将反重力使用的 Google API、登录、更新和产品网页请求交给指定代理组。
- DOMAIN-SUFFIX,googleapis.com,你的代理组
- DOMAIN,accounts.google.com,你的代理组
- DOMAIN-SUFFIX,antigravity.google,你的代理组
- DOMAIN-SUFFIX,gstatic.com,你的代理组
```

`googleapis.com` 和 `gstatic.com` 是共享域名，规则也会影响其他应用访问这些域名的请求。规则只决定已进入 Clash 的流量如何分流；启动器负责为应用提供代理环境。

## 从源码构建

需要 macOS 自带的 `osacompile`、`codesign`、`ditto` 和 `shasum`，不依赖第三方库。

```bash
git clone https://github.com/1stcoderXiaoLin/antigravity-proxy-launcher.git
cd antigravity-proxy-launcher
bash scripts/build.sh
```

构建结果位于 `dist/`：

- `反重力代理启动器.app`
- `Antigravity-Proxy-Launcher-macOS-v1.0.0.zip`
- `SHA256SUMS.txt`

如需使用其他代理端口，请同步修改 `src/antigravity-proxy-launcher.applescript` 中的端口检测、提示文字和代理地址，然后重新构建。

## 验证范围

已在发布机器上完成 AppleScript 编译、应用签名验证、ZIP 解压后的签名验证，并核对编译前后的启动行为一致。没有为此次发布关闭或重启用户当前的 Antigravity，也没有验证完整登录和模型对话。

本项目是独立启动工具，与 Google、Antigravity 或 Clash 项目无隶属关系。
