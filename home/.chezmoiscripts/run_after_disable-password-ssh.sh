#!/usr/bin/env bash
# Turn off ssh password logins, but only once a login key is installed, so a new machine can't lock
# you out. Checked on every apply; does nothing when it is already done.
CONF=/etc/ssh/sshd_config.d/99-disable-password-auth.conf
grep -qs '^PasswordAuthentication no' "$CONF" && exit 0

if ! grep -qsE '^[^#]*(ssh-|ecdsa-|sk-)[^ ]+ AAAA' ~/.ssh/authorized_keys; then
	echo "ssh password login left on: ~/.ssh/authorized_keys has no key yet"
	exit 0
fi

printf 'PasswordAuthentication no\n' | sudo tee "$CONF" >/dev/null
sudo chmod 644 "$CONF"
echo "Created $CONF"
if command -v systemctl &>/dev/null; then
	sudo systemctl reload sshd
elif command -v launchctl &>/dev/null; then
	sudo launchctl kickstart -k system/com.openssh.sshd
fi
exit 0
