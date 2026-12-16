defmodule Central.Protocol do
  @moduledoc """
  Version 1 of the messages with a node, as defined in the `protocol` repository. Pure.

  `handle/2` takes whether the node has said hello and one text frame, and says what to do.
  """

  @version 1
  @heartbeat_seconds 20
  @max_field 64

  @type result ::
          {:join, map(), reply :: binary()}
          | {:reply, binary()}
          | {:close, binary()}
          | :ignore

  @spec handle(boolean(), binary()) :: result()
  def handle(joined?, text) do
    case JSON.decode(text) do
      {:ok, %{"v" => @version, "type" => type} = message} when is_binary(type) ->
        dispatch(joined?, type, message)

      {:ok, %{"v" => _other, "type" => _type}} ->
        {:close, error("unsupported_version")}

      _ ->
        {:close, error("invalid_message")}
    end
  end

  def too_many_nodes, do: error("too_many_nodes")

  # An error is never answered, so two sides cannot loop on each other's complaints.
  defp dispatch(_joined?, "error", _message), do: :ignore

  defp dispatch(false, "hello", %{"name" => name, "os" => os, "version" => version})
       when is_binary(name) and is_binary(os) and is_binary(version) do
    node = %{name: clip(name), os: clip(os), version: clip(version)}
    {:join, node, encode(%{type: "welcome", heartbeat_seconds: @heartbeat_seconds})}
  end

  defp dispatch(false, _type, _message), do: {:close, error("expected_hello")}

  defp dispatch(true, "ping", %{"id" => id}) when is_integer(id) do
    {:reply, encode(%{type: "pong", id: id})}
  end

  defp dispatch(true, "pong", _message), do: :ignore
  defp dispatch(true, type, _message) when type in ["ping", "hello"], do: invalid()
  defp dispatch(true, _type, _message), do: {:reply, error("unknown_type")}

  defp invalid, do: {:close, error("invalid_message")}
  defp clip(text), do: String.slice(text, 0, @max_field)
  defp error(reason), do: encode(%{type: "error", reason: reason})
  defp encode(message), do: message |> Map.put(:v, @version) |> JSON.encode!()
end
