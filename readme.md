# Multi-Hop Anmezia WireGuard

This tool generates configs for wireguard with multiple servers (multi-hop). All configs are located in `./configs` dirrectory:

- **server-in.conf** - listening server config that proxies traffic to outgoing server
- **server-out.conf** - outgoing server config that exposes traffic to the world
- **peer-N.conf** - peer config where N is peer ID [2-255]

Scheme: `PEER => SERVER_IN => SERVER_OUT => WORLD`

_This tool requires `bash` and `amneziawg-tools` / `wireguard-tools` to be locally installed_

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

Copy config for specific server from local `./configs/***.conf` to server\`s `/etc/amnezia/amneziawg/awg0.conf`, then

```bash
add-apt-repository -y ppa:amnezia/ppa
apt install -y amneziawg
awg-quick up awg0
```

If you added new peer - update `server-in.conf` on listening server and restart wireguard

```bash
# > /etc/amnezia/amneziawg/awg0.conf
awg-quick down awg0
awg-quick up awg0
```

If wish to enable wireguard service

```bash
systemctl enable awg-quick@awg0
systemctl start awg-quick@awg0
```
