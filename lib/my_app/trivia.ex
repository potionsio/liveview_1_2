defmodule MyApp.Trivia do
  @moduledoc """
  Static question bank: a plain list of maps (`prompt`, three `choices`,
  `correct_index`). No database. `correct_index` is read server-side only and
  must never reach the client before the player guesses.
  """

  @type question :: %{
          prompt: String.t(),
          choices: [String.t()],
          correct_index: non_neg_integer()
        }

  @questions [
    %{
      prompt: "What does the `|>` operator do in Elixir?",
      choices: [
        "Pipes the value on the left as the first argument of the call on the right",
        "Performs a boolean OR between two values",
        "Sends a message to another process"
      ],
      correct_index: 0
    },
    %{
      prompt: "In a Phoenix LiveView, which callback runs first when the LiveView loads?",
      choices: ["handle_event/3", "render/1", "mount/3"],
      correct_index: 2
    },
    %{
      prompt:
        "Which tool should you reach for to render large collections in a LiveView without ballooning server memory?",
      choices: ["A plain list assign", "LiveView streams", "A long-running Agent"],
      correct_index: 1
    },
    %{
      prompt: "What does the `~H` sigil produce in a LiveView module?",
      choices: ["A HEEx template", "A compiled regular expression", "A charlist"],
      correct_index: 0
    },
    %{
      prompt: "How do Elixir processes typically share information?",
      choices: ["Through shared mutable memory", "By passing messages", "Via global variables"],
      correct_index: 1
    }
  ]

  @doc "Returns the full list of questions."
  @spec questions() :: [question()]
  def questions, do: @questions

  @doc "Returns the number of questions in the bank."
  @spec count() :: non_neg_integer()
  def count, do: length(@questions)
end
