---
name: lima
description: Run Lima VMs from a sandboxed Claude Code session, and fix VMs that hang or fail on start or stop. Use before running ANY `limactl` or `lima` command, including `list` and `shell`, because some fail in the sandbox with misleading errors. Also use when a VM is slow to start, won't stop, or shows as Broken.
---

# Lima

If a VM hangs, starts slowly or won't stop, read [troubleshooting.md](troubleshooting.md).

## What works in the sandbox

| Command | In the sandbox |
|---|---|
| `limactl list` | Works, once the VM's sockets are allowed (below). Without them a running VM shows as `Broken` |
| `limactl shell <vm> -- <cmd>` on a running VM | Works, with the same sockets |
| `limactl start` | Never works. macOS refuses with `VZErrorDomain Code=2 ... "Virtualization is not available on this hardware"`. The hardware is fine |
| `limactl stop` | Never works. The sandbox blocks the signal to the VM's process, and the command waits forever. Stop that call and run it again outside the sandbox |

Run `start` and `stop` outside the sandbox: set `dangerouslyDisableSandbox: true` on that one call, unless `excludedCommands` already covers it (below).

## Settings for a new VM

Add these for each VM. Everything else in the block is needed once:

```json
"sandbox": {
  "network": {
    "allowUnixSockets": [
      "/Users/<you>/.lima/<vm>/ha.sock",
      "/Users/<you>/.lima/<vm>/ssh.sock",
      "/Users/<you>/.lima/<vm>/default_ep.sock",
      "/Users/<you>/.lima/<vm>/default_fd.sock"
    ],
    "allowLocalBinding": true
  },
  "filesystem": {
    "allowWrite": ["/Users/<you>/.lima"],
    "denyWrite": ["/Users/<you>/.lima/_config/user"]
  }
}
```

- Socket paths have no wildcards, so list all four for each VM.
- `_config/user` is the ssh private key that all instances share. It is the only secret in `~/.lima`.
- In a settings file that machine-cfg manages, write `@HOME@` in place of `/Users/<you>`.

## `excludedCommands`

An entry without a wildcard matches only the bare command. `"limactl"` covers `limactl` with no arguments and nothing else. It takes `"limactl *"` to cover `limactl list`.

Even then, the call stays in the sandbox if it has a `cd`, a redirect, `$(...)`, a loop, or any command that isn't excluded too, so `limactl list | head` stays inside.
