defmodule Central.Access do
  @moduledoc """
  Who may use the Central. Secrets are issued only from a shell on the Central PC.

  Four kinds: `link` (in the QR, one use, short lived), `key` (long text for other
  computers, valid until replaced), `session` (one per signed in browser) and `node`
  (one per PC that runs the program).
  """
  import Ecto.Query

  alias Central.Repo

  @link_seconds 5 * 60
  @session_seconds 90 * 24 * 60 * 60

  def session_seconds, do: @session_seconds

  def create_link(now \\ now()) do
    # Unused links pile up otherwise: the web can ask for them.
    Repo.delete_all(from a in "access", where: a.kind == "link" and a.expires_at <= ^now)
    insert("link", now + @link_seconds)
  end

  @doc "Replaces the long key and signs every browser out."
  def create_key do
    Repo.delete_all(from a in "access", where: a.kind == "key" or a.kind == "session")
    insert("key", nil)
  end

  def create_node_token, do: insert("node", nil)

  def node_token?(token) do
    hash = hash(token)
    Repo.exists?(from a in "access", where: a.hash == ^hash and a.kind == "node")
  end

  @doc "Trades a QR link or the long key for a new session."
  def login(secret, now \\ now()) do
    hash = hash(secret)

    link = from a in "access", where: a.hash == ^hash and a.kind == "link" and a.expires_at > ^now
    key = from a in "access", where: a.hash == ^hash and a.kind == "key"

    # Deleting the link is what consumes it, so two requests cannot both use it.
    if match?({1, _}, Repo.delete_all(link)) or Repo.exists?(key) do
      Repo.delete_all(from a in "access", where: a.expires_at <= ^now)
      {:ok, insert("session", now + @session_seconds)}
    else
      :error
    end
  end

  def valid_session?(token, now \\ now()) do
    Repo.exists?(session(token) |> where([a], a.expires_at > ^now))
  end

  def logout(token), do: Repo.delete_all(session(token))

  @doc "Stable id of a session, safe to use as a socket topic."
  def socket_id(token), do: "sessions:" <> Base.url_encode64(hash(token), padding: false)

  defp session(token) do
    hash = hash(token)
    from a in "access", where: a.hash == ^hash and a.kind == "session"
  end

  defp insert(kind, expires_at) do
    secret = 32 |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)
    row = %{hash: hash(secret), kind: kind, expires_at: expires_at}
    Repo.insert_all("access", [row])
    secret
  end

  defp hash(secret), do: :crypto.hash(:sha256, secret)

  defp now, do: System.os_time(:second)
end
