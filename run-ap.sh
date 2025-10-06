#!/bin/sh

set -x

#########################################################################
# Check if all required environment variables are set and load defaults #
#########################################################################
if [[ ! -n "${AP_SSID}" ]]
then
	echo "AP_SSID environment variable not set"
	exit 1
fi

if [[ ! -n "${AP_IFACE}" ]]
then
	echo "AP_IFACE environment vairable not set"
	exit 1
fi

if [[ ! -n "${AP_PASS}" ]]
then
	echo "AP_PASS environment vairable not set"
	exit 1
fi

if [[ ! -n "${AP_UPSTREAM}" ]]
then
	echo "AP_UPSTREAM environment vairable not set"
	exit 1
fi

if [[ ! -n "${AP_DHCP_RANGE}" ]]
then
	export AP_DHCP_RANGE="192.168.99.100,192.168.99.200,255.255.255.0,12h"
fi

if [[ ! -n "${AP_IP}" ]]
then
	export AP_IP="192.168.99.1/24"
fi

if [[ ! -n "${AP_ALLOW_EXTERNAL_ACCESS}" ]]
then
	export AP_ALLOW_EXTERNAL_ACCESS=0
fi

#######################
# Create Config Files #
#######################
cat ./hostapd.conf | envsubst > /etc/hostapd/hostapd.conf
cat ./dnsmasq.conf | envsubst > /etc/dnsmasq.conf


########################################
# Setup Rfkill, interface and firewall #
########################################
rfkill unblock wlan

ip addr add $AP_IP dev $AP_IFACE

iptables -I DOCKER-USER -i src_if -o dst_if -j ACCEPT
iptables -t nat -A POSTROUTING -o $AP_UPSTREAM -j MASQUERADE

if [ "$AP_ALLOW_EXTERNAL_ACCESS" = "1" ]
then
	iptables -A FORWARD -i $AP_UPSTREAM -o $AP_IFACE -j ACCEPT
fi
iptables -A FORWARD -i $AP_UPSTREAM -o $AP_IFACE -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A FORWARD -i $AP_IFACE -o $AP_UPSTREAM -j ACCEPT

while read mac; do
	iptables -t mangle -A PREROUTING -m mac --mac-source $mac -j MARK --set-mark 56
done </data/denied-internet-access

iptables -t nat -I POSTROUTING -m mark --mark 56 -j RETURN

###################
# Run Supervisord #
###################
trap 'kill -TERM "$child" 2>/dev/null' SIGTERM SIGINT

supervisord &

child=$!
wait "$child"
wait "$child"

############
# Teardown #
############
ip addr del $AP_IP dev $AP_IFACE

iptables -I DOCKER-USER -i src_if -o dst_if -j ACCEPT

iptables -t nat -D POSTROUTING -o $AP_UPSTREAM -j MASQUERADE

if [ "$AP_ALLOW_EXTERNAL_ACCESS" = "1" ]
then

	iptables -D FORWARD -i $AP_UPSTREAM -o $AP_IFACE -j ACCEPT
fi
iptables -D FORWARD -i $AP_UPSTREAM -o $AP_IFACE -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -D FORWARD -i $AP_IFACE -o $AP_UPSTREAM -j ACCEPT

while read mac; do
	iptables -t mangle -D PREROUTING -m mac --mac-source $mac -j MARK --set-mark 56
done </data/denied-internet-access

iptables -t nat -D POSTROUTING -m mark --mark 56 -j RETURN
