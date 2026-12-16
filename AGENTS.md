# ALX Central

The orchestrator: screen, subscriptions, projects, orders to nodes. Elixir/OTP + Phoenix LiveView + SQLite.

- Done means `mix check` passes. Show its output.
- Modules up to 300 lines, at most 5 direct dependencies (both checked).
- Pure core: no network, clock, disk or database; state + event in, new state out.
- All I/O behind an adapter.
- No abstraction before the second real case.
- Every queue, process and task is bounded: size, time, memory.
- A performance change comes with a reproducible measurement.
- No asset build: plain CSS in `priv/static`, LiveView client served from the packages.
