# QuickAP

Docker container to quickly create an wifi AP using hostapd, dnsmasq and iptables.
Also contains a list of (opinionated) scripts to quickly manage clients and firewall rules.

## Features

* [x] hostapd
    * [x] Set SSID
    * [x] Set password
    * [x] Set interface
    * [ ] Select channel
    * [ ] Select algorithms
    * [ ] Allow extending the config through environment variables
* [x] dnsmasq
    * [x] Control DHCP Range
    * [x] Script: List all active leases
    * [ ] Allow extending the config through environment variables
* [x] Firewall
    * [x] Set upstream interface
    * [x] Control wether AP clients can be accessed from upstream
    * [x] Script: change if a AP client is allowed to access the internet
    * [ ] IPv6


## Setup

```
docker run -e AP_SSID=YOUR_SSID -e AP_PASS=YOUR_PASS --network host --privileged quickap
```

## Environment variables

| Variable | Default| Explanation |
|----------|--------|-------------|
| `AP_SSID` | - | SSID of your network |
| `AP_PASS` |- | Passphrase of your network |
| `AP_IFACE` | - | Interface used to create the AP (usually `wlan0`) |
| `AP_UPSTREAM` |- |Interface used to route traffic (usually `eth0`) |
| `AP_DHCP_RANGE` | `192.168.99.100,192.168.99.200,255.255.255.0,12h` | Range of addresses dnsmasq gives out |
| `AP_IP` | `192.168.99.1/24` | IP of the AP. Make sure that the address and subnet matches `AP_DHCP_RANGE` |
| `AP_ALLOW_EXTERNAL_ACCESS` | `0` | If `1`, AP clients can be accessed from `AP_UPSTREAM` |

## Included scripts

The container includes some scripts to make managing clients easier. All scripts can be called using

```
docker exec -it $CONTAINER $SCRIPT
```

### Listing DHCP Clients
Execution:
```
get-leases
```

Example Output:
```
Expiry (UTC)         MAC Address       IP Address      Hostname             Client ID
-------------------- ----------------- --------------- -------------------- --------------------
2025-10-07 02:29:32  ab:79:35:7d:91:81 192.168.99.145  *                    02:cb:a6:15:3d:81:f1
```

### Preventing client internet access
These scripts insert firewall rules that prevent internet traffic from/to the specified MAC address.

Execution:
```
allow-internet-access $MAC
deny-internet-access $MAC
```
