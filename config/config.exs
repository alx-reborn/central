# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :central,
  ecto_repos: [Central.Repo],
  generators: [timestamp_type: :utc_datetime]

# WAL from creation: switching a new file to WAL on first connect can hit "database is locked".
config :central, Central.Repo, journal_mode: :wal

# Configure the endpoint
config :central, CentralWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: CentralWeb.ErrorHTML, json: CentralWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Central.PubSub,
  live_view: [signing_salt: "z1vJ4RgE"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, JSON
config :phoenix, :filter_parameters, ["password", "secret"]

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
