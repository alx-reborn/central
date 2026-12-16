defmodule CentralWeb.NodeSocketTest do
  use CentralWeb.ConnCase

  import Phoenix.LiveViewTest

  alias Central.Access
  alias CentralWeb.NodeSocket

  defp connect(headers), do: NodeSocket.connect(%{connect_info: %{x_headers: headers}})

  test "only a node token opens the socket" do
    token = Access.create_node_token()

    assert {:ok, _state} = connect([{"x-alx-token", token}])
    assert connect([{"x-alx-token", "wrong"}]) == :error
    assert connect([{"x-alx-token", Access.create_key()}]) == :error
    assert connect([]) == :error
    # Replacing the sign in key must not disconnect the PCs.
    assert Access.node_token?(token)
  end

  test "the page lists a node while its socket process lives", %{conn: conn} do
    conn = post(conn, ~p"/login", secret: Access.create_link())
    {:ok, view, _html} = live(conn, ~p"/")
    hello = File.read!("test/protocol/v1/hello.json")

    node =
      spawn(fn ->
        {:reply, :ok, _welcome, _state} =
          NodeSocket.handle_in({hello, [opcode: :text]}, %{joined?: false})

        Process.sleep(:infinity)
      end)

    assert eventually(fn -> has_element?(view, "#nodes h3", "desk") end)
    assert has_element?(view, "#nodes span", "linux")
    Process.exit(node, :kill)
    assert eventually(fn -> render(view) =~ "No PC connected" end)
  end

  defp eventually(check, tries \\ 100) do
    check.() or (tries > 0 and Process.sleep(10) == :ok and eventually(check, tries - 1))
  end
end
