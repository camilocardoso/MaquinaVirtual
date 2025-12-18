
#FROM accetto/ubuntu-vnc-xfce:${BASETAG} as stage-install
ARG BASETAG=latest
FROM accetto/xubuntu-vnc-novnc:${BASETAG} as stage-install

### Be sure to use root user
USER 0

### 'apt-get clean' runs automatically
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y \
        fonts-liberation \
        libu2f-udev \
        libvulkan1\ 
        xdg-utils\
        libnss3-tools \
        firefox \
    && rm -rf /var/lib/apt/lists/*


RUN set -xe \
    && apt-get update \
    && apt-get install python3.8 python3-pip -y

RUN python3.8 -m pip install --upgrade pip

RUN set -xe \
    && apt-get update \
    && apt-get install gnome-screenshot \
    && apt-get install apt-utils -y \
    && apt-get install scrot -y \
    && apt-get install -y default-jre\
    && apt-get install python3.8-tk python3.8-dev -y \
    && apt-get install -y libopencv-dev tesseract-ocr \
    && apt-get install -y xdotool wmctrl \
    && python3.8 -m pip  install opencv-python \
    && apt-get install git -y \
    && python3.8 -m pip install pymongo \
    && python3.8 -m pip install Pillow \
    && python3.8 -m pip install pymysql \
    && python3.8 -m pip install pyautogui \
    && python3.8 -m pip install xlsxwriter \
    && python3.8 -m pip install pika \
    && python3.8 -m pip install weasyprint \
    && python3.8 -m pip install lxml \
    && python3.8 -m pip install pynput \
    && python3.8 -m pip install mysql.connector\
    && python3.8 -m pip install mysql-connector-python\
    && python3.8 -m pip install pyperclip \
    && python3.8 -m pip install opencv-python\
    && python3.8 -m pip install tesseract\
    && python3.8 -m pip install selenium \
    && python3.8 -m pip install wmctrl\
    && apt-get install -y libcurl4-nss-dev libssl-dev \
    && apt-get install -y tor \
    && apt-get install iptables -y \
    && apt-get -y autoremove \
    && apt-get install xsel -y \
    && apt-get install xclip -y


RUN rm -rf /var/lib/apt/lists/*
RUN echo "CHROMIUM_FLAGS='--no-sandbox --disable-gpu --user-data-dir --window-size=${VNC_RESOLUTION%x*},${VNC_RESOLUTION#*x} --window-position=0,0'" > ${HOME}/.chromium-browser.init
FROM stage-install as stage-config

### Arguments can be provided during build
ARG ARG_VNC_USER

ENV VNC_USER=${ARG_VNC_USER:-headless:headless}

WORKDIR ${HOME}
SHELL ["/bin/bash", "-c"]


FROM stage-config as stage-final

### Arguments can be provided during build
ARG ARG_REFRESHED_AT
ARG ARG_VCS_REF
ARG ARG_VERSION_STICKER
ARG ARG_VNC_BLACKLIST_THRESHOLD
ARG ARG_VNC_BLACKLIST_TIMEOUT
ARG ARG_VNC_RESOLUTION

LABEL \
    any.accetto.description="Headless Ubuntu VNC/noVNC container with Xfce desktop and Chromium Browser" \
    any.accetto.display-name="Headless Ubuntu/Xfce VNC/noVNC container with Firefox and Chromium" \
    any.accetto.tags="ubuntu, xfce, vnc, novnc, chromium" \
    version-sticker="${ARG_VERSION_STICKER}" \
    org.label-schema.vcs-ref="${ARG_VCS_REF}" \
    org.label-schema.vcs-url="https://github.com/accetto/ubuntu-vnc-xfce-chromium"

ENV \
    REFRESHED_AT=${ARG_REFRESHED_AT} \
    VERSION_STICKER=${ARG_VERSION_STICKER} \
    VNC_BLACKLIST_THRESHOLD=${ARG_VNC_BLACKLIST_THRESHOLD:-20} \
    VNC_BLACKLIST_TIMEOUT=${ARG_VNC_BLACKLIST_TIMEOUT:-0} \
    VNC_RESOLUTION=${ARG_VNC_RESOLUTION:-1600x900}  \
    VNC_PW=${VNC_PW}



### Fix permissions
RUN \
    chmod a+wx "${STARTUPDIR}"/version_sticker.sh \
    && "${STARTUPDIR}"/set_user_permissions.sh "${STARTUPDIR}" "${HOME}"

### Switch to non-root user
USER ${VNC_USER}

### Issue #7 (base): Mitigating problems with foreground mode
WORKDIR ${STARTUPDIR}

USER 0

##INDEX HTML##
RUN cp /usr/share/usr/local/share/noVNCdim/vnc.html /usr/share/usr/local/share/noVNCdim/index.html

###CHROME DRIVER####
RUN mkdir /opt/drivers && mkdir -p /code
RUN wget -P /opt/drivers https://chromedriver.storage.googleapis.com/93.0.4577.15/chromedriver_linux64.zip
RUN unzip /opt/drivers/chromedriver_linux64.zip



#RUN mkdir /code
RUN git config --global http.sslverify "false"

#### CLONE PROJECT ###
COPY . /code/nfe