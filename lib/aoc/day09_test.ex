defmodule Aoc.Day09Test do
  use ExUnit.Case

  import Elixir.Aoc.Day09

  # The day publishes no example for BOOST itself — its examples all exercise
  # the machine, and those live in Aoc.IntcodeTest. What is testable here is
  # the single-output contract that makes a keycode a keycode.

  test "boost returns the program's only output" do
    # Echo the mode value straight back out, then halt.
    assert boost("3,9,4,9,99,0,0,0,0,0", 1) == 1
    assert boost("3,9,4,9,99,0,0,0,0,0", 7) == 7
  end

  test "part1 runs in test mode and part2 in sensor boost mode" do
    # The echo program hands its input straight back, so each part's output is
    # the mode value it supplied — which is the only thing that differs.
    program = "3,9,4,9,99,0,0,0,0,0"

    assert part1(program) == 1
    assert part2(program) == 2
  end

  test "boost raises when the program reports malfunctioning opcodes" do
    # Two outputs: in test mode the leading one names a broken opcode, so the
    # trailing value must not be mistaken for a keycode.
    assert_raise ArgumentError, ~r/expected a single output, got 2: \[101, 1\]/, fn ->
      boost("104,101,3,13,4,13,99,0,0,0,0,0,0,0", 1)
    end
  end

  def test_input(), do: "3,9,4,9,99,0,0,0,0,0"
end
