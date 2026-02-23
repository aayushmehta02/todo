defmodule TodoWeb.UserLive.Registration do
  use TodoWeb, :live_view

  alias Todo.Profiles
  alias Todo.Profiles.Profile

  def mount(_, session, socket) do
    if session["user_id"] do
      {:ok, redirect(socket, to: "/")}
    else
      changeset = Profiles.change_registration(%Profile{})
      {:ok, assign_form(socket, changeset)}
    end
  end

  def handle_event("save", %{"profile" => profile_params}, socket) do

    case Profiles.create_profile(profile_params) do
      {:ok, _profile} ->
        {:noreply,
         socket
         |> put_flash(:info, "Account created successfully!")
         |> push_navigate(to: "/login")}

      {:error, changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  def handle_event("validate", %{"profile" => profile_params}, socket) do
    changeset =
      Profiles.change_registration(%Profile{}, profile_params)
      |> Map.put(:action, :validate)
    dbg(changeset)

    {:noreply, assign_form(socket, changeset)}
  end

  defp assign_form(socket, changeset) do
    assign(socket, form: to_form(changeset))
  end
end
