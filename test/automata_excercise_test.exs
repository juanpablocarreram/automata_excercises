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
end
