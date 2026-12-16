defmodule CentralWeb.CentralPC do
  @moduledoc """
  Whether a request comes from a browser on the Central PC itself, the only place the
  phone QR is offered. A tunnel or proxy on this PC also connects from loopback, so the
  host asked for and the headers proxies add are checked too.
  """

  @loopback [{127, 0, 0, 1}, {0, 0, 0, 0, 0, 0, 0, 1}]
  @local_hosts ~w(localhost 127.0.0.1 ::1 [::1])
  @proxy_headers ~w(x-forwarded-for x-forwarded-host forwarded cf-connecting-ip)

  def request?(%Plug.Conn{} = conn), do: local?(conn.remote_ip, conn.host, conn.req_headers)

  def local?(ip, host, headers) do
    ip in @loopback and local_host?(host) and
      not Enum.any?(headers, fn {name, _} -> name in @proxy_headers end)
  end

  def local_host?(host), do: host in @local_hosts

  @doc "Extra LiveView session: whether the page was asked for from the Central PC."
  def session(conn), do: %{"central_pc" => request?(conn)}
end
