defmodule AutomataExcerciseTest do
  use ExUnit.Case
  alias AutomataExercise.Automata

  # Simple NFA: q0 --a--> q1 (q1 is accepting)
  def simple_nfa do
    %Automata{
      initial_state: :q0,
      accepted_states: [:q1],
      transitions: %{
        :q0 => %{a: [:q1]},
        :q1 => %{}
      },
      states: [:q0, :q1]
    }
  end

  test "determinize wraps initial state in list" do
    nfa = simple_nfa()
    dfa = AutomataExercise.determinize(nfa)

    assert dfa.initial_state == [:q0], "Initial state should be [:q0]"
  end

  test "determinize marks correct accepting states" do
    nfa = simple_nfa()
    dfa = AutomataExercise.determinize(nfa)

    # Accepting states should include [:q1] and any state containing :q1
    assert Enum.member?(dfa.accepted_states, [:q1]),
           "State [:q1] should be an accepting state"
  end

  test "determinize creates valid DFA structure" do
    nfa = simple_nfa()
    dfa = AutomataExercise.determinize(nfa)

    assert Enum.all?(dfa.states, &is_list/1),
           "All DFA states should be lists"

    assert Enum.member?(dfa.states, dfa.initial_state),
           "Initial state must be in states"
  end

  @nfa %AutomataExercise.Automata{
    initial_state: :s0,
    accepted_states: [:s10],
    states: [:s0, :s1, :s2, :s3, :s4, :s5, :s6, :s7, :s8, :s9, :s10],
    transitions: %{
      :s0  => %{a: [], b: [], epsilon: [:s1]},
      :s1  => %{a: [], b: [], epsilon: [:s2, :s3]},
      :s2  => %{a: [:s4], b: [], epsilon: []},
      :s3  => %{a: [], b: [:s5], epsilon: []},
      :s4  => %{a: [], b: [], epsilon: [:s1, :s6]},
      :s5  => %{a: [], b: [], epsilon: [:s3, :s6]},
      :s6  => %{a: [], b: [], epsilon: [:s7]},
      :s7  => %{a: [:s8], b: [], epsilon: []},
      :s8  => %{a: [], b: [:s9], epsilon: []},
      :s9  => %{a: [], b: [:s10], epsilon: []},
      :s10 => %{a: [], b: [], epsilon: []}
    }
  }

  defp in_accepted?(state, dfa) do
    Enum.any?(dfa.accepted_states, fn s -> Enum.sort(s) == Enum.sort(state) end)
  end

  defp not_accepted?(nil, _dfa), do: true
  defp not_accepted?(state, dfa), do: not in_accepted?(state, dfa)

  test "initial DFA state contains ε-closure of s0" do
    dfa = AutomataExercise.e_determinize(@nfa)

    assert Enum.sort(dfa.initial_state) == Enum.sort([:s0, :s1, :s2, :s3])
  end

  test "every DFA accepted state contains :s10" do
    dfa = AutomataExercise.e_determinize(@nfa)

    assert dfa.accepted_states != []
    Enum.each(dfa.accepted_states, fn s ->
      assert :s10 in s
    end)
  end

  test "all DFA transition targets are non-empty lists" do
    dfa = AutomataExercise.e_determinize(@nfa)

    Enum.each(dfa.transitions, fn {_state, sym_map} ->
      Enum.each(sym_map, fn {_sym, target} ->
        assert is_list(target) and target != []
      end)
    end)
  end

  test "string 'aabb' is accepted" do
    dfa = AutomataExercise.e_determinize(@nfa)

    after_a    = get_in(dfa.transitions, [dfa.initial_state, :a])
    after_aa   = get_in(dfa.transitions, [after_a, :a])
    after_aab  = get_in(dfa.transitions, [after_aa, :b])
    after_aabb = get_in(dfa.transitions, [after_aab, :b])

    assert after_aabb != nil
    assert in_accepted?(after_aabb, dfa)
  end

  test "string 'babb' is accepted" do
    dfa = AutomataExercise.e_determinize(@nfa)

    after_b    = get_in(dfa.transitions, [dfa.initial_state, :b])
    after_ba   = get_in(dfa.transitions, [after_b, :a])
    after_bab  = get_in(dfa.transitions, [after_ba, :b])
    after_babb = get_in(dfa.transitions, [after_bab, :b])

    assert after_babb != nil
    assert in_accepted?(after_babb, dfa)
  end

  test "string 'a' alone is not accepted" do
    dfa = AutomataExercise.e_determinize(@nfa)

    after_a = get_in(dfa.transitions, [dfa.initial_state, :a])
    assert not_accepted?(after_a, dfa)
  end

  test "string 'ab' alone is not accepted" do
    dfa = AutomataExercise.e_determinize(@nfa)

    after_a  = get_in(dfa.transitions, [dfa.initial_state, :a])
    after_ab = get_in(dfa.transitions, [after_a, :b])
    assert not_accepted?(after_ab, dfa)
  end

  test "string 'bb' alone is not accepted" do
    dfa = AutomataExercise.e_determinize(@nfa)

    after_b  = get_in(dfa.transitions, [dfa.initial_state, :b])
    after_bb = get_in(dfa.transitions, [after_b, :b])
    assert not_accepted?(after_bb, dfa)
  end
end
