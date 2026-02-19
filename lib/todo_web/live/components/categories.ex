defmodule TodoWeb.Categories do
  use TodoWeb, :live_component

  def mount(socket) do
    {:ok, assign(socket, categories: %{title: ""})}
  end

  def handle_event("save", params, socket) do
    title = get_in(params, ["categories", "title"])

    attrs = %{
      "title" => title,
      "user_id" => socket.assigns.current_user.id
    }

    case Todo.Items.create_category(attrs) do
      {:ok, _category} ->
        send(self(), :refresh_items)

        {:noreply, assign(socket, categories: %{title: ""})}

      {:error, %Ecto.Changeset{} = changeset} ->
        IO.inspect(changeset.errors, label: "!!! DATABASE REJECTED SAVE")
        {:noreply, socket}
    end
  end

  def handle_event(
        "validate",
        %{
          "categories" => %{
            "title" => title
          }
        },
        socket
      ) do
    {:noreply, assign(socket, categories: %{title: title})}
  end

  def render(assigns) do
    ~H"""
    <div>
      Create New Categories
      <form phx-change="validate" phx-submit="save" phx-target={@myself}>
        <div class="sm:col-span-4">
          <label for="category-title" class="sr-only">eTitle</label>
          <div class="relative">
            <input
              id="category-title"
              name="categories[title]"
              type="text"
              value={@categories.title}
              required
              class="block w-full border-0 p-0 text-gray-900 placeholder:text-gray-400 focus:ring-0 text-lg font-medium leading-6"
              placeholder="What category needs to be added?"
            />
          </div>
          <div class="flex items-center justify-end gap-x-6 border-t border-gray-900/10 px-4 py-4 sm:px-8">
            <button
              type="submit"
              class="rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-sm hover:bg-indigo-500 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600"
            >
              Add Category
            </button>
          </div>
        </div>
      </form>
    </div>
    """
  end
end
