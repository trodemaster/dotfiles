# Lima VMs that hang or fail

## Compare with a healthy VM

```bash
limactl start --debug <vm> 2>&1 | tee lima-start-<vm>.log
limactl stop  --debug <vm> 2>&1 | tee lima-stop-<vm>.log
```

A healthy `vz` start reports `running` in about 1 s, answers on port 22 in about 5 s, and meets the essential requirements 1 to 2 s later. A healthy stop takes about 2 s. Much longer means something is stuck.

`~/.lima/<vm>/ha.stderr.log` has the same debug output if you didn't capture it. On Linux guests, `serialv.log` only shows the login banner. On macOS guests, it holds the guest agent's log and is rewritten at each boot.

## Leftover hostagent processes

**Signs:** `start` is slow. Or `stop` ends with `did not receive an event with the "exiting" status` and the VM still shows `Running`.

**Cause:** a start or stop that was cut off left its `hostagent` running. It keeps the sockets, often at 100% CPU. `limactl stop` only signals the PID in `ha.pid`, so the others never get the message.

```bash
cat ~/.lima/<vm>/ha.pid                                      # the current one
ps aux | grep -E 'hostagent|ssh.*ssh\.sock' | grep -v grep   # all of them (run outside the sandbox)
```

If several processes name the same `ha.sock`, the ones that aren't in `ha.pid` are leftovers:

1. `kill -TERM` the leftovers and check that they are gone.
2. Stop the current one. Use `kill -9` only if it is stuck. For `vz` that is like pulling the power, which is safe for the disk once the guest has finished booting.
3. Check that `limactl list` says `Stopped` and that the `.sock` and `.pid` files are gone.

## cloud-init waits on a masked service

**Signs:** `start` takes minutes, or ends after about 10 minutes with `did not receive an event with the "running" status`, while `limactl shell <vm>` works.

```bash
limactl shell <vm> -- cloud-init status --long      # look for an ERROR block, even with "status: done"
limactl shell <vm> -- systemctl status systemd-networkd-wait-online.service   # "Loaded: masked" is the sign
```

The Ubuntu 26.04 cloud image masks that service, but cloud-init still starts it at every boot and retries. The network itself is fine. Unmask it in a `mode: system` provision script in the VM's yaml:

```bash
systemctl unmask systemd-networkd-wait-online.service
systemctl enable systemd-networkd-wait-online.service
```

A new VM's first boot is still slow, because that script runs after cloud-init's network step. Later boots are fast.
