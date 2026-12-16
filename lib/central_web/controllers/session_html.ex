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
      <.phone_button :if={@central_pc?} />
      <label :if={!@central_pc?} class="btn login__scan">
        Scan QR
        <input id="photo" class="sr-only" type="file" accept="image/*" capture="environment" />
      </label>
      <p id="scan-problem" class="error login__note" role="alert" hidden>
        No sign-in QR found. Fill the frame with the code and try again.
      </p>
      <p :if={!@central_pc?} class="muted login__note">
        On the Central PC, open this page and press "Connect a phone" to get the QR code.
      </p>
    </main>
    <script :if={!@central_pc?} defer src={~p"/assets/js/vendor/jsQR.js"}>
    </script>
    <script defer src={~p"/assets/js/login.js"}>
    </script>
    """
  end

  def phone_button(assigns) do
    ~H"""
    <.form for={%{}} action={~p"/login/qr"} class="login__phone">
      <button class="btn" type="submit">Connect a phone</button>
    </.form>
    """
  end

  def qr(assigns) do
    ~H"""
    <main class="login">
      <CentralWeb.Logo.logo class="hero__logo" />
      <h1 class="page-title">Phone</h1>
      <div class="panel surface">
        <div :if={@qr} id="phone-qr" class="qr" role="img" aria-label="QR code to sign in">
          {raw(@qr)}
        </div>
        <p :if={@qr} class="login__note">
          Scan it with the phone's camera. It works once, for 5 minutes.
        </p>
        <p :if={!@qr} class="error" role="alert">
          A phone cannot open localhost. Restart the Central with
          <code>LAN=1 CENTRAL_URL=http://this-pc-address:4000</code>
        </p>
      </div>
      <.link href={~p"/"} class="btn">Back</.link>
    </main>
    """
  end
end
