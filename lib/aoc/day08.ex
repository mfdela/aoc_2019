defmodule Aoc.Day08 do
  @moduledoc """
  Space Image Format: the input is one run of digits holding a stack of
  identically sized layers, each filled row-major, `width * height` digits per
  layer.

  The frame is a parameter everywhere rather than a literal, so a later part
  that re-tunes it costs a call site instead of a rewrite.
  """

  @width 25
  @height 6

  def part1(input), do: part1(input, @width, @height)

  def part1(input, width, height) do
    layer =
      input
      |> layers(width, height)
      |> Enum.min_by(&count(&1, ?0))

    count(layer, ?1) * count(layer, ?2)
  end

  def part2(input), do: part2(input, @width, @height)

  def part2(input, width, height) do
    input
    |> decode(width, height)
    |> render(width)
  end

  @doc """
  Composites the layer stack into one image: layer 1 is in front, so each
  position takes the first digit that is not `?2` (transparent).

  Raises if a position is transparent in every layer — the puzzle guarantees a
  visible pixel, so a hole means the frame or the stack order is wrong rather
  than being a case to render as blank.
  """
  def decode(input, width \\ @width, height \\ @height) do
    input
    |> layers(width, height)
    |> Enum.zip_with(& &1)
    |> Enum.with_index()
    |> Enum.map(fn {stack, position} ->
      Enum.find(stack, fn pixel -> pixel != ?2 end) ||
        raise ArgumentError, "position #{position} is transparent in every layer"
    end)
  end

  @doc """
  Renders composited pixels as rows of `width`, white as a filled block and
  black as a space, so the decoded letters are legible in a terminal.
  """
  def render(pixels, width \\ @width) do
    pixels
    |> Enum.chunk_every(width)
    |> Enum.map_join("\n", fn row ->
      Enum.map_join(row, fn
        ?1 -> "█"
        ?0 -> " "
      end)
    end)
  end

  @doc """
  Splits the raw input into layers of `width * height` digits, each layer a
  charlist in row-major order.

  Raises unless the digits divide evenly into whole layers: a short final layer
  means the frame is wrong, and silently keeping it would skew the per-layer
  counts.
  """
  def layers(input, width \\ @width, height \\ @height) do
    digits = input |> String.trim() |> String.to_charlist()
    per_layer = width * height

    if rem(length(digits), per_layer) != 0 do
      raise ArgumentError,
            "image of #{length(digits)} digits does not divide into #{width}x#{height} " <>
              "layers of #{per_layer}"
    end

    Enum.chunk_every(digits, per_layer)
  end

  defp count(layer, digit), do: Enum.count(layer, &(&1 == digit))
end
