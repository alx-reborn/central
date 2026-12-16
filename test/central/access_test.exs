defmodule Central.AccessTest do
  use CentralWeb.ConnCase

  alias Central.Access

  test "a QR link works once" do
    link = Access.create_link()

    assert {:ok, _token} = Access.login(link)
    assert Access.login(link) == :error
  end

  test "a QR link expires" do
    link = Access.create_link(0)

    assert Access.login(link, 301) == :error
  end

  test "the key works many times until replaced, and replacing it signs everyone out" do
    key = Access.create_key()
    assert {:ok, first} = Access.login(key)
    assert {:ok, _second} = Access.login(key)

    Access.create_key()

    assert Access.login(key) == :error
    refute Access.valid_session?(first)
  end

  test "a session expires and a wrong secret fails" do
    {:ok, token} = Access.login(Access.create_link(0), 1)

    refute Access.valid_session?(token, 2 + Access.session_seconds())
    assert Access.login("wrong") == :error
  end
end
