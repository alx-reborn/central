defmodule CentralWeb.Router do
  use CentralWeb, :router

  import CentralWeb.Auth, only: [require_login: 2]

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CentralWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/", CentralWeb do
    pipe_through :browser

    get "/login", SessionController, :new
    post "/login", SessionController, :create
    post "/logout", SessionController, :delete
    post "/login/qr", SessionController, :qr
  end

  scope "/", CentralWeb do
    pipe_through [:browser, :require_login]

    live_session :signed_in,
      on_mount: {CentralWeb.Auth, :require_login},
      session: {CentralWeb.CentralPC, :session, []} do
      live "/", HomeLive
    end
  end
end
