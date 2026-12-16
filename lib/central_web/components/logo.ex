defmodule CentralWeb.Logo do
  @moduledoc "The ALX logo (logo-currentcolor.svg): it takes the text color."
  use Phoenix.Component

  attr :class, :string, default: nil

  def logo(assigns) do
    ~H"""
    <svg
      class={@class}
      viewBox="4 3 52 29"
      role="img"
      aria-label="ALX"
      fill="none"
      stroke="currentColor"
      stroke-width="4"
      stroke-linecap="butt"
      stroke-linejoin="miter"
    >
      <path d="M11 23H26V5H6V32" /><path d="M49 23H34V5H54V32" />
    </svg>
    """
  end
end
