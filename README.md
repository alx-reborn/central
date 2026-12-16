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

Both need a shell on the Central PC. Sessions last 90 days; "Log out" ends one.
For a phone on the same network: `LAN=1 mix phx.server` and `CENTRAL_URL=http://<pc-ip>:4000 mix central.login`.
Plain HTTP on the LAN is not encrypted.

## Access from outside

Planned: Cloudflare Tunnel with a domain. Not set up. 

The secrets in `config/dev.exs` are public. Anything reachable from outside runs in prod mode with its own `SECRET_KEY_BASE`.
