defmodule CentralWeb.HomeLive do
  @moduledoc false
  use CentralWeb, :live_view

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket), do: Phoenix.PubSub.subscribe(Central.PubSub, "nodes")
    socket = assign(socket, live?: connected?(socket), central_pc?: session["central_pc"])
    {:ok, assign_nodes(socket)}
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
    <main class="main home">
      <header class="hero">
        <CentralWeb.Logo.logo class="hero__logo" />
        <h1 class="hero__title">General</h1>
        <p id="status" class="state">
          <span class={["dot", !@live? && "dot--idle"]}></span>
          <span>{if @live?, do: "live", else: "connecting"}</span>
        </p>
      </header>
      <section>
        <h2 class="section-title">Nodes</h2>
        <p :if={@nodes == []} class="muted">No PC connected.</p>
        <ul id="nodes" class="grid">
          <li :for={node <- @nodes} class="card surface">
            <h3 class="card__name">{node.name}</h3>
            <p class="card__meta num"><span>{node.os}</span><span>{node.version}</span></p>
          </li>
        </ul>
      </section>
      <CentralWeb.SessionHTML.phone_button :if={@central_pc?} />
      <.form for={%{}} action={~p"/logout"} class="row-actions">
        <button class="btn btn--sm" type="submit">Log out</button>
      </.form>
    </main>
    """
  end
end
