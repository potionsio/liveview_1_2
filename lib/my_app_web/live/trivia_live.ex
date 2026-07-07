defmodule MyAppWeb.TriviaLive do
  @moduledoc """
  Single-player trivia game. Correctness is decided server-side: a question's
  `correct_index` stays in assigns until the player guesses, then a plain-data
  `"reveal"` event is pushed for the `AnswerFeedback` hook to render.
  """
  use MyAppWeb, :live_view

  alias MyApp.Trivia

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:questions, Trivia.questions())
     |> assign(:total, Trivia.count())
     |> reset_game()}
  end

  @impl true
  def handle_event("answer", %{"index" => index}, socket) do
    # Guard: ignore clicks once answered or finished, so no duplicate reveal is pushed.
    if socket.assigns.answered? or socket.assigns.finished? do
      {:noreply, socket}
    else
      index = String.to_integer(index)
      question = socket.assigns.question
      correct? = index == question.correct_index

      score = if correct?, do: socket.assigns.score + 1, else: socket.assigns.score

      {:noreply,
       socket
       |> assign(answered?: true, selected_index: index, correct?: correct?)
       |> assign(score: score)
       |> push_event("reveal", %{
         status: if(correct?, do: "correct", else: "wrong"),
         correct_index: question.correct_index,
         selected_index: index
       })}
    end
  end

  def handle_event("next", _params, socket) do
    {:noreply, advance(socket)}
  end

  def handle_event("restart", _params, socket) do
    {:noreply, reset_game(socket)}
  end

  # --- state helpers ---------------------------------------------------------

  defp reset_game(socket) do
    socket
    |> assign(current_index: 0, score: 0)
    |> assign(answered?: false, selected_index: nil, correct?: nil)
    |> assign_current_question()
  end

  defp advance(socket) do
    socket
    |> assign(current_index: socket.assigns.current_index + 1)
    |> assign(answered?: false, selected_index: nil, correct?: nil)
    |> assign_current_question()
  end

  defp assign_current_question(socket) do
    index = socket.assigns.current_index
    question = Enum.at(socket.assigns.questions, index)

    socket
    |> assign(:question, question)
    |> assign(:finished?, is_nil(question))
  end
end
