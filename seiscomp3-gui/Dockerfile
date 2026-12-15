FROM debian:11-slim

LABEL org.opencontainers.image.authors="boissier@ipgp.fr"
LABEL version="1.0"
LABEL description="Docker image running SeisComP3 version jakarta-2020.330.08 on Debian 11."

## Environment variables

# Directories
ENV WORK_DIR=/home/sysop/
ENV INSTALL_DIR=/opt/seiscomp3
ENV CFG_LOG_DIR=/home/sysop/.seiscomp3
# Set system to non-interactive during build only
ARG DEBIAN_FRONTEND=noninteractive
# NOT SURE IF USEFUL => ASK F. MASSIN
#ENV INITRD=No
# Simulate a chroot environment
ENV FAKE_CHROOT=1
# Setup sysop's user and group id
ENV USER_ID=1000
ENV GROUP_ID=1000
# Ensures that the OpenGL graphics library will not try to direct access GPU in the container
ENV LIBGL_ALWAYS_INDIRECT=1

WORKDIR $WORK_DIR

## Switch to Debian Archive for Bullseye (EOL)
RUN sed -i 's|deb.debian.org|archive.debian.org|g' /etc/apt/sources.list && \
    sed -i 's|security.debian.org|archive.debian.org/debian-security|g' /etc/apt/sources.list 

## System upgrade and packages install

RUN apt-get update \
    && apt-get dist-upgrade -y --no-install-recommends \
    # Install generic tools
    && apt-get install -y \
        openssh-server \
        openssl \
        libssl-dev \
        net-tools \
        python3 \
        sudo \
        wget \
        vim \
        git \
        # Gempa SeisComP3 dependencies
        libpython3.9 \
        lsb-release \
        # Useful for X11 forwarding
        mesa-utils \
        libgl1-mesa-glx \
    # Cleanup
    && apt-get autoremove -y --purge \
    && apt-get clean 

## Setup ssh access

RUN mkdir /var/run/sshd \
    # Generate SSH host keys 
    && ssh-keygen -A \
    && sed -i'' -e's/^#X11UseLocalhost yes$/X11UseLocalhost no/' /etc/ssh/sshd_config \
    && sed -i'' -e's/^#AllowAgentForwarding yes$/AllowAgentForwarding yes/' /etc/ssh/sshd_config \
    && sed -i'' -e's/^#PermitRootLogin prohibit-password$/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i'' -e's/^#PasswordAuthentication yes$/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i'' -e's/^#PermitEmptyPasswords no$/PermitEmptyPasswords yes/' /etc/ssh/sshd_config \
    && sed -i'' -e's/^UsePAM yes/UsePAM no/' /etc/ssh/sshd_config \
    # SSH login fix. Otherwise user is kicked off after login
    && sed 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' -i /etc/pam.d/sshd

# Expose SSH TCP port
EXPOSE 22

## Users and groups

# Create sysop user and group
RUN groupadd --gid $GROUP_ID -r sysop \
    && useradd -m -s /bin/bash --uid $USER_ID -r -g sysop sysop \
    # No password for sysop
    && passwd -d sysop \
    # Set root password to 'password'
    && echo 'root:password' | chpasswd \
    # Add sysop to sudoers
    && echo 'sysop ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/sysop \
    && chmod 0440 /etc/sudoers.d/sysop

## Directories

RUN mkdir -p $CFG_LOG_DIR \
    && mkdir $CFG_LOG_DIR/log \
    && chown -R sysop:sysop /home/sysop \
    && mkdir -p $INSTALL_DIR \
    && chown -R sysop:sysop $INSTALL_DIR \
    && chmod g+w $INSTALL_DIR

USER sysop

## Install GSM
RUN wget https://www.seiscomp.de/seiscomp3/downloader/seiscomp3-jakarta-2020.330.08-debian11-x86_64.tar.gz \
    && tar xvfzC seiscomp3-jakarta-2020.330.08-debian11-x86_64.tar.gz $INSTALL_DIR/../

## Copy Debian-11 dependencies (missing in compiled binaries)
RUN mkdir $INSTALL_DIR/share/deps/debian/11/
COPY debian-11-deps/*.sh $INSTALL_DIR/share/deps/debian/11/


## Install SeisComP3 deps
RUN sed -i 's;apt;apt -y;' $INSTALL_DIR/share/deps/*/*/install-*.sh \
    && $INSTALL_DIR/bin/seiscomp install-deps base gui

## SeisComP environment configuration
RUN $INSTALL_DIR/bin/seiscomp print env >> /home/sysop/.profile

## TODO : monter le volume local de conf et log vers .seiscomp 

# Copy user-defined configuration files
#COPY ./seiscomp/etc/* $INSTALL_DIR/etc/
#RUN find $INSTALL_DIR/etc/ -type f -name "*.cfg" -print0 | xargs -0 sudo chmod 644 \
#    && find $INSTALL_DIR/etc/ -type f -name "*.cfg" -print0 | xargs -0 sudo chown sysop:sysop

# Start sshd in foreground - useful for "detached" mode
CMD sudo /usr/sbin/sshd -D

## Build :
# docker build -t seiscomp-version6:latest .
## Lancer le conteneur en arrière plan
# docker run -d -p 2222:22 \
#            -v /HOST/PATH/TO/seiscomp/share/nll:/INSTALL_DIR/share/nll \
#            -v /HOST/PATH/TO/seiscomp/share/maps/OCMap:/INSTALL_DIR/share/maps/OCMap \
#            -v /HOST/PATH/TO/.seiscomp/:/HOME/.seiscomp \
#            --name scolv seiscomp-version6:latest
