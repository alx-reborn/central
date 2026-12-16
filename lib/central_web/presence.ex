defmodule CentralWeb.Presence do
  @moduledoc "Which nodes are connected now. A node leaves the list when its socket process ends."
  use Phoenix.Presence, otp_app: :central, pubsub_server: Central.PubSub
end
