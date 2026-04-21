#!/bin/bash
set -e

# 检查必需的环境变量
if [ -z "$CODE_URL" ]; then
  echo "Error: CODE_URL environment variable is not set."
  exit 1
fi

if [ -z "$START_CMD" ]; then
  echo "Error: START_CMD environment variable is not set."
  exit 1
fi

echo "Starting generic node runner..."

# 处理 GitLab/GitHub 私有仓库认证 (如果有提供 Token)
CURL_OPTS="-sL"
if [ -n "$GIT_TOKEN" ]; then
  echo "Using provided Token for authentication."
  # 兼容 GitLab (PRIVATE-TOKEN) 和 GitHub (Authorization)
  CURL_OPTS="$CURL_OPTS -H \"Authorization: token $GIT_TOKEN\""
fi

echo "Downloading code archive from $CODE_URL..."
eval curl $CURL_OPTS "$CODE_URL" -o code.tar.gz

echo "Extracting code archive..."
tar -xzf code.tar.gz
rm code.tar.gz

# 动态查找 package.json
PKG_FILE=$(find . -maxdepth 2 -name "package.json" | head -n 1)

if [ -n "$PKG_FILE" ]; then
  # 找到 package.json 所在的目录
  PKG_DIR=$(dirname "$PKG_FILE")
  echo "Found package.json in $PKG_DIR. Installing dependencies..."
  # 使用 --prefix 安装依赖，不改变当前工作目录
  npm install --prefix "$PKG_DIR" --omit=dev
else
  echo "No package.json found. Skipping npm install."
fi

echo "Executing start command: $START_CMD"
# 执行启动命令 (使用 sh -c 以支持带参数的命令)
exec sh -c "$START_CMD"
