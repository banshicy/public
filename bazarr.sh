#!/bin/bash

#====================================================
# 脚本名称：仅部署 Bazarr (适配飞牛 NAS FnOS)
# 适用环境：飞牛 NAS (FnOS) 或 标准 Debian/Ubuntu
#====================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}=========================================${NC}"
echo "  飞牛 NAS 仅部署 Bazarr 脚本"
echo -e "${GREEN}=========================================${NC}"

# 1. 基础路径配置（和原脚本保持一致，适配飞牛OS）
BASE_DIR="/vol1/1000"
DOCKER_DIR="$BASE_DIR/docker"
MEDIA_DIR="$BASE_DIR/media"

# 确保以 root 执行
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}错误：请使用 root 权限执行此脚本 (sudo ./deploy_bazarr.sh)${NC}"
  exit 1
fi

echo "--- 正在建立 Bazarr 所需目录 ---"
# 仅创建 Bazarr 相关目录，避免冗余
mkdir -p "$DOCKER_DIR"/bazarr/config
mkdir -p "$MEDIA_DIR"/{downloads,movie,tv} # 保留媒体目录，适配字幕扫描
echo "✅ 目录建立完成！"

# 2. 获取用户 ID（和原脚本逻辑一致）
echo -e "\n--- 获取 PUID 和 PGID ---"
read -p "请输入 PUID (默认 1000): " PUID
PUID=${PUID:-1000}
read -p "请输入 PGID (默认 1001): " PGID
PGID=${PGID:-1001}
TZ="Asia/Shanghai"

# 3. 部署 Bazarr 函数
deploy_bazarr() {
  local app_name="bazarr"
  local app_path="$DOCKER_DIR/$app_name"
  
  echo -e "\n🛠️  正在部署: $app_name"
  
  # 创建目录（防止目录不存在）
  mkdir -p "$app_path"
  
  # Bazarr 的 docker-compose 配置（EOF 顶格，无空格）
  cat > "$app_path/docker-compose.yml" <<EOF
version: '3.5'
services:
  bazarr:
    image: lscr.io/linuxserver/bazarr:latest
    container_name: bazarr
    ports:
      - 6767:6767
    environment:
      - PUID=$PUID
      - PGID=$PGID
      - TZ=$TZ
    volumes:
      - $DOCKER_DIR/bazarr/config:/config
      - $MEDIA_DIR:/media
    restart: unless-stopped
EOF
  
  cd "$app_path"
  docker compose up -d
  
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ $app_name 启动成功！${NC}"
  else
    echo -e "${RED}❌ $app_name 启动失败，请检查 docker-compose.yml${NC}"
  fi
  cd - > /dev/null
}

# 执行 Bazarr 部署
deploy_bazarr

echo -e "\n${GREEN}--- 🎉 Bazarr 部署完成！ ---${NC}"
echo "请通过 飞牛NAS IP:6767 访问 Bazarr 配置页面"
echo -e "\n${GREEN}温馨提示：Bazarr 扫描的媒体路径为 /media，对应飞牛本地 $MEDIA_DIR${NC}"
