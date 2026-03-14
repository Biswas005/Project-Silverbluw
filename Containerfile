ARG FEDORA_VERSION=44
ARG AOCC_RPM_URL=""
ARG AOCC_RPM_SHA256=""
FROM quay.io/fedora-ostree-desktops/silverblue:${FEDORA_VERSION}

ARG AOCC_RPM_URL
ARG AOCC_RPM_SHA256
ENV AOCC_RPM_URL=${AOCC_RPM_URL}
ENV AOCC_RPM_SHA256=${AOCC_RPM_SHA256}

USER root

COPY config/repos/*.repo /etc/yum.repos.d/
COPY config/rpmfusion/*.rpm /tmp/rpmfusion/
COPY config/packages/base-packages.txt /tmp/base-packages.txt
COPY config/packages/remove-packages.txt /tmp/remove-packages.txt
COPY config/packages/nvidia-packages.txt /tmp/nvidia-packages.txt
COPY branding/os-release /usr/lib/os-release
COPY branding/fedora-release-identities /etc/fedora-release-identities
COPY branding/mydistro-logo.png /usr/share/pixmaps/fedora-logo.png
COPY branding/mydistro-symbolic.svg /usr/share/icons/hicolor/scalable/apps/distributor-logo.svg
COPY systemd/custom-rustup-firstboot.service /usr/lib/systemd/system/custom-rustup-firstboot.service
COPY systemd/custom-rustup-firstboot.sh /usr/local/sbin/custom-rustup-firstboot.sh
COPY scripts/install-appimage-localsend.sh /usr/local/sbin/install-appimage-localsend.sh
COPY scripts/install-homebrew.sh /usr/local/sbin/install-homebrew.sh
COPY scripts/install-aocc.sh /usr/local/sbin/install-aocc.sh
COPY scripts/install-native-stack.sh /usr/local/sbin/install-native-stack.sh
COPY scripts/install-custom-kernel.sh /usr/local/sbin/install-custom-kernel.sh
COPY scripts/postprocess-branding.sh /usr/local/sbin/postprocess-branding.sh
COPY local-kernel-repo/ /tmp/local-kernel-repo/
COPY hacks/99-mydistro-defaults.sh /etc/profile.d/99-mydistro-defaults.sh

RUN chmod +x /usr/local/sbin/custom-rustup-firstboot.sh \
    /usr/local/sbin/install-appimage-localsend.sh \
    /usr/local/sbin/install-homebrew.sh \
    /usr/local/sbin/install-aocc.sh \
    /usr/local/sbin/install-native-stack.sh \
    /usr/local/sbin/install-custom-kernel.sh \
    /usr/local/sbin/postprocess-branding.sh

# Enable RPM Fusion release packages staged in the repo.
RUN rpm-ostree install /tmp/rpmfusion/*.rpm

# Remove packages you explicitly do not want.
RUN xargs -a /tmp/remove-packages.txt rpm-ostree override remove

# Install the requested native software stack.
RUN xargs -a /tmp/base-packages.txt rpm-ostree install
RUN xargs -a /tmp/nvidia-packages.txt rpm-ostree install

# Native stack extras that are easier to handle procedurally.
RUN /usr/local/sbin/install-native-stack.sh
RUN /usr/local/sbin/install-custom-kernel.sh
RUN /usr/local/sbin/install-appimage-localsend.sh
RUN /usr/local/sbin/install-homebrew.sh
RUN /usr/local/sbin/install-aocc.sh || true
RUN /usr/local/sbin/postprocess-branding.sh

RUN systemctl enable flatpak-system-helper.service \
    && systemctl enable custom-rustup-firstboot.service \
    && systemctl enable cockpit.socket

# Default to graphical target.
RUN systemctl set-default graphical.target

# bootc / ostree finalize
RUN bootc container lint
RUN ostree container commit
