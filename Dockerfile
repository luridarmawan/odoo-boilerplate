# Opsional: image Odoo + dependensi Python tambahan untuk modul custom.
# Dipakai lewat docker-compose.override.yml (lihat docker-compose.override.yml.example).
ARG ODOO_VERSION=19.0
FROM odoo:${ODOO_VERSION}

USER root
# requirements.txt diambil dari build context (default: folder ini)
COPY requirements.txt /tmp/requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt
USER odoo
