defmodule CentralWeb.HomeLive do
  @moduledoc false
  use CentralWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Phoenix.PubSub.subscribe(Central.PubSub, "nodes")
    {:ok, socket |> assign(:live?, connected?(socket)) |> assign_nodes()}
  end

  @impl true
  def handle_info(%{event: "presence_diff"}, socket), do: {:noreply, assign_nodes(socket)}

  defp assign_nodes(socket) do
    nodes = for {_id, %{metas: [node | _]}} <- CentralWeb.Presence.list("nodes"), do: node
    assign(socket, :nodes, Enum.sort_by(nodes, & &1.name))
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main>
      <h1>General</h1>
      <p id="status">{if @live?, do: "live", else: "connecting"}</p>
      <h2>Nodes</h2>
      <p :if={@nodes == []}>No PC connected.</p>
      <ul id="nodes">
        <li :for={node <- @nodes}>{node.name} · {node.os} · {node.version}</li>
      </ul>
      <.form for={%{}} action={~p"/logout"}>
        <button type="submit">Log out</button>
      </.form>
    </main>
    """
  end
end
