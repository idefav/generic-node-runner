FROM node:20-slim

# 安装下载和解压工具
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl ca-certificates tar && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 复制并配置启动脚本
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# 暴露常用的 Node.js 端口
EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
