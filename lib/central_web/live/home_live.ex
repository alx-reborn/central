defmodule CentralWeb.HomeLive do
  @moduledoc false
  use CentralWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :live?, connected?(socket))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main>
      <h1>General</h1>
      <p id="status">{if @live?, do: "live", else: "connecting"}</p>
      <.form for={%{}} action={~p"/logout"}>
        <button type="submit">Log out</button>
      </.form>
    </main>
    """
  end
end
