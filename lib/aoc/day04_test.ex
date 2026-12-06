defmodule Aoc.Day04Test do
  use ExUnit.Case

  import Elixir.Aoc.Day04

  # The day gives no example range — its examples are single candidates — so
  # the parts are exercised over small ranges built from those candidates.

  def test_input(), do: "111111-111111"

  describe "part 1 rules: a double, and digits never decrease" do
    test "the published examples" do
      assert is_valid_password(111_111), "111111 has a double and never decreases"
      refute is_valid_password(223_450), "223450 decreases at the final digit"
      refute is_valid_password(123_789), "123789 has no double"
    end

    test "a double is required even when digits never decrease" do
      refute is_valid_password(123_456)
    end
  end

  describe "part 2 rules: the double is not part of a larger group" do
    test "the published examples" do
      assert is_valid_password_part2(112_233), "112233 is three separate pairs"
      refute is_valid_password_part2(123_444), "the 444 group is larger than a pair"
      assert is_valid_password_part2(111_122), "the trailing 22 is its own pair"
    end

    test "part 2 accepts a subset of part 1" do
      for candidate <- 111_100..111_199 do
        if is_valid_password_part2(candidate) do
          assert is_valid_password(candidate),
                 "#{candidate} passed part 2 but not part 1"
        end
      end
    end
  end

  describe "parse_input" do
    test "expands the dash-separated range inclusively" do
      assert parse_input("12-15") == [12, 13, 14, 15]
    end

    test "raises on input that is not a range" do
      assert_raise MatchError, fn -> parse_input("") end
    end
  end

  test "part1 counts valid passwords in the range" do
    assert part1(test_input()) == 1
    # 111111 through 111119 all qualify; only 111120 decreases.
    assert part1("111111-111120") == 9
  end

  test "part2 counts passwords whose double stands alone" do
    # 111111 is one group of six, so it fails part 2's stricter rule.
    assert part2(test_input()) == 0
    assert part2("111122-111122") == 1
  end
end
