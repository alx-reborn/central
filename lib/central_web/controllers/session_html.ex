defmodule CentralWeb.SessionHTML do
  use CentralWeb, :html

  def new(assigns) do
    ~H"""
    <main class="login">
      <CentralWeb.Logo.logo class="hero__logo" />
      <h1 class="page-title">Central</h1>
      <div class="panel surface">
        <p :if={@failed?} class="error" role="alert">That key or QR code is not valid.</p>
        <.form for={%{}} id="login" action={~p"/login"} class="panel__form">
          <div class="field">
            <label for="secret">key</label>
            <div class="input-wrap">
              <input
                class="input"
                id="secret"
                name="secret"
                type="password"
                required
                autocomplete="current-password"
              />
            </div>
          </div>
          <button class="btn btn--primary" type="submit">Sign in</button>
        </.form>
      </div>
      <p class="muted login__note">
        To sign in with the phone, run <code>mix central.login</code> on the Central PC.
      </p>
    </main>
    <script defer src={~p"/assets/js/login.js"}>
    </script>
    """
  end
end
