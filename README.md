# 设备管理（Device Manager）

OpenWrt LuCI 设备管理插件：实时监控局域网设备在线/离线状态与网速，并可按设备控制联网与时段。由 clientstatus 大幅改版而来，2.0.0 起包名改为 `devicemanager` + `luci-app-devicemanager`，与上游已无兼容关系。

## 界面说明

![设备管理界面](docs/screenshot.png)

状态页顶部是设备统计卡片（总数/无线/有线/在线/离线/禁止联网），工具栏可搜索、按在线状态/联网控制/连接类型筛选，右侧是自动刷新开关、重置、刷新与状态/设置页签。表格每行一台设备：状态徽标（离线时下方小字为离线时间）、主机名（点击可改名）、MAC 地址与 IP（IP 在 MAC 下一行小字）、持续时间、连接类型、实时网速（↓ 下载 ↑ 上传同一行）、联网控制（点击切换允许/禁止）、时段设置（点击打开周一至周日时段编辑）。

## 功能

- **多源在线检测**：Conntrack、ARP 表、DHCP 租约、WiFi 关联列表、ICMP Ping 综合判定，有线/无线自动区分并显示 SSID
- **离线时间**：离线设备在状态徽标下方小字显示离线时刻（月/日 时:分）
- **实时网速**：上下行合并一列（↓ 下载 ↑ 上传），刷新间隔独立设置，默认 2 秒；基于 WiFi 字节计数与 conntrack 统计，仅供参考
- **联网控制**：一键允许/禁止设备联网，拦截挂在 prerouting 层，代理 TUN 接管流量时同样生效；禁止的是互联网访问，不断开 WiFi
- **时段设置**：每台设备按周一至周日分别设置全时段/时段/无，方向跟联网控制走——允许联网时时段内允许、时段外禁止；禁止联网时时段内禁止、时段外允许。默认全时段，支持跨夜时段（如 22:00-06:00），到点自动生效（fw4/nftables）
- **自定义主机名**：点击编辑并持久化
- **智能刷新**：页面打开时按设置间隔扫描（默认 30 秒，最低 5 秒），关闭后守护进程降频至 300 秒
- 暗色模式跟随系统，桌面与移动端响应式布局，默认启用

## 安装

从 [Releases](https://github.com/pg-go/luci-app-devicemanager/releases) 下载对应包格式的三个文件一起安装（aarch64_cortex-a53）：

- apk（25.12 系）：`apk add --allow-untrusted ./devicemanager-*.apk ./luci-app-devicemanager-*.apk ./luci-i18n-devicemanager-zh-cn-*.apk`
- ipk（24.10 系）：`opkg install ./devicemanager_*.ipk ./luci-app-devicemanager_*.ipk ./luci-i18n-devicemanager-zh-cn_*.ipk`

依赖 luci-compat，菜单不显示时先安装它。也可以用 GitHub Actions 的 build workflow 自行编译（apk + ipk 双格式）。

## 从 clientstatus 升级

新包与旧包声明冲突，安装时会自动移除旧包。首次启动会自动迁移旧配置（禁止名单、时段规则、自定义主机名、刷新间隔）并清理旧防火墙规则，无需手动处理。
