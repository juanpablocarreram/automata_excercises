defmodule AutomataExercise do
  defmodule Automata do
    defstruct initial_state: :q0, accepted_states: [:q3], transitions: %{:q0 => %{a: [:q0,:q1], b: [:q0], epsilon: []}, :q1 => %{a: [], b: [:q2], epsilon: [:q2]}, :q2 => %{a: [], b: [:q3], epsilon: [:q0]}, :q3 => %{a: [], b: [], epsilon: []}}, states: [:q0, :q1, :q2, :q3]
  end
  def convertAutomataToDot(automata) do
    string = """
    digraph G {
    #{if automata.initial_state in automata.accepted_states do "\t\"#{stringize_set(automata.initial_state)}\" [shape=doublecircle];" else "\t\"#{stringize_set(automata.initial_state)}\" [shape=circle];" end}
    #{Enum.map(automata.accepted_states, fn state -> if state != automata.initial_state do "\t\"#{stringize_set(state)}\" [shape=doublecircle];" else "" end end) |> Enum.join("\n")}
    #{Enum.map(automata.states, fn state -> if state in automata.accepted_states do "" else "\t\"#{stringize_set(state)}\" [shape=circle];" end end) |> Enum.join("\n")}
    #{Enum.map(automata.transitions, fn {state, transitions} -> Enum.map(transitions, fn {symbol, next_states} -> Enum.map(next_states, fn next_state -> "\t\"#{stringize_set(state)}\" -> \"#{stringize_set(next_state)}\" [label=\"#{symbol}\"];" end) end) end) |> List.flatten() |> Enum.join("\n")}
    start [shape=none]
    start -> "#{stringize_set(automata.initial_state)}"
    }
    """
    File.write!("automata.dot", string)
    string
  end
  #Example power set function usage:
  #input:[:q0, :q1,:q2]
  #output: [[], [:q2], [:q1], [:q1, :q2], [:q0], [:q0, :q2], [:q0, :q1], [:q0, :q1, :q2]]
  def power_set([]), do: [[]]
  def power_set([head|tail]) do
    rest = power_set(tail)
    rest ++ Enum.map(rest, fn x -> [head|x] end) ++ [[head]]
  end
  def stringize_set(set) do
    if is_atom(set) do
      "[" <> to_string(set) <> "]"
    else
      "[" <> Enum.join(set, ",") <> "]"
    end
  end
  def determinize(non_deterministic_automata) do
    deterministicStates = power_set(non_deterministic_automata.states)
    deterministicInitialState = [non_deterministic_automata.initial_state]
    deterministicAcceptedStates = Enum.filter(deterministicStates, fn state -> Enum.any?(state, fn s -> s in non_deterministic_automata.accepted_states end) end)
    deterministicTransitions = Enum.map(deterministicStates, fn state_set ->
      symbol_to_next = Enum.reduce(non_deterministic_automata.transitions, %{}, fn {nfa_state, nfa_transitions}, acc ->
        if nfa_state in state_set do
          Enum.reduce(nfa_transitions, acc, fn {symbol, next_states}, symbol_acc ->
            existing = Map.get(symbol_acc, symbol, [])
            Map.put(symbol_acc, symbol, Enum.uniq(existing ++ next_states))
          end)
        else
          acc
        end
      end)
      dfa_symbol_map = Enum.reduce(symbol_to_next, %{}, fn {symbol, combined_states}, acc ->
        Map.put(acc, symbol, [combined_states])
      end)
      {state_set, dfa_symbol_map}
    end)
    deterministicAutomata = %Automata{initial_state: deterministicInitialState, accepted_states: deterministicAcceptedStates, transitions: Map.new(deterministicTransitions), states: deterministicStates}
    convertAutomataToDot(deterministicAutomata)
    deterministicAutomata
  end
  #Input: Automata Struct, State or states to apply e-closure on
  #Output: List of states reachable from the given state or states through epsilon transitions
  def e_closure(automata,states)do
    states =
    if not is_list(states) do
      [states]
    else
      states
    end
    Enum.reduce(states,MapSet.new(),fn state, accummulator ->  MapSet.union(accummulator,e_closure_mapset(automata,state))end)
  end
  def e_closure_mapset(automata,state,visited \\ MapSet.new()) do
      if MapSet.member?(visited, state) do
        visited
      else
        visited = MapSet.put(visited, state)
        epsilon_states =
        automata.transitions
        |> Map.get(state, %{})
        |> Map.get(:epsilon, [])
        Enum.reduce(epsilon_states, visited, fn next_state, acc -> e_closure_mapset(automata, next_state, acc) end)
      end
  end
end
