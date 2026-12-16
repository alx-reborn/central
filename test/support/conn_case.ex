defmodule CentralWeb.ConnCase do
  @moduledoc false

  use ExUnit.CaseTemplate

  using do
    quote do
      # The default endpoint for testing
      @endpoint CentralWeb.Endpoint

      use CentralWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import CentralWeb.ConnCase
    end
  end

  setup do
    owner = Ecto.Adapters.SQL.Sandbox.start_owner!(Central.Repo, shared: true)
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(owner) end)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
