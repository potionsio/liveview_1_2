export const AnswerFeedback = {
  mounted() {
    this.handleEvent("reveal", (payload) => this.reveal(payload));
  },

  reveal({ status, correct_index, selected_index }) {
    const buttons = Array.from(this.el.querySelectorAll("[data-index]"));

    buttons.forEach((btn) => {
      const idx = Number(btn.dataset.index);

      btn.classList.remove("choice--correct", "choice--wrong", "choice--dim");
      btn.disabled = true;

      if (idx === correct_index) {
        btn.classList.add("choice--correct");
      } else if (idx === selected_index && status === "wrong") {
        btn.classList.add("choice--wrong");
      } else {
        btn.classList.add("choice--dim");
      }
    });
  },
};
