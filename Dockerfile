# Optional: Odoo image + extra Python dependencies for custom modules.
# Used through docker-compose.override.yml (see docker-compose.override.yml.example).
ARG ODOO_VERSION=19.0
FROM odoo:${ODOO_VERSION}

USER root
# requirements.txt is taken from the build context (default: this folder)
COPY requirements.txt /tmp/requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt
USER odoo
