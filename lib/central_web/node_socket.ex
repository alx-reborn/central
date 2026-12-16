defmodule CentralWeb.NodeSocket do
  @moduledoc """
  The WebSocket a node opens. Plain JSON text frames, so the node needs no Phoenix client.

  It is mounted in the endpoint, outside the router: the token check in `connect/1` is its only door.
  """
  @behaviour Phoenix.Socket.Transport

  alias Central.{Access, Protocol}
  alias CentralWeb.Presence

  @max_nodes 100

  @impl true
  def child_spec(_opts), do: :ignore

  @impl true
  def drainer_spec(_opts), do: :ignore

  @impl true
  def connect(%{connect_info: %{x_headers: headers}}) do
    with {_, token} <- List.keyfind(headers, "x-alx-token", 0),
         true <- Access.node_token?(token) do
      {:ok, %{joined?: false}}
    else
      _ -> :error
    end
  end

  @impl true
  def init(state), do: {:ok, state}

  @impl true
  def handle_in({text, [opcode: :text]}, state) do
    case Protocol.handle(state.joined?, text) do
      {:join, node, welcome} -> join(node, welcome, state)
      {:reply, message} -> reply(message, state)
      {:close, message} -> close(message, state)
      :ignore -> {:ok, state}
    end
  end

  def handle_in(_binary, state), do: {:stop, :normal, state}

  @impl true
  def handle_info(:close, state), do: {:stop, :normal, state}
  def handle_info(_message, state), do: {:ok, state}

  @impl true
  def terminate(_reason, _state), do: :ok

  defp join(node, welcome, state) do
    if map_size(Presence.list("nodes")) < @max_nodes do
      {:ok, _ref} = Presence.track(self(), "nodes", inspect(self()), node)
      reply(welcome, %{state | joined?: true})
    else
      close(Protocol.too_many_nodes(), state)
    end
  end

  defp reply(message, state), do: {:reply, :ok, {:text, message}, state}

  # Send the reason first, then close on the next turn of the process.
  defp close(message, state) do
    send(self(), :close)
    reply(message, state)
  end
end
