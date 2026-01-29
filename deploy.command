#!/bin/bash

# 脚本名称：deploy.command
# 功能：部署五行城市测验项目到服务器

# 显示欢迎信息
echo "========================================"
echo "   五行城市测验项目部署脚本"
echo "========================================"

# 进入脚本所在目录
cd "$(dirname "$0")"

# 显示当前目录
echo "当前目录：$(pwd)"

# Git 仓库信息
GIT_REPO="https://github.com/honghuiying0720-lang/cititest.git"
REMOTE_PATH="root@8.134.98.247:/www/wwwroot/xindeh.xyz/citytest/"
SERVER_PASSWORD="87368890Hxd"

# Git 操作
echo "========================================"
echo "   Git 操作"
echo "========================================"

# 初始化 git（如果是新仓库）
if [ ! -d .git ]; then
    echo "初始化 Git 仓库..."
    git init
    git remote add origin "$GIT_REPO"
else
    echo "更新远程仓库地址..."
    git remote set-url origin "$GIT_REPO"
fi

# 检查 Git 状态
echo "检查 Git 状态..."
git status

# 添加所有更改到暂存区
echo "添加更改到暂存区..."
git add .

# 使用默认提交信息
echo "提交更改..."
git commit -m "更新项目: $(date '+%Y-%m-%d %H:%M:%S')"

# 推送到远程仓库
echo "推送到远程仓库..."
git push -u origin main

# 检查 Git 操作是否成功
if [ $? -eq 0 ]; then
    echo "✅ Git 操作成功！"
else
    echo "❌ Git 操作失败，请检查 Git 仓库配置"
    echo ""
    echo "按回车键退出..."
    read -r
    exit 1
fi

# 上传文件到服务器
echo "========================================"
echo "   上传文件到服务器"
echo "========================================"
echo "正在上传文件到服务器..."
echo "正在执行: scp index.html $REMOTE_PATH"

# 使用 expect 自动输入密码
if command -v expect &> /dev/null; then
    expect << EOF
    spawn scp index.html $REMOTE_PATH
    expect "password:" {
        send "$SERVER_PASSWORD\r"
    }
    expect eof
EOF
    UPLOAD_STATUS=$?
else
    # 如果没有安装 expect，使用手动输入方式
    echo "系统未安装 expect 命令，请手动输入密码..."
    scp index.html "$REMOTE_PATH"
    UPLOAD_STATUS=$?
fi

# 检查上传是否成功
if [ "$UPLOAD_STATUS" = "0" ] || [ -z "$UPLOAD_STATUS" ]; then
    echo "✅ 上传成功！"
    echo "========================================"
    echo "   部署完成！"
    echo "   请访问 https://xindeh.xyz/citytest/ 查看更新"
    echo "========================================"
else
    echo "❌ 上传失败，请检查服务器连接和密码"
    echo ""
    echo "按回车键退出..."
    read -r
    exit 1
fi
