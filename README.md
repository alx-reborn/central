# ALX Central

```sh
mise install     # Erlang and Elixir, versions in mise.toml
mix setup        # dependencies and SQLite database
mix phx.server   # http://localhost:4000
mix check        # format, unused deps, warnings, limits, tests
```

## Connecting a PC

```sh
mix central.node   # token for one PC, shown once
```

Then on that PC: `alx login <central-url>` and `alx service install` (or `alx run` in a terminal). Messages: the `protocol` repository.

## Signing in

```sh
mix central.login   # QR for the phone: one use, 5 minutes
mix central.key     # long key for another computer; signs everyone out
```

On the Central PC the web also has "Connect a phone" (open it as `http://localhost:4000`), which shows the QR.
Scan it with the phone's camera app, or with "Scan QR" on the phone's sign-in page (it takes a photo, read
by [jsQR](https://github.com/cozmo/jsQR) 1.4.0, Apache-2.0, vendored in `priv/static/assets/js/vendor/`).

Both commands need a shell on the Central PC. Sessions last 90 days; "Log out" ends one.
For a phone on the same network: `LAN=1 CENTRAL_URL=http://<pc-ip>:4000 mix phx.server` (and the same
`CENTRAL_URL` for `mix central.login`).
Plain HTTP on the LAN is not encrypted.

## Access from outside

Planned: Cloudflare Tunnel with a domain. Not set up.
The tunnel or proxy must send its public `Host` or a forwarding header (`cloudflared` does by default):
otherwise its visitors would count as the Central PC and could get the phone QR.

The secrets in `config/dev.exs` are public. Anything reachable from outside runs in prod mode with its own `SECRET_KEY_BASE`.
