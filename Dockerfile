# Optional: Odoo image + extra Python dependencies for custom modules.
# Used through docker-compose.override.yml (see docker-compose.override.yml.example).
ARG ODOO_VERSION=19.0
FROM odoo:${ODOO_VERSION}

# Optional extra system packages (space separated), e.g. "git" when
# requirements.txt installs packages from git repositories.
ARG APT_PACKAGES=""

USER root
RUN if [ -n "$APT_PACKAGES" ]; then \
        apt-get update \
        && apt-get install -y --no-install-recommends $APT_PACKAGES \
        && rm -rf /var/lib/apt/lists/*; \
    fi
# requirements.txt is taken from the build context (default: this folder)
COPY requirements.txt /tmp/requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt
USER odoo
