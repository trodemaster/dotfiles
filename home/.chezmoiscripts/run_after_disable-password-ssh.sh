#!/usr/bin/env bash
# Turn off ssh password logins, but only once a login key is installed, so a new machine can't lock
# you out. Checked on every apply; does nothing when it is already done.
CONF=/etc/ssh/sshd_config.d/99-disable-password-auth.conf
[ -d "${CONF%/*}" ] || exit 0 # no ssh server here
grep -qs '^PasswordAuthentication no' "$CONF" && exit 0

if ! grep -qsE '^[^#]*(ssh-|ecdsa-|sk-)[^ ]+ AAAA' ~/.ssh/authorized_keys; then
	echo "ssh password login left on: ~/.ssh/authorized_keys has no key yet"
	exit 0
fi

printf 'PasswordAuthentication no\n' | sudo tee "$CONF" >/dev/null
sudo chmod 644 "$CONF"
echo "Created $CONF"
if command -v systemctl &>/dev/null; then
	# the service is called ssh or sshd, depending on the distribution
	for unit in ssh sshd; do
		systemctl cat "$unit.service" &>/dev/null || continue
		sudo systemctl try-reload-or-restart "$unit.service"
		break
	done
elif command -v launchctl &>/dev/null; then
	sudo launchctl kickstart -k system/com.openssh.sshd
fi
exit 0
