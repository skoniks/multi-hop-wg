# Multi-Hop WireGuard

This tool generates configs for wireguard with multiple servers (multi-hop). All configs are located in `./configs` dirrectory:

- **server-in.conf** - listening server config that proxies traffic to outgoing server
- **server-out.conf** - outgoing server config that exposes traffic to the world
- **peer-N.conf** - peer config where N is peer ID [2-255]

Scheme: `PEER => SERVER_IN => SERVER_OUT => WORLD`

_This tool requires `bash` and `wireguard-tools` to be installed_

## Usage on local side:

```bash
chmod +x ./generate.sh
# first run to generate server configs
bash ./generate.sh
# future runs to generate peers configs
bash ./generate.sh
```

Install `peer-N.conf` in your wireguard client

## Usage on server side:

Copy config for specific server from local `./configs/***.conf` to server\`s `/etc/wireguard/wg0.conf`, then

```bash
apt install wireguard -y
wg-quick up wg0
```

If you added new peer - update `server-in.conf` on listening server and restart wireguard

```bash
# > /etc/wireguard/wg0.conf
wg-quick down wg0
wg-quick up wg0
```

If wish to enable wireguard service

```bash
systemctl enable wg-quick@wg0
systemctl start wg-quick@wg0
```
