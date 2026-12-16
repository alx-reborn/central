defmodule CentralWeb.Auth do
  @moduledoc "Lets only signed in browsers through, over HTTP and over the LiveView socket."
  use CentralWeb, :verified_routes

  import Plug.Conn
  import Phoenix.Controller, only: [redirect: 2]

  alias Central.Access

  def require_login(conn, _opts) do
    if signed_in?(get_session(conn, "token")) do
      conn
    else
      conn |> redirect(to: ~p"/login") |> halt()
    end
  end

  def on_mount(:require_login, _params, session, socket) do
    if signed_in?(session["token"]) do
      {:cont, socket}
    else
      {:halt, Phoenix.LiveView.redirect(socket, to: ~p"/login")}
    end
  end

  defp signed_in?(token), do: is_binary(token) and Access.valid_session?(token)
end
