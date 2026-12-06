defmodule Aoc.Day09 do
  @moduledoc """
  Sensor Boost: runs the BOOST program on the now-complete Intcode machine
  (relative mode, opcode 9, unbounded memory, big integers).

  The mode value is a parameter, since the program's behaviour is selected
  entirely by that single input.
  """

  alias Aoc.Intcode

  @test_mode 1
  @boost_mode 2

  def part1(input), do: boost(input, @test_mode)

  def part2(input), do: boost(input, @boost_mode)

  @doc """
  Runs BOOST with a single input value and returns its only output.

  Raises if the program emits anything else: in test mode every extra output
  names a malfunctioning opcode, so more than one value means the machine is
  wrong and the last value is not a keycode.
  """
  def boost(input, mode) do
    case Intcode.outputs(input, [mode]) do
      [keycode] ->
        keycode

      outputs ->
        raise ArgumentError,
              "expected a single output, got #{length(outputs)}: #{inspect(outputs)} " <>
                "(in test mode the leading values name malfunctioning opcodes)"
    end
  end
end
