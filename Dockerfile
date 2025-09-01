FROM ubuntu:latest
ARG USERNAME=docker
ARG TZ=Asia/Tokyo
ARG DEBIAN_FRONTEND=noninteractive
ARG HOME=/home/${USERNAME}
RUN apt-get update && apt-get upgrade -y &&\
    apt-get install -y\
    apt-utils curl wget\
    x11-apps locales fonts-migmix
RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get install -y \
        wine winetricks
RUN bash -c "apt-get install -y \
        pulseaudio \
        fonts-{takao,mona,monapo} \
        tzdata xvfb winbind \
        " && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime
# 外部ブラウザも欲しいなら。これがあっても認証のためにie8は必要
#RUN apt-get install -y software-properties-common && \
#    add-apt-repository -y ppa:mozillateam/ppa && \
#    apt-get update && apt-get install -y firefox-esr firefox-esr-locale-ja
RUN id -u 1000 >/dev/null && userdel -r $(getent passwd | awk -F: '$3 == 1000 {print $1}')
RUN useradd -m ${USERNAME} && chown ${USERNAME}:${USERNAME} ${HOME}
RUN usermod --uid 1000 ${USERNAME} &&\
    groupmod --gid 1000 ${USERNAME}
RUN localedef -f UTF-8 -i ja_JP ja_JP.UTF-8
ENV LANG="ja_JP.UTF-8" \
    LANGUAGE="ja_JP:ja" \
    LC_ALL="ja_JP.UTF-8"
USER ${USERNAME}
ENV WINEARCH=win32
RUN winetricks -q cjkfonts fakejapanese_ipamona d3dx9 && \
    winetricks settings sound=pulse
RUN before=$(stat -c '%Y' ${HOME}/.wine/user.reg) &&\
    wine reg add "HKCU\Software\Wine\X11 Driver" /v UseXRandR /t REG_SZ /d N /f && \
    wine reg add "HKCU\Software\Wine\X11 Driver" /v UseXVidMode /t REG_SZ /d N /f && \
    while [ $(stat -c '%Y' ${HOME}/.wine/user.reg) = $before ]; do sleep 1; done
WORKDIR ${HOME}
#RUN xvfb-run --auto-servernum winetricks -q kindle
RUN wget https://kindleforpc.s3.amazonaws.com/65535/KindleForPC-installer-1.40.65535.exe && \
    xvfb-run --auto-servernum wine KindleForPC-installer-1.40.65535.exe && \
    rm KindleForPC-installer-1.40.65535.exe
# 認証のためにie8越しにwine-geckoをインストール
RUN xvfb-run --auto-servernum winetricks -q ie8
CMD ["/bin/bash"]
