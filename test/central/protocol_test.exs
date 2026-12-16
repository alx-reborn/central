defmodule Central.ProtocolTest do
  use ExUnit.Case, async: true

  alias Central.Protocol

  defp example(name), do: File.read!(Path.join("test/protocol/v1", name))
  defp decoded(name), do: name |> example() |> JSON.decode!()

  test "hello is answered with welcome" do
    assert {:join, %{name: "desk", os: "linux"}, welcome} =
             Protocol.handle(false, example("hello.json"))

    assert JSON.decode!(welcome) == decoded("welcome.json")
  end

  test "ping is answered with pong, and pong and error with nothing" do
    assert {:reply, pong} = Protocol.handle(true, example("ping.json"))
    assert JSON.decode!(pong) == decoded("pong.json")
    assert Protocol.handle(true, example("pong.json")) == :ignore
    assert Protocol.handle(true, example("error.json")) == :ignore
  end

  test "another version is refused with a reason" do
    assert {:close, error} = Protocol.handle(false, example("refused/unknown_version.json"))
    assert JSON.decode!(error) == decoded("error.json")
  end

  test "an unknown type keeps the connection" do
    assert {:reply, error} = Protocol.handle(true, example("refused/unknown_type.json"))
    assert JSON.decode!(error)["reason"] == "unknown_type"
  end

  test "garbage and speaking before hello close the connection" do
    assert {:close, _} = Protocol.handle(false, "not json")
    assert {:close, error} = Protocol.handle(false, example("ping.json"))
    assert JSON.decode!(error)["reason"] == "expected_hello"
  end
end
