# MyApp

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://phoenix.hexdocs.pm/deployment.html).

## Trivia game — LiveView 1.1 baseline

This app includes a single-player trivia game at [`/trivia`](http://localhost:4000/trivia),
written as a **LiveView 1.1 baseline**. It deliberately uses only pre-1.2 idioms: a
conventional external JS hook (`assets/js/answer_feedback.js`, registered in `app.js`),
plain global CSS animations in `app.css`, and a server that pushes only a plain-data
`"reveal"` payload via `push_event/3`.

A later step upgrades it to LiveView 1.2, migrating exactly three things:

1. **Server-composed JS commands** replace the hook's branching logic — the hook stays,
   but becomes a thin executor that runs whatever `Phoenix.LiveView.JS` commands the server sends.
2. **Colocated CSS** replaces the global feedback styles in `app.css`.
3. **Colocated hooks** replace the external, `app.js`-registered hook.

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://phoenix.hexdocs.pm/overview.html
* Docs: https://phoenix.hexdocs.pm
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
