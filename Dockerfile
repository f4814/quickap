FROM alpine:latest

RUN apk add hostapd dnsmasq supervisor envsubst iptables bash

RUN <<EOF
mkdir /data
touch /data/denied-internet-access
EOF

VOLUME /data

WORKDIR /app

COPY . .
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

ENTRYPOINT [ "sh", "./run-ap.sh" ]
