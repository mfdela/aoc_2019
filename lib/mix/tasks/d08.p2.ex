defmodule Elixir.Mix.Tasks.D08.P2 do
  use Mix.Task

  import Elixir.Aoc.Day08

  @shortdoc "Day 08 Part 2"
  def run(args) do
    input = Aoc.Input.get!(8, 2019)

    if Enum.member?(args, "-b"),
      do: Benchee.run(%{part_2: fn -> input |> part2() end}),
      else:
        input
        |> part2()
        |> then(&IO.puts("Part 2 Results:\n" <> &1))
  end
end
