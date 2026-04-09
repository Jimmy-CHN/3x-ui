@echo off
chcp 65001 >nul
echo.
echo ╔══════════════════════════════════════════════════════════╗
echo ║                                                          ║
echo ║   🛡️  Jimmy Panel · GitHub 上传助手                    ║
echo ║                                                          ║
echo ╚══════════════════════════════════════════════════════════╝
echo.

:: 检查 Git 是否安装
where git >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未检测到 Git，请先安装 Git
    echo 下载地址：https://git-scm.com/download/win
    pause
    exit /b 1
)

:: 获取用户输入
echo 请按照提示完成配置：
echo.

set /p GITHUB_USER="请输入你的 GitHub 用户名: "
set /p GITHUB_REPO="请输入仓库名称 (如 jimmy-3x-ui): "
set /p GITHUB_TOKEN="请输入 Personal Access Token: "

if "%GITHUB_USER%"=="" (
    echo [错误] 用户名不能为空
    pause
    exit /b 1
)

if "%GITHUB_REPO%"=="" (
    echo [错误] 仓库名称不能为空
    pause
    exit /b 1
)

if "%GITHUB_TOKEN%"=="" (
    echo [错误] Token 不能为空
    pause
    exit /b 1
)

echo.
echo [信息] 正在创建远程仓库...
curl -s -X POST -H "Authorization: token %GITHUB_TOKEN%" ^
    -d "{\"name\":\"%GITHUB_REPO%\",\"private\":false}" ^
    "https://api.github.com/user/repos" >nul 2>&1

echo [信息] 初始化 Git 仓库...
git init
git add .
git commit -m "Initial commit: Jimmy Panel v2.8.11"

echo [信息] 添加远程仓库...
git remote remove origin >nul 2>&1
git remote add origin "https://github.com/%GITHUB_USER%/%GITHUB_REPO%.git"

echo [信息] 推送代码到 GitHub...
git branch -M main
git push -u origin main --force

if %errorlevel% equ 0 (
    echo.
    echo ╔══════════════════════════════════════════════════════════╗
    echo ║                                                          ║
    echo ║   🎉 上传成功！                                         ║
    echo ║                                                          ║
    echo ╚══════════════════════════════════════════════════════════╝
    echo.
    echo 仓库地址：https://github.com/%GITHUB_USER%/%GITHUB_REPO%
    echo.
    echo 下一步操作：
    echo 1. 访问 https://github.com/%GITHUB_USER%/%GITHUB_REPO%/releases
    echo 2. 点击 "Draft a new release"
    echo 3. Tag version 输入: V2.8.11
    echo 4. 上传 bin\x-ui-linux-amd64.tar.gz 文件
    echo 5. 点击 "Publish release"
    echo.
) else (
    echo.
    echo [错误] 上传失败，请检查 Token 权限和网络连接
)

pause
