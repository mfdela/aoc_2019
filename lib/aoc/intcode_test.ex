defmodule Aoc.IntcodeTest do
  use ExUnit.Case

  alias Aoc.Intcode

  describe "day 9 capabilities" do
    test "the quine copies itself to output" do
      program = "109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99"

      expected =
        program |> String.split(",") |> Enum.map(&String.to_integer/1)

      assert Intcode.outputs(program) == expected
    end

    test "multiplying large values keeps full precision" do
      [output] = Intcode.outputs("1102,34915192,34915192,7,4,7,99,0")

      assert output == 34_915_192 * 34_915_192
      assert output |> Integer.to_string() |> String.length() == 16
    end

    test "a large immediate round-trips through output" do
      assert Intcode.outputs("104,1125899906842624,99") == [1_125_899_906_842_624]
    end

    test "opcode 9 offsets the relative base, which relative params then use" do
      # 109,19 sets the base to 19; 204,0 then outputs mem[19 + 0], and
      # address 19 holds 1234.
      program = "109,19,204,0,99,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1234"

      assert Intcode.outputs(program) == [1234]
    end

    test "the relative base starts at zero, so mode 2 matches mode 0" do
      assert Intcode.outputs("204,5,99,0,0,777") == Intcode.outputs("4,5,99,0,0,777")
    end

    test "relative mode can be written to as well as read" do
      # base := 1000, then store 42 at 1000 + 5 and output it back.
      assert Intcode.outputs("109,1000,21101,42,0,5,204,5,99") == [42]
    end

    test "memory beyond the program reads as zero" do
      assert Intcode.outputs("4,50,99") == [0]
    end
  end

  describe "errors" do
    test "an immediate write target raises rather than writing somewhere" do
      # 11101 puts mode 1 on the third parameter of an add.
      assert_raise ArgumentError, ~r/parameter 3 .* is immediate and has no address/, fn ->
        Intcode.outputs("11101,1,2,3,99")
      end
    end

    test "a negative address raises" do
      assert_raise ArgumentError, ~r/negative address -5/, fn ->
        Intcode.outputs("109,-10,204,5,99")
      end
    end

    test "an unknown opcode raises and names it" do
      assert_raise ArgumentError, ~r/unknown opcode 42/, fn ->
        Intcode.outputs("42,0,0,0,99")
      end
    end

    test "running out of inputs raises instead of returning partial outputs" do
      assert_raise ArgumentError, ~r/awaited input/, fn ->
        Intcode.outputs("3,0,99", [])
      end
    end
  end

  describe "resuming" do
    test "a machine blocked on input continues once fed" do
      machine = "3,0,4,0,99" |> Intcode.new() |> Intcode.run()
      assert machine.status == :awaiting_input

      resumed = machine |> Intcode.input(7) |> Intcode.run()
      assert resumed.status == :halted
      assert resumed.outputs == [7]
    end
  end

  # These are the published examples from the earlier Intcode days. They are
  # here to prove the shared machine is a superset of what days 2, 5 and 7
  # already relied on, since those days keep their own interpreters.
  describe "earlier days still hold" do
    test "day 2: add and multiply write back into memory" do
      assert memory_after("1,0,0,0,99") == [2, 0, 0, 0, 99]
      assert memory_after("2,3,0,3,99") == [2, 3, 0, 6, 99]
      assert memory_after("2,4,4,5,99,0") == [2, 4, 4, 5, 99, 9801]
      assert memory_after("1,1,1,4,99,5,6,0,99") == [30, 1, 1, 4, 2, 5, 6, 0, 99]
    end

    test "day 5: immediate mode and negative values" do
      assert memory_after("1002,4,3,4,33") == [1002, 4, 3, 4, 99]
      assert memory_after("1101,100,-1,4,0") == [1101, 100, -1, 4, 99]
    end

    test "day 5: equality and comparison, both modes" do
      assert Intcode.outputs("3,9,8,9,10,9,4,9,99,-1,8", [8]) == [1]
      assert Intcode.outputs("3,9,8,9,10,9,4,9,99,-1,8", [7]) == [0]
      assert Intcode.outputs("3,9,7,9,10,9,4,9,99,-1,8", [7]) == [1]
      assert Intcode.outputs("3,9,7,9,10,9,4,9,99,-1,8", [8]) == [0]
      assert Intcode.outputs("3,3,1108,-1,8,3,4,3,99", [8]) == [1]
      assert Intcode.outputs("3,3,1107,-1,8,3,4,3,99", [7]) == [1]
    end

    test "day 5: jumps" do
      assert Intcode.outputs("3,12,6,12,15,1,13,14,13,4,13,99,-1,0,1,9", [0]) == [0]
      assert Intcode.outputs("3,12,6,12,15,1,13,14,13,4,13,99,-1,0,1,9", [5]) == [1]
      assert Intcode.outputs("3,3,1105,-1,9,1101,0,0,12,4,12,99,1", [0]) == [0]
      assert Intcode.outputs("3,3,1105,-1,9,1101,0,0,12,4,12,99,1", [5]) == [1]
    end

    test "day 5: the larger example branches on 8" do
      program =
        "3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31," <>
          "1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104," <>
          "999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99"

      assert Intcode.outputs(program, [7]) == [999]
      assert Intcode.outputs(program, [8]) == [1000]
      assert Intcode.outputs(program, [9]) == [1001]
    end

    test "day 7: an amplifier chain reproduces the published maximum" do
      program = "3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0"

      signal =
        Enum.reduce([4, 3, 2, 1, 0], 0, fn phase, carried ->
          [out] = Intcode.outputs(program, [phase, carried])
          out
        end)

      assert signal == 43210
    end
  end

  defp memory_after(program) do
    machine = program |> Intcode.new() |> Intcode.run()
    size = program |> String.split(",") |> length()

    Enum.map(0..(size - 1), &Map.fetch!(machine.mem, &1))
  end
end
