defmodule CentralWeb.PhoneQRTest do
  use CentralWeb.ConnCase, async: false

  alias CentralWeb.CentralPC

  setup do
    before = Application.fetch_env!(:central, :public_url)
    on_exit(fn -> Application.put_env(:central, :public_url, before) end)
    Application.put_env(:central, :public_url, "http://192.168.1.10:4000")
  end

  test "only a direct request on the Central PC counts" do
    assert CentralPC.local?({127, 0, 0, 1}, "localhost", [])
    refute CentralPC.local?({192, 168, 1, 20}, "localhost", [])
    refute CentralPC.local?({127, 0, 0, 1}, "central.example.com", [])

    for header <- ~w(x-forwarded-for x-forwarded-host forwarded cf-connecting-ip) do
      refute CentralPC.local?({127, 0, 0, 1}, "localhost", [{header, "x"}])
    end
  end

  test "the Central PC gets a QR, never cached", %{conn: conn} do
    conn = post(%{conn | host: "localhost"}, ~p"/login/qr")

    assert html_response(conn, 200) =~ ~s(id="phone-qr")
    assert get_resp_header(conn, "cache-control") == ["no-store"]
  end

  test "anyone else gets no button and no QR", %{conn: conn} do
    conn = %{conn | host: "central.example.com"}

    refute conn |> get(~p"/login") |> html_response(200) =~ ~s(action="/login/qr")
    assert conn |> post(~p"/login/qr") |> response(403)
  end

  test "no QR that a phone could not open", %{conn: conn} do
    Application.put_env(:central, :public_url, "http://localhost:4000")
    page = %{conn | host: "localhost"} |> post(~p"/login/qr") |> html_response(200)

    refute page =~ ~s(id="phone-qr")
    assert page =~ "CENTRAL_URL"
  end
end
