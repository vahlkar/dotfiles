#!/bin/sh
set -eu

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
destination_root=${DESTDIR:-}

if [ -z "$destination_root" ] && [ "$(id -u)" -ne 0 ]; then
    echo "Run this installer with sudo, or set DESTDIR for a staging test." >&2
    exit 1
fi

install -D -m 0644 \
    "$source_dir/dnscrypt-proxy/profiles/ch.toml" \
    "$destination_root/etc/dnscrypt-proxy/profiles/ch.toml"
install -D -m 0644 \
    "$source_dir/dnscrypt-proxy/profiles/fr.toml" \
    "$destination_root/etc/dnscrypt-proxy/profiles/fr.toml"
install -D -m 0644 \
    "$source_dir/dnsmasq/common.conf" \
    "$destination_root/etc/dnsmasq/common.conf"
install -D -m 0644 \
    "$source_dir/dnsmasq/profiles/encrypted.conf" \
    "$destination_root/etc/dnsmasq/profiles/encrypted.conf"
install -D -m 0644 \
    "$source_dir/dnsmasq/profiles/dhcp.conf" \
    "$destination_root/etc/dnsmasq/profiles/dhcp.conf"
install -D -m 0755 \
    "$source_dir/dns-profile" \
    "$destination_root/usr/local/sbin/dns-profile"

if [ -z "$destination_root" ]; then
    for target in /etc/dnscrypt-proxy/dnscrypt-proxy.toml /etc/dnsmasq.conf; do
        if [ -e "$target" ] && [ ! -e "$target.before-profiles" ]; then
            cp -a "$target" "$target.before-profiles"
        fi
    done

    cat <<'EOF'
Profiles installed. No service units were changed and no services were restarted.
Backups were created when missing:
  /etc/dnscrypt-proxy/dnscrypt-proxy.toml.before-profiles
  /etc/dnsmasq.conf.before-profiles

Activate a profile with:
  sudo dns-profile ch
  sudo dns-profile fr
  sudo dns-profile dhcp
EOF
else
    printf 'Staged profile files under %s\n' "$destination_root"
fi
