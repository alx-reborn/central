defmodule Mix.Tasks.Central.Node do
  @shortdoc "Creates the token for one more PC"
  @moduledoc false
  use Mix.Task

  @impl true
  def run(_args) do
    Mix.Task.run("app.start")
    token = Central.Access.create_node_token()

    Mix.shell().info("""
    #{token}

    On that PC: alx login <central-url>, paste it, then alx service install. It is not shown again.
    """)
  end
end
