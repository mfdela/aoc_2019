defmodule Aoc.Intcode do
  @moduledoc """
  The 2019 Intcode machine, complete as of day 9: position, immediate and
  relative parameter modes, the relative base offset instruction, unbounded
  zero-filled memory and arbitrary-precision values.

  The machine is resumable. `run/1` returns as soon as it cannot continue,
  with `status` saying why:

    * `:halted` — opcode 99 executed
    * `:awaiting_input` — opcode 3 with an empty input queue; push more inputs
      with `input/2` and call `run/1` again

  That is what a feedback loop (day 7) or an interactive program needs; for the
  common case use `outputs/2`, which feeds a list of inputs and collects
  everything the program emits before halting.
  """

  defstruct mem: %{}, pc: 0, base: 0, inputs: [], outputs: [], status: :running

  @type t :: %__MODULE__{
          mem: %{non_neg_integer() => integer()},
          pc: non_neg_integer(),
          base: integer(),
          inputs: [integer()],
          outputs: [integer()],
          status: :running | :halted | :awaiting_input
        }

  @doc """
  Builds a machine from the comma-separated program text, or from an already
  parsed list of integers.
  """
  def new(program, inputs \\ [])

  def new(program, inputs) when is_binary(program) do
    program
    |> String.trim()
    |> String.split(",", trim: true)
    |> Enum.map(&String.to_integer/1)
    |> new(inputs)
  end

  def new(program, inputs) when is_list(program) do
    mem = program |> Enum.with_index() |> Map.new(fn {value, addr} -> {addr, value} end)
    %__MODULE__{mem: mem, inputs: inputs}
  end

  @doc """
  Runs `program` with `inputs` to completion and returns the outputs in the
  order they were emitted.

  Raises if the program stops short waiting for an input that was never
  supplied, rather than returning a partial answer.
  """
  def outputs(program, inputs \\ []) do
    machine = program |> new(inputs) |> run()

    case machine.status do
      :halted ->
        machine.outputs

      :awaiting_input ->
        raise ArgumentError,
              "program awaited input at pc #{machine.pc} but the input queue was empty"
    end
  end

  @doc "Appends values to the input queue."
  def input(%__MODULE__{inputs: inputs} = machine, values) when is_list(values) do
    %{machine | inputs: inputs ++ values, status: :running}
  end

  def input(machine, value) when is_integer(value), do: input(machine, [value])

  @doc """
  Runs until the machine halts or blocks on input.
  """
  def run(%__MODULE__{} = machine) do
    case step(machine) do
      %__MODULE__{status: :running} = next -> run(next)
      stopped -> stopped
    end
  end

  @doc """
  Executes the single instruction at the program counter.
  """
  def step(%__MODULE__{mem: mem, pc: pc} = machine) do
    instruction = read(mem, pc)

    case rem(instruction, 100) do
      1 ->
        write_op(machine, instruction, &+/2)

      2 ->
        write_op(machine, instruction, &*/2)

      3 ->
        input_op(machine, instruction)

      4 ->
        output_op(machine, instruction)

      5 ->
        jump_op(machine, instruction, &(&1 != 0))

      6 ->
        jump_op(machine, instruction, &(&1 == 0))

      7 ->
        write_op(machine, instruction, &less_than/2)

      8 ->
        write_op(machine, instruction, &equal/2)

      9 ->
        base_op(machine, instruction)

      99 ->
        %{machine | status: :halted}

      other ->
        raise ArgumentError, "unknown opcode #{other} (instruction #{instruction}) at #{pc}"
    end
  end

  # Two parameters in, one written to the address named by the third.
  defp write_op(%__MODULE__{mem: mem, pc: pc} = machine, instruction, fun) do
    a = param(machine, instruction, 1)
    b = param(machine, instruction, 2)
    dest = address(machine, instruction, 3)

    %{machine | mem: Map.put(mem, dest, fun.(a, b)), pc: pc + 4}
  end

  defp input_op(%__MODULE__{inputs: []} = machine, _instruction) do
    %{machine | status: :awaiting_input}
  end

  defp input_op(%__MODULE__{mem: mem, pc: pc, inputs: [value | rest]} = machine, instruction) do
    dest = address(machine, instruction, 1)

    %{machine | mem: Map.put(mem, dest, value), pc: pc + 2, inputs: rest, status: :running}
  end

  defp output_op(%__MODULE__{pc: pc, outputs: outputs} = machine, instruction) do
    %{machine | outputs: outputs ++ [param(machine, instruction, 1)], pc: pc + 2}
  end

  defp jump_op(%__MODULE__{pc: pc} = machine, instruction, predicate) do
    target = param(machine, instruction, 2)
    next_pc = if predicate.(param(machine, instruction, 1)), do: target, else: pc + 3

    %{machine | pc: next_pc}
  end

  defp base_op(%__MODULE__{pc: pc, base: base} = machine, instruction) do
    %{machine | base: base + param(machine, instruction, 1), pc: pc + 2}
  end

  # The value of the nth parameter, honouring its mode.
  defp param(%__MODULE__{mem: mem} = machine, instruction, n) do
    case mode(instruction, n) do
      1 -> read(mem, machine.pc + n)
      _ -> read(mem, address(machine, instruction, n))
    end
  end

  # The address the nth parameter names. Used for writes, and for reads in
  # position and relative modes; mode 1 has no address, so it raises rather
  # than silently falling back to position mode.
  defp address(%__MODULE__{mem: mem, pc: pc, base: base}, instruction, n) do
    operand = read(mem, pc + n)

    addr =
      case mode(instruction, n) do
        0 ->
          operand

        2 ->
          base + operand

        1 ->
          raise ArgumentError,
                "parameter #{n} of instruction #{instruction} at #{pc} is immediate " <>
                  "and has no address"

        other ->
          raise ArgumentError, "unknown parameter mode #{other} at #{pc}"
      end

    if addr < 0 do
      raise ArgumentError, "negative address #{addr} from parameter #{n} at #{pc}"
    end

    addr
  end

  defp less_than(a, b), do: if(a < b, do: 1, else: 0)
  defp equal(a, b), do: if(a == b, do: 1, else: 0)

  defp mode(instruction, n), do: instruction |> div(100 * Integer.pow(10, n - 1)) |> rem(10)

  # Memory past the program reads as 0; negative addresses are invalid.
  defp read(_mem, addr) when addr < 0, do: raise(ArgumentError, "negative address #{addr}")
  defp read(mem, addr), do: Map.get(mem, addr, 0)
end
