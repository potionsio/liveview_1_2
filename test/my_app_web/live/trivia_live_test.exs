defmodule MyAppWeb.TriviaLiveTest do
  use MyAppWeb.ConnCase

  import Phoenix.LiveViewTest

  alias MyApp.Trivia

  describe "mount" do
    test "renders the first question with three choices", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/trivia")

      [first | _] = Trivia.questions()

      assert has_element?(lv, "#prompt", first.prompt)
      assert lv |> element("#choices") |> has_element?()

      for i <- 0..2 do
        assert has_element?(lv, "#trivia button[data-index='#{i}']")
      end
    end

    test "never leaks the answer key to the client before a guess", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/trivia")

      # The correct index is held server-side only; it must not appear in the
      # markup in any form (no data-correct attribute, no serialized key).
      refute html =~ "data-correct"
      refute html =~ "correct_index"
    end
  end

  describe "answering" do
    test "a correct answer pushes a plain-data reveal and bumps the score", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/trivia")

      [first | _] = Trivia.questions()

      lv
      |> element("#trivia button[data-index='#{first.correct_index}']")
      |> render_click()

      # Server pushes only plain data — no JS commands — and only after the guess.
      assert_push_event(lv, "reveal", %{
        status: "correct",
        correct_index: correct_index
      })

      assert correct_index == first.correct_index
      assert has_element?(lv, "#score", "1")
      assert has_element?(lv, "#next-question")
    end

    test "a wrong answer reveals the correct index", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/trivia")

      [first | _] = Trivia.questions()
      wrong_index = Enum.find(0..2, &(&1 != first.correct_index))

      lv
      |> element("#trivia button[data-index='#{wrong_index}']")
      |> render_click()

      assert_push_event(lv, "reveal", %{
        status: "wrong",
        correct_index: correct_index,
        selected_index: selected_index
      })

      assert correct_index == first.correct_index
      assert selected_index == wrong_index
      assert has_element?(lv, "#score", "0")
    end

    test "ignores a second answer on the same question (server-side guard)", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/trivia")

      [first | _] = Trivia.questions()
      wrong_index = Enum.find(0..2, &(&1 != first.correct_index))

      # Answer correctly first: score 1.
      lv
      |> element("#trivia button[data-index='#{first.correct_index}']")
      |> render_click()

      # A second click (a wrong one) must be ignored — score unchanged.
      lv
      |> element("#trivia button[data-index='#{wrong_index}']")
      |> render_click()

      assert has_element?(lv, "#score", "1")
    end
  end

  describe "advancing and finishing" do
    test "playing through every question shows the final score and play again", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/trivia")

      for _ <- 1..Trivia.count() do
        lv |> element("#trivia button[data-index='0']") |> render_click()
        lv |> element("#next-question") |> render_click()
      end

      assert has_element?(lv, "#play-again")
      assert render(lv) =~ "Game over"
      refute has_element?(lv, "#prompt")
    end

    test "play again restarts the game", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/trivia")

      for _ <- 1..Trivia.count() do
        lv |> element("#trivia button[data-index='0']") |> render_click()
        lv |> element("#next-question") |> render_click()
      end

      lv |> element("#play-again") |> render_click()

      assert has_element?(lv, "#choices")
      assert has_element?(lv, "#score", "0")
    end
  end
end
