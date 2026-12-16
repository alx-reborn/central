defmodule CentralWeb.SessionHTML do
  use CentralWeb, :html

  def new(assigns) do
    ~H"""
    <main>
      <h1>ALX Central</h1>
      <p :if={@failed?} role="alert">That key or QR code is not valid.</p>
      <.form for={%{}} id="login" action={~p"/login"}>
        <label for="secret">Key</label>
        <input id="secret" name="secret" type="password" required autocomplete="current-password" />
        <button type="submit">Sign in</button>
      </.form>
      <p>To sign in with the phone, run <code>mix central.login</code> on the Central PC.</p>
    </main>
    <script defer src={~p"/assets/js/login.js"}>
    </script>
    """
  end
end
