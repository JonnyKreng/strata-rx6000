# Strata engine image for AMD RDNA2 / RX 6000 (gfx1030/gfx1031/gfx1032).
# Built from the official Strata release components (Terminal + HIP engine + Inkling-2-Mini shape engine).

FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

ENV STRATA_COMPONENTS_DIR=/opt/strata/components \
    STRATA_INSTALL_DIR=/data/install \
    XDG_STATE_HOME=/data/state \
    XDG_CONFIG_HOME=/data/config \
    HOME=/data/home \
    PORT=8080 \
    LANG=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PYTHONNOUSERSITE=1 \
    STRATA_IN_DOCKER=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        tini ca-certificates curl \
        libgomp1 libatomic1 libnuma1 zlib1g \
        libdrm2 libdrm-amdgpu1 libelf1t64 libtinfo6 libpci3 \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/*

WORKDIR /tmp/strata-dl

RUN set -eux; \
    curl -fsSL -o control.tar.gz \
        https://github.com/Niko1221/Strata/releases/download/v0.2.35/strata-control-0.1.85-linux-x86_64.tar.gz; \
    mkdir -p /opt/strata/terminal; \
    tar -xzf control.tar.gz -C /opt/strata/terminal; \
    curl -fsSL -o engine.tar.gz \
        https://github.com/Niko1221/Strata/releases/download/v0.2.34/strata-engine-0.1.84-linux-x86_64-hip-rx6000.tar.gz; \
    mkdir -p /opt/strata/components/engine/0.1.84-linux-x86_64-hip-rx6000; \
    tar -xzf engine.tar.gz -C /opt/strata/components/engine/0.1.84-linux-x86_64-hip-rx6000; \
    curl -fsSL -o inkling.tar.gz \
        https://github.com/Niko1221/Strata/releases/download/v0.2.33/strata-inkling-0.1.83-linux-x86_64-hip-rx6000.tar.gz; \
    mkdir -p /opt/strata/components/shapes/inkling2/engine/0.1.83-linux-x86_64-hip-rx6000; \
    tar -xzf inkling.tar.gz -C /opt/strata/components/shapes/inkling2/engine/0.1.83-linux-x86_64-hip-rx6000; \
    rm -rf /tmp/strata-dl; \
    curl -fsSL -o /opt/strata/entrypoint.sh \
        https://raw.githubusercontent.com/Niko1221/Strata/v0.2.35/tools/docker/entrypoint.sh; \
    curl -fsSL -o /opt/strata/healthcheck.sh \
        https://raw.githubusercontent.com/Niko1221/Strata/v0.2.35/tools/docker/healthcheck.sh; \
    curl -fsSL -o /usr/local/bin/strata \
        https://raw.githubusercontent.com/Niko1221/Strata/v0.2.35/tools/docker/strata-wrapper.sh; \
    chmod 0755 /opt/strata/entrypoint.sh /opt/strata/healthcheck.sh /usr/local/bin/strata; \
    chmod 0755 /opt/strata/terminal/bin/strata; \
    find /opt/strata/components -maxdepth 5 -type f -name 'strata*' -exec chmod 0755 {} +; \
    test -f /opt/strata/terminal/bin/strata; \
    test -f /opt/strata/components/engine/0.1.84-linux-x86_64-hip-rx6000/engine-component.json; \
    test -f /opt/strata/components/shapes/inkling2/engine/0.1.83-linux-x86_64-hip-rx6000/engine-component.json; \
    /opt/strata/terminal/bin/strata --version

VOLUME ["/data"]
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=8s --start-period=2h --retries=3 CMD ["/opt/strata/healthcheck.sh"]

STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/strata/entrypoint.sh"]
CMD ["run"]
