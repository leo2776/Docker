# 1. 使用 Ubuntu 22.04 基礎鏡像
FROM ubuntu:22.04

# 2. 避免安裝過程出現互動提示
ENV DEBIAN_FRONTEND=noninteractive

# 3. 安裝 XFCE 桌面環境、虛擬顯示器 (Xvfb) 與網頁版 VNC (noVNC)
# 這裡安裝了真正的桌面環境 (xfce4)
RUN apt-get update && \
    apt-get install -y xfce4 xfce4-goodies xvfb x11vnc novnc websockify curl && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/ /var/tmp/

# 4. 設定 root 使用者密碼為 "frepei" (符合您原本的要求)
RUN echo 'root:frepei' | chpasswd

# 5. 暴露 6080 埠號 (這是網頁桌面的存取埠號)
EXPOSE 6080

# 6. 啟動桌面與網頁服務
# 這裡會啟動虛擬螢幕、XFCE 桌面程式，並透過 noVNC 轉發到網頁
CMD ["sh", "-c", "\
    Xvfb :1 -screen 0 1280x800x24 & \
    sleep 2; \
    DISPLAY=:1 xfce4-session & \
    x11vnc -display :1 -nopw -listen localhost -xkb -forever & \
    /usr/share/novnc/utils/launch.sh --vnc localhost:5900 --listen 6080"]
    
