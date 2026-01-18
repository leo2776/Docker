# 使用 Ubuntu 22.04 作為基礎鏡像
FROM ubuntu:22.04

# 設定環境變數
ENV DEBIAN_FRONTEND=noninteractive
# 明確設定 DISPLAY 環境變數，供後續所有指令使用
ENV DISPLAY=:1

# 安裝 XFCE 桌面環境、虛擬顯示器 (Xvfb) 與網頁版 VNC (noVNC)
RUN apt-get update && \
    apt-get install -y xfce4 xfce4-goodies xvfb x11vnc novnc websockify curl && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/ /var/tmp/

# 設定 root 使用者密碼為 "frepei"
RUN echo 'root:frepei' | chpasswd

# 暴露 6080 埠號
EXPOSE 6080

# 使用單一 ENTRYPOINT 指令碼來管理所有服務的啟動
CMD ["/bin/bash", "-c", "\
    # 啟動虛擬顯示器
    Xvfb :1 -screen 0 1280x800x24 & \
    sleep 2; \
    # 啟動 XFCE 桌面會話，由於 DISPLAY 環境變數已設定，現在應該能找到螢幕
    xfce4-session & \
    # 啟動 VNC 伺服器，同樣使用 DISPLAY=:1，並使用 -auth guess 嘗試自動尋找授權檔案
    x11vnc -display :1 -nopw -auth guess -listen localhost -xkb -forever & \
    # 啟動 noVNC 網頁轉接器
    /usr/share/novnc/utils/launch.sh --vnc localhost:5900 --listen 6080"]
    
