FROM grafana/grafana:13.3.2

COPY dashboards/ /var/lib/grafana/dashboards/
COPY provisioning/dashboards/ /etc/grafana/provisioning/dashboards/
COPY cloud/infinity.yml /etc/grafana/provisioning/datasources/infinity.yml

ENV GF_PLUGINS_PREINSTALL_SYNC=yesoreyeram-infinity-datasource
ENV GF_DASHBOARDS_DEFAULT_HOME_DASHBOARD_PATH=/var/lib/grafana/dashboards/indicadores.json

ENV GF_SERVER_HTTP_ADDR=0.0.0.0
ENV GF_SERVER_HTTP_PORT=10000

ENV GF_AUTH_ANONYMOUS_ENABLED=true
ENV GF_AUTH_ANONYMOUS_ORG_ROLE=Viewer
ENV GF_AUTH_DISABLE_LOGIN_FORM=true
ENV GF_USERS_ALLOW_SIGN_UP=false
ENV GF_SECURITY_COOKIE_SECURE=true
ENV GF_AUTH_BASIC_ENABLED=false
ENV GF_ANALYTICS_REPORTING_ENABLED=false

EXPOSE 10000

# Imagen de Grafana para despliegue en la nube
