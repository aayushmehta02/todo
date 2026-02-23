defmodule TodoWeb.UserLive.Login do
  use TodoWeb, :live_view
  alias Todo.Profiles
  alias Todo.Profiles.Scope
  # alias Todo.Profiles.Profile

  def mount(_, session, socket) do
    profile =
      if user_id = session["user_id"] do
        Profiles.get_profile!(user_id)
      end

    scope = Scope.for_user(profile)

    socket = assign(socket, current_scope: scope)

    if scope do
      {:ok, redirect(socket, to: "/")}
    else
      {:ok, assign(socket, form: to_form(%{}, as: "login"))}
    end
  end

  def handle_event("login", %{"login" => %{"email" => email, "password" => password}}, socket) do
    case Profiles.authenticate(email, password) do
      {:ok, profile} ->
        {:noreply,
         socket
         |> put_flash(:info, "Welcome back!")
         |> redirect(to: "/session/#{profile.id}")}

      {:error, _} ->
        {:noreply,
         socket
         |> put_flash(:error, "Invalid credentials")}
    end
  end
end
