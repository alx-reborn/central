defmodule CentralWeb.SessionController do
  use CentralWeb, :controller

  alias Central.Access
  alias CentralWeb.CentralPC

  def new(conn, _params), do: render_login(conn, false)

  @doc "A one use QR to sign a phone in. Only for a browser on the Central PC."
  def qr(conn, _params) do
    if CentralPC.request?(conn) do
      conn
      |> put_resp_header("cache-control", "no-store")
      |> render(:qr, qr: phone_qr(Application.fetch_env!(:central, :public_url)))
    else
      send_resp(conn, 403, "Only on the Central PC.")
    end
  end

  # A phone cannot open localhost: there is nothing to draw until CENTRAL_URL is set.
  defp phone_qr(address) do
    if not CentralPC.local_host?(URI.parse(address).host) do
      (address <> "/login#" <> Access.create_link())
      |> EQRCode.encode()
      |> EQRCode.svg(viewbox: true, color: "#1e1e1e", background_color: "#ffffff")
      |> String.replace(~r/^<\?xml[^>]*>/, "")
    end
  end

  defp render_login(conn, failed?),
    do: render(conn, :new, failed?: failed?, central_pc?: CentralPC.request?(conn))

  def create(conn, %{"secret" => secret}) when is_binary(secret) do
    case Access.login(String.trim(secret)) do
      {:ok, token} ->
        conn
        |> configure_session(renew: true)
        |> put_session("token", token)
        |> put_session("live_socket_id", Access.socket_id(token))
        |> redirect(to: ~p"/")

      :error ->
        conn |> put_status(:unauthorized) |> render_login(true)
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
