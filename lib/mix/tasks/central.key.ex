defmodule Mix.Tasks.Central.Key do
  @shortdoc "Creates a new long key and signs every browser out"
  @moduledoc false
  use Mix.Task

  @impl true
  def run(_args) do
    Mix.Task.run("app.start")
    key = Central.Access.create_key()

    Mix.shell().info("""
    #{key}

    Save it now: it is not shown again. The previous key and all sessions are gone.
    """)
  end
end
