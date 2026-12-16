defmodule CentralWeb.SessionController do
  use CentralWeb, :controller

  alias Central.Access

  def new(conn, _params), do: render(conn, :new, failed?: false)

  def create(conn, %{"secret" => secret}) when is_binary(secret) do
    case Access.login(String.trim(secret)) do
      {:ok, token} ->
        conn
        |> configure_session(renew: true)
        |> put_session("token", token)
        |> put_session("live_socket_id", Access.socket_id(token))
        |> redirect(to: ~p"/")

      :error ->
        conn |> put_status(:unauthorized) |> render(:new, failed?: true)
    end
  end

  def delete(conn, _params) do
    if token = get_session(conn, "token") do
      Access.logout(token)
      CentralWeb.Endpoint.broadcast(Access.socket_id(token), "disconnect", %{})
    end

    conn |> configure_session(drop: true) |> redirect(to: ~p"/login")
  end
end
