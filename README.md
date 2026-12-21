# STC - Syncthing Cli

Stc is a command line tool for [Syncthing](https://syncthing.net/).
It shows the status of Syncthing in a terminal, without a web browser.
Use it over ssh, in scripts, in crontab or for many machines.

```
$ stc
Host     Uptime   Version
homenas  2 weeks  v2.2.0

Folder   Status   Sync     Global   Local    Needs
pics     idle     100.0%   37 GB    37 GB    0 B
docs     idle     100.0%   4 GB     4 GB     0 B

Device    Status   Sync     Download  Upload   Needs
office    OK       100.0%   11 kB     11 kB    0 B
laptop    Offline  83.2%    0 B       0 B      1.2 GB
*homenas  Myself   100.0%   0 B       0 B      0 B

Recent changes
Time                 Folder   Action    Type     Path         By
2026-12-21 01:54:26  docs     modified  file     notes.txt    local
2026-12-21 01:54:30  docs     deleted   file     old.txt      office
```

## Quick start

Run `stc` on the Syncthing machine. It reads the API key and URL from Syncthing's `config.xml`.

## Connection

Stc takes the API key and URL from the first of these:

| Source | API key | URL |
|---|---|---|
| Flags | `--apikey` | `--target` |
| Stc variables | `STC_APIKEY` | `STC_TARGET` |
| Syncthing variables | `STGUIAPIKEY` | `STGUIADDRESS` |
| Old variable | `APIKEY` | |
| `config.xml` | `<apikey>` | `<address>` |

- Stc finds `config.xml` where Syncthing does, also from `STHOMEDIR` and `STCONFDIR`. Or give `--homedir`.
- The URL can be `http://host:port`, `https://host:port` or a unix socket: `unix:///path/to/socket`.
- `--ignore_cert_errors` ignores https certificate errors. This is not secure.

## Flags

```text
  --apikey              - Syncthing API Key
  --target              - URL of the Syncthing target
  --homedir             - Syncthing home directory, to read config.xml
  --ignore_cert_errors  - Ignore cert errors while using https/SSL/TLS
  --limit               - Limit of items to return when returning lists
  --since               - ID of item to start from when returning lists
```

## Commands

```text
  log            - print syncthing 'recent' log
  restart        - restart syncthing daemon
  shutdown       - shutdown syncthing daemon
  errors         - print errors visible in web UI
  clear_errors   - clear errors in the web UI
  post_error     - posts a custom error message in the web UI
  folder_errors  - prints folder errors from scan or pull
  folder_pause   - pause specified folder
  folder_resume  - unpause specified folder
  id             - print ID of this node
  reset_db       - reset the database / file index
  rescan         - rescan a folder or 'all'
  override       - override remote changed for a send-only folder (OoSync)
  revert         - revert local changes for a receive-only folder (LocAdds)
  events [types] - prints a json list of latest events, [types] is a comma-delimited list of events
                   see https://docs.syncthing.net/dev/events.html#event-types for a list of event types
  changes        - print recently changed files, local and remote
  json_dump      - prints a json object with device and folder info, for easier parsing in scripts
```

## JSON output

`stc json_dump` prints the folders and devices as JSON. Use `jq` to read it.

- Folders that are not idle: `stc json_dump | jq '.folders[] | select(.status != "idle")'`
- Folder names and paths: `stc json_dump | jq -r '.folders[] | "\(.folderName) \(.folderPath)"'`
- Device with the most upload: `stc json_dump | jq '.devices | sort_by(.uploadedBytes) | last'`

## Install

- `go install github.com/tenox7/stc@latest`
- Or download a binary from [Releases](https://github.com/tenox7/stc/releases), for the systems Syncthing runs on.

## Build

```sh
make          # stc for this system
make cross    # all systems, in dist/
```

## Legal

- Copyright 2024 Antoni Sawicki et al
- Licensed under Apache 2.0
