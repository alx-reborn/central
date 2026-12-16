defmodule Mix.Tasks.Central.Login do
  @shortdoc "Shows a QR code to sign in from the phone, in the terminal"
  @moduledoc false
  use Mix.Task

  @impl true
  def run(_args) do
    Mix.Task.run("app.start")

    # The secret goes after "#", which browsers never send, so it stays out of server logs.
    url =
      Application.fetch_env!(:central, :public_url) <> "/login#" <> Central.Access.create_link()

    url |> EQRCode.encode() |> EQRCode.render()
    Mix.shell().info("\nScan it within 5 minutes, or open:\n#{url}")

    if String.starts_with?(url, "http://localhost") do
      Mix.shell().info("A phone cannot open localhost: set CENTRAL_URL to this PC's address.")
    end
  end
end
