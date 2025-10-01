FROM n8nio/n8n:1.61.0

USER root
COPY docker/init-workflow.sh /docker-entrypoint-initn8n.d/10-import-workflow.sh
COPY n8n/workflows/keyword-quote-selection.json /docker-entrypoint-initn8n.d/workflows/keyword-quote-selection.json
COPY docker/entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint-initn8n.d/10-import-workflow.sh /docker-entrypoint.sh

USER node
ENV N8N_HOST=0.0.0.0
EXPOSE 5678
