#!/bin/bash

# ============================================================
#   Jimmy Panel · 个人专属协议管理系统
#   中文本地化安装脚本 v2.8.11
#
#   原版：3x-ui (https://github.com/MHSanaei/3x-ui)
#   本版：Jimmy Panel (你自己的GitHub仓库)
#
#   使用方法：
#   bash <(curl -sL https://raw.githubusercontent.com/你的用户名/你的仓库/main/install.sh)
# ============================================================

# 颜色定义
red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
blue='\033[0;34m'
purple='\033[0;35m'
cyan='\033[0;36m'
white='\033[0;37m'
nc='\033[0m' # No Color

# 配置变量 - 你的GitHub仓库地址
GITHUB_REPO="Jimmy-CHN/3x-ui"
GITHUB_BRANCH="main"
GITHUB_RAW="https://raw.githubusercontent.com/${GITHUB_REPO}/${GITHUB_BRANCH}"
GITHUB_API="https://api.github.com/repos/${GITHUB_REPO}"

# 安装路径
XUI_FOLDER="${XUI_MAIN_FOLDER:-/usr/local/x-ui}"
SERVICE_FILE="/etc/systemd/system/x-ui.service"
LOG_FOLDER="/var/log/x-ui"

# ============================================================
# 输出函数
# ============================================================
info()     { echo -e "${blue}[信息]${nc} $1"; }
success()  { echo -e "${green}[成功]${nc} $1"; }
warn()     { echo -e "${yellow}[警告]${nc} $1"; }
error()    { echo -e "${red}[错误]${nc} $1"; }
step()     { echo -e "${purple}[步骤]${nc} $1"; }

# ============================================================
# 欢迎界面
# ============================================================
show_welcome() {
    clear
    echo -e "${purple}╔══════════════════════════════════════════════════════════╗${nc}"
    echo -e "${purple}║                                                          ║${nc}"
    echo -e "${purple}║   ${white}🛡️  Jimmy Panel · 个人专属协议管理系统${purple}              ║${nc}"
    echo -e "${purple}║                                                          ║${nc}"
    echo -e "${purple}║   ${cyan}基于 3x-ui v2.8.11 二次开发${purple}                       ║${nc}"
    echo -e "${purple}║                                                          ║${nc}"
    echo -e "${purple}╚══════════════════════════════════════════════════════════╝${nc}"
    echo ""
}

# ============================================================
# 检查root权限
# ============================================================
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "此脚本需要 root 权限运行，请使用 sudo 或切换到 root 用户"
        exit 1
    fi
}

# ============================================================
# 检测系统环境
# ============================================================
check_system() {
    step "正在检测系统环境..."
    
    # 检测操作系统
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        RELEASE=$ID
    elif [[ -f /usr/lib/os-release ]]; then
        source /usr/lib/os-release
        RELEASE=$ID
    else
        error "无法检测操作系统类型，请联系开发者！"
        exit 1
    fi
    
    info "操作系统：$RELEASE"
    
    # 检测CPU架构
    ARCH=$(uname -m)
    case $ARCH in
        x86_64|x64|amd64) 
            XUI_ARCH="amd64"
            XRAY_ARCH="64"
            ;;
        i*86|x86) 
            XUI_ARCH="386"
            XRAY_ARCH="32"
            ;;
        aarch64|arm64|armv8*) 
            XUI_ARCH="arm64"
            XRAY_ARCH="arm64-v8a"
            ;;
        armv7*|armv7|arm) 
            XUI_ARCH="armv7"
            XRAY_ARCH="arm32-v7a"
            ;;
        armv6*) 
            XUI_ARCH="armv6"
            ;;
        s390x) 
            XUI_ARCH="s390x"
            ;;
        *) 
            error "不支持的CPU架构：$ARCH"
            exit 1
            ;;
    esac
    
    info "CPU架构：$ARCH → x-ui:$XUI_ARCH / xray:$XRAY_ARCH"
}

# ============================================================
# 安装系统依赖
# ============================================================
install_dependencies() {
    step "正在安装系统依赖..."
    
    case "${RELEASE}" in
        ubuntu|debian|armbian)
            apt-get update
            apt-get install -y curl tar tzdata socat ca-certificates openssl cron wget unzip
            ;;
        fedora|amzn|rhel|almalinux|rocky|ol)
            dnf -y update
            dnf install -y curl tar tzdata socat ca-certificates openssl wget unzip
            ;;
        centos)
            if [[ "${VERSION_ID}" =~ ^7 ]]; then
                yum -y update
                yum install -y curl tar tzdata socat ca-certificates openssl wget unzip
            else
                dnf -y update
                dnf install -y curl tar tzdata socat ca-certificates openssl wget unzip
            fi
            ;;
        arch|manjaro)
            pacman -Syu --noconfirm
            pacman -S --noconfirm curl tar tzdata socat ca-certificates openssl wget unzip
            ;;
        alpine)
            apk update
            apk add curl tar tzdata socat ca-certificates openssl wget unzip
            ;;
        *)
            apt-get update
            apt-get install -y curl tar tzdata socat ca-certificates openssl wget unzip
            ;;
    esac
    
    success "系统依赖安装完成"
}

# ============================================================
# 获取最新 Release 版本号
# ============================================================
get_latest_version() {
    # 从 GitHub API 获取最新 Release 的 tag 名称
    latest_tag=$(curl -sL "${GITHUB_API}/releases/latest" | grep -oP '"tag_name":\s*"\K[^"]+' || echo "")
    
    if [[ -z "$latest_tag" ]]; then
        # 如果 API 失败，使用默认值
        LATEST_VERSION="V2.8.11"
    else
        LATEST_VERSION="$latest_tag"
    fi
}

# ============================================================
# 下载 x-ui 主程序
# ============================================================
download_xui() {
    step "正在下载 x-ui 主程序..."
    
    # 获取最新版本
    get_latest_version
    info "最新版本：${LATEST_VERSION}"
    
    # 创建安装目录
    mkdir -p ${XUI_FOLDER}
    mkdir -p ${LOG_FOLDER}
    
    # 下载 x-ui 主程序（从你自己的 GitHub Release）
    XUI_URL="https://github.com/${GITHUB_REPO}/releases/download/${LATEST_VERSION}/x-ui-linux-amd64.tar.gz"
    
    cd /tmp
    info "下载地址：${XUI_URL}"
    
    wget -q --show-progress -O x-ui.tar.gz "${XUI_URL}" 2>&1 || {
        error "从你的 GitHub 下载失败，请检查 Release 是否正确上传"
        error "下载地址：${XUI_URL}"
        exit 1
    }
    
    tar -xzf x-ui.tar.gz
    
    # 创建 bin 目录（x-ui 程序期望的文件结构）
    mkdir -p ${XUI_FOLDER}/bin
    
    # 复制所有文件到 bin 目录
    cp ./* ${XUI_FOLDER}/bin/ 2>/dev/null || true
    
    chmod +x ${XUI_FOLDER}/bin/x-ui
    chmod +x ${XUI_FOLDER}/bin/x-ui.sh
    chmod +x ${XUI_FOLDER}/bin/xray-linux-amd64 2>/dev/null || true
    
    # 创建命令软链接（方便直接运行 x-ui 命令）
    ln -sf ${XUI_FOLDER}/bin/x-ui /usr/bin/x-ui
    ln -sf ${XUI_FOLDER}/bin/x-ui.sh /usr/bin/x-ui.sh
    
    # 清理
    cd /tmp
    rm -rf x-ui.tar.gz
    
    success "x-ui 主程序安装完成"
}

# ============================================================
# 配置 systemd 服务
# ============================================================
setup_service() {
    step "正在配置系统服务..."
    
    # 创建 systemd 服务文件
    cat > ${SERVICE_FILE} << EOF
[Unit]
Description=x-ui Service
Documentation=https://github.com/Jimmy-CHN/3x-ui
After=network.target nss-lookup.target

[Service]
Type=simple
WorkingDirectory=${XUI_FOLDER}
ExecStart=${XUI_FOLDER}/bin/x-ui
Restart=on-failure
RestartSec=5s
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable x-ui
    
    success "系统服务配置完成"
}

# ============================================================
# 配置防火墙
# ============================================================
setup_firewall() {
    step "正在配置防火墙..."
    
    # 面板端口
    PANEL_PORT=2053
    
    # 检测并开放端口
    if command -v ufw &> /dev/null; then
        ufw allow ${PANEL_PORT}/tcp
        ufw allow 2087/tcp
        success "防火墙规则已添加 (UFW)"
    elif command -v firewall-cmd &> /dev/null; then
        firewall-cmd --permanent --add-port=${PANEL_PORT}/tcp
        firewall-cmd --permanent --add-port=2087/tcp
        firewall-cmd --reload
        success "防火墙规则已添加 (firewalld)"
    elif command -v iptables &> /dev/null; then
        iptables -I INPUT -p tcp --dport ${PANEL_PORT} -j ACCEPT
        iptables -I INPUT -p tcp --dport 2087 -j ACCEPT
        success "防火墙规则已添加 (iptables)"
    else
        warn "未检测到常用防火墙，请手动开放端口 ${PANEL_PORT} 和 2087"
    fi
}

# ============================================================
# 启动服务
# ============================================================
start_service() {
    step "正在启动服务..."
    
    systemctl start x-ui
    
    # 等待服务启动
    sleep 3
    
    if systemctl is-active --quiet x-ui; then
        success "x-ui 服务启动成功"
    else
        error "x-ui 服务启动失败，请检查日志"
        journalctl -u x-ui -n 20 --no-pager
        exit 1
    fi
}

# ============================================================
# 获取服务器IP
# ============================================================
get_server_ip() {
    local ip=""
    
    # 尝试多种方式获取IP
    if command -v wget &> /dev/null; then
        ip=$(wget -qO- -t1 -T2 https://api.ipify.org 2>/dev/null)
    fi
    
    if [[ -z "$ip" ]] && command -v curl &> /dev/null; then
        ip=$(curl -s --connect-timeout 3 https://api.ipify.org 2>/dev/null)
    fi
    
    if [[ -z "$ip" ]]; then
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
    fi
    
    if [[ -z "$ip" ]]; then
        ip="你的服务器IP"
    fi
    
    echo "$ip"
}

# ============================================================
# 显示安装完成信息
# ============================================================
show_complete() {
    SERVER_IP=$(get_server_ip)
    
    clear
    echo -e "${green}╔══════════════════════════════════════════════════════════╗${nc}"
    echo -e "${green}║                                                          ║${nc}"
    echo -e "${green}║   ${white}🎉 Jimmy Panel 安装成功！${green}                            ║${nc}"
    echo -e "${green}║                                                          ║${nc}"
    echo -e "${green}╚══════════════════════════════════════════════════════════╝${nc}"
    echo ""
    echo -e "${cyan}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${nc}"
    echo -e "${yellow}📌  访问信息${nc}"
    echo -e "${cyan}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${nc}"
    echo -e "  面板地址：${green}http://${SERVER_IP}:2053${nc}"
    echo -e "  数据库地址：${green}http://${SERVER_IP}:2087${nc}"
    echo ""
    echo -e "${yellow}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${nc}"
    echo -e "${yellow}🔐  默认账号密码${nc}"
    echo -e "${cyan}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${nc}"
    echo -e "  用户名：${green}admin${nc}"
    echo -e "  密码：${green}admin${nc}"
    echo ""
    echo -e "${yellow}⚠️  重要提示${nc}"
    echo -e "  1. 请立即登录并修改默认密码！"
    echo -e "  2. 建议使用 HTTPS 访问面板（可使用面板内置功能配置）"
    echo -e "  3. 请妥善保管配置文件"
    echo ""
    echo -e "${cyan}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${nc}"
    echo -e "${purple}💡  常用命令${nc}"
    echo -e "${cyan}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${nc}"
    echo -e "  启动服务：${green}systemctl start x-ui${nc}"
    echo -e "  停止服务：${green}systemctl stop x-ui${nc}"
    echo -e "  重启服务：${green}systemctl restart x-ui${nc}"
    echo -e "  查看状态：${green}systemctl status x-ui${nc}"
    echo -e "  查看日志：${green}journalctl -u x-ui -f${nc}"
    echo -e "  管理面板：${green}x-ui${nc}"
    echo ""
}

# ============================================================
# 主安装流程
# ============================================================
main() {
    show_welcome
    
    echo -e "${yellow}即将开始安装 Jimmy Panel...${nc}"
    echo -e "${yellow}此过程需要：${nc}"
    echo -e "  - 网络连接（下载软件包）"
    echo -e "  - 约 5-10 分钟时间"
    echo -e ""
    read -p "按 Enter 键继续，或 Ctrl+C 取消..."
    
    check_root
    check_system
    install_dependencies
    download_xui
    setup_service
    setup_firewall
    start_service
    show_complete
}

# 执行主函数
main "$@"
