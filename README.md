# Jimmy Panel · 个人专属协议管理系统

<p align="center">
  <img src="https://img.shields.io/badge/Version-2.8.11-blue" alt="Version">
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License">
  <img src="https://img.shields.io/badge/Platform-Linux-orange" alt="Platform">
</p>

## 📖 项目简介

Jimmy Panel 是基于 [3x-ui](https://github.com/MHSanaei/3x-ui) 二次开发的中文本地化版本，专为个人使用定制。

### 主要特性

- 🛡️ **完全中文界面** - 所有提示信息均为中文
- 📊 **可视化面板** - 直观的 Web 管理界面
- 🔐 **安全可靠** - 支持 SSL/TLS 加密
- 🌐 **多协议支持** - VLESS、VMess、Trojan 等
- 📱 **响应式设计** - 支持手机和电脑访问
- ⚡ **轻量高效** - 资源占用低，运行稳定

## 🚀 快速开始

### 一键安装

```bash
bash <(curl -sL https://raw.githubusercontent.com/Jimmy-CHN/3x-ui/main/install.sh)
```

安装过程会自动：
1. 检测系统环境和 CPU 架构
2. 安装必要依赖
3. 下载并配置 x-ui 主程序
4. 配置 systemd 服务
5. 开放防火墙端口

### 安装后访问

| 项目 | 地址 |
|------|------|
| 面板地址 | `http://你的服务器IP:2053` |
| 数据库地址 | `http://你的服务器IP:2087` |
| 默认用户名 | `admin` |
| 默认密码 | `admin` |

> ⚠️ **重要提示**：安装完成后请立即修改默认密码！

## 📋 常用命令

```bash
# 启动服务
systemctl start x-ui

# 停止服务
systemctl stop x-ui

# 重启服务
systemctl restart x-ui

# 查看状态
systemctl status x-ui

# 查看日志
journalctl -u x-ui -f

# 进入管理菜单
x-ui
```

## 🔧 管理功能

运行 `x-ui` 命令进入中文管理菜单：

| 选项 | 功能 |
|------|------|
| 1-5 | 服务管理（启动/停止/重启/状态/日志） |
| 6-9 | 面板配置（信息/密码/端口/设置） |
| 10-13 | SSL和更新（配置SSL/取消SSL/更新/卸载） |

## 🔒 安全配置

### 配置域名 SSL 证书

```bash
x-ui
# 选择 10 → 1 → 输入你的域名
```

### 配置 IP SSL 证书

```bash
x-ui
# 选择 10 → 2 → 按提示操作
```

## 📁 项目结构

```
jimmy-3x-ui/
├── install.sh          # 安装脚本
├── x-ui.sh            # 中文管理菜单
├── bin/
│   ├── x-ui           # 主程序
│   ├── x-ui.sh        # 原版管理脚本
│   ├── xray-linux-64  # Xray 核心
│   ├── geoip.dat      # IP数据库
│   └── geosite.dat    # 域名数据库
├── web/               # Web界面文件
├── database/          # 数据库相关
├── config/            # 配置文件示例
└── README.md          # 本文档
```

## 🔄 更新面板

```bash
x-ui
# 选择 12 更新面板
```

## 🗑️ 卸载面板

```bash
x-ui
# 选择 13 卸载面板
```

## ❓ 常见问题

### Q: 安装失败怎么办？

1. 检查网络连接
2. 确认服务器有足够权限
3. 查看错误日志：`journalctl -u x-ui -n 50`

### Q: 无法访问面板？

1. 检查防火墙：`systemctl status x-ui`
2. 确认端口开放：`firewall-cmd --list-ports`
3. 检查服务状态：`netstat -tlnp | grep 2053`

### Q: 如何修改端口？

```bash
x-ui
# 选择 8 修改面板端口
```

## 📝 配置文件位置

| 文件 | 路径 |
|------|------|
| 主程序 | `/usr/local/x-ui/x-ui` |
| 配置文件 | `/usr/local/x-ui/config.json` |
| 日志目录 | `/var/log/x-ui/` |
| Web文件 | `/usr/local/x-ui/web/` |

## 🙏 致谢

- [3x-ui](https://github.com/MHSanaei/3x-ui) - 原版项目
- [Xray-core](https://github.com/XTLS/Xray-core) - 核心引擎

## 📄 许可证

本项目基于 MIT 许可证开源，仅限个人学习使用，请勿用于非法用途。

---

**🔗 Links**

- 原版项目：https://github.com/MHSanaei/3x-ui
- Xray-core：https://github.com/XTLS/Xray-core
