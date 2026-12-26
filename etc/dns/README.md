# Manual DNS profiles

This directory is **not deployed by Dotbot**. It contains a manual installer and switcher for dnscrypt-proxy and dnsmasq on Arch Linux.

## Profiles

- `dnscrypt-proxy/profiles/ch.toml`: Quad9 Secure over IPv4. Add the Quad9 IPv6 server only if your IPv6 connectivity is reliable.
- `dnscrypt-proxy/profiles/fr.toml`: Scaleway France, Scaleway Amsterdam, and Cloudflare.
- Both dnscrypt profiles are complete standalone files. They preserve the enabled settings from the updated source configuration, without the example comments and unused empty sections. Bootstrap and netprobe use `1.1.1.1`; bootstrap also includes `8.8.8.8`.
- `dnsmasq/common.conf`: shared listen address, local domains, the `lab.arcturus.ch` forwarding rule, the openresolv-generated include, and `/etc/dnsmasq-resolv.conf`.
- `dnsmasq/profiles/encrypted.conf`: includes `common.conf`, ignores its resolv file with `no-resolv`, and forwards to dnscrypt-proxy on port `53000`.
- `dnsmasq/profiles/dhcp.conf`: includes `common.conf` and uses its `/etc/dnsmasq-resolv.conf` upstreams.

Explicit dnscrypt `server_names` bypass `require_*` filters, so provider filtering and logging policies must be reviewed manually.

## Install manually

From the dotfiles checkout:

```bash
sudo etc/dns/install.sh
```

The installer creates:

```text
/etc/dnscrypt-proxy/profiles/ch.toml
/etc/dnscrypt-proxy/profiles/fr.toml
/etc/dnsmasq/common.conf
/etc/dnsmasq/profiles/encrypted.conf
/etc/dnsmasq/profiles/dhcp.conf
/usr/local/sbin/dns-profile
```

It backs up these active files once, when missing:

```text
/etc/dnscrypt-proxy/dnscrypt-proxy.toml.before-profiles
/etc/dnsmasq.conf.before-profiles
```

It does not edit service units, restart services, or overwrite `/etc/dnsmasq-conf.conf` or `/etc/dnsmasq-resolv.conf`.

For a staging test that does not require root:

```bash
DESTDIR=/tmp/dns-profile-stage etc/dns/install.sh
```

## Switch profiles

```bash
sudo dns-profile ch     # Quad9 and encrypted dnsmasq upstreams
sudo dns-profile fr     # France resolvers and encrypted dnsmasq upstreams
sudo dns-profile dhcp   # DHCP resolvers; stop dnscrypt-proxy
```

The switcher copies the selected profiles over the active configuration files. The last selected configuration remains on disk after reboot.

## Service requirements

No service-unit edits are normally needed. Verify:

```bash
systemctl cat dnscrypt-proxy.service dnsmasq.service
systemctl is-enabled dnscrypt-proxy.service dnscrypt-proxy.socket dnsmasq.service
```

The switcher assumes direct service activation with the standard configuration paths. These dnscrypt profiles have non-empty `listen_addresses`, so do not combine them with socket activation. If the socket unit is enabled, use the direct service instead:

```bash
sudo systemctl disable --now dnscrypt-proxy.socket
sudo systemctl enable dnscrypt-proxy.service
sudo dns-profile ch
```

If your units use different configuration paths, adjust the units or the paths in `dns-profile` before installation.

## DHCP/captive-portal check

Before selecting `dhcp`:

```bash
cat /etc/dnsmasq-resolv.conf
```

The file must contain actual DHCP-provided upstream resolvers, not only local stubs such as `127.0.0.1`, `::1`, or `127.0.0.53`. Otherwise dnsmasq can forward queries back to itself. Fix openresolv/NetworkManager/networkd first if the file is missing or incorrect.

`dns-profile dhcp` stops dnscrypt-proxy for the current boot but does not disable it. To keep it disabled at boot:

```bash
sudo systemctl disable dnscrypt-proxy.service
```

Re-enable it before returning to an encrypted profile:

```bash
sudo systemctl enable dnscrypt-proxy.service
sudo dns-profile fr   # or: sudo dns-profile ch
```
