defmodule CentralWeb.HomeLiveTest do
  use CentralWeb.ConnCase

  import Phoenix.LiveViewTest

  defp sign_in(conn) do
    post(conn, ~p"/login", secret: Central.Access.create_link())
  end

  test "a stranger is sent to the login page", %{conn: conn} do
    assert conn |> get(~p"/") |> redirected_to() == "/login"
    assert conn |> post(~p"/login", secret: "wrong") |> response(401)
  end

  test "signed in, the page renders over HTTP and then goes live", %{conn: conn} do
    conn = conn |> sign_in() |> get(~p"/")
    assert html_response(conn, 200) =~ "connecting"

    {:ok, _view, html} = live(conn)
    assert html =~ "<span>live</span>"
  end

  test "logout closes the door, also for the live socket", %{conn: conn} do
    signed_in = sign_in(conn)
    page = get(signed_in, ~p"/")

    post(signed_in, ~p"/logout")

    # The page was served before the logout: connecting its socket now must fail.
    assert {:error, {:redirect, %{to: "/login"}}} = live(page)
    assert signed_in |> get(~p"/") |> redirected_to() == "/login"
  end

  test "serves the LiveView client without an asset build", %{conn: conn} do
    for path <- ["/vendor/phoenix.min.js", "/vendor/phoenix_live_view.min.js"] do
      assert conn |> get(path) |> response(200) != ""
    end
  end
end
