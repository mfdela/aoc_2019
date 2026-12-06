defmodule Aoc.Day08Test do
  use ExUnit.Case

  import Elixir.Aoc.Day08

  # The puzzle's own published example: 3 wide, 2 tall.
  def test_input(), do: "123456789012"

  test "layers split row-major into whole frames" do
    assert layers(test_input(), 3, 2) == [~c"123456", ~c"789012"]
  end

  test "part1 multiplies ones by twos on the layer with the fewest zeros" do
    # Layer 1 "123456" has no zeros, one 1 and one 2; layer 2 "789012" has one.
    assert part1(test_input(), 3, 2) == 1
  end

  test "layers raises when the digits do not fill whole frames" do
    assert_raise ArgumentError, ~r/does not divide into 3x2 layers of 6/, fn ->
      layers("12345", 3, 2)
    end
  end

  # The part 2 example: 2 wide, 2 tall, four layers.
  def stacked_input(), do: "0222112222120000"

  test "decode takes the front-most non-transparent pixel at each position" do
    assert decode(stacked_input(), 2, 2) == ~c"0110"
  end

  test "decode resolves every position to black or white" do
    pixels = decode(stacked_input(), 2, 2)

    assert length(pixels) == 4
    assert Enum.all?(pixels, &(&1 in [?0, ?1]))
  end

  test "decode raises when a position is transparent in every layer" do
    assert_raise ArgumentError, ~r/position 3 is transparent in every layer/, fn ->
      decode("0112222222222222", 2, 2)
    end
  end

  test "render lays pixels out in rows of width" do
    assert render(~c"0110", 2) == " █\n█ "
  end

  test "part2 decodes and renders in one step" do
    assert part2(stacked_input(), 2, 2) == " █\n█ "
  end
end
