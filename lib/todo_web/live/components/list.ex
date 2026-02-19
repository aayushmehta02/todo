defmodule TodoWeb.List do
  use TodoWeb, :live_component
  alias Todo.Items

  def mount(socket) do
    {:ok, assign(socket, editing: false, adding_subtask: false, expanded_ids: %{})}
  end

  def update(assigns, socket) do
    statuses = Ecto.Enum.values(Todo.Items.Item, :status)

    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:selected, fn -> false end)
     |> assign(:statuses, statuses)}
  end

  @spec handle_event(<<_::32, _::_*8>>, any(), any()) :: {:noreply, any()}
  def handle_event("toggle_select", _, socket) do
    send(self(), {:toggle_select, socket.assigns.item.id})
    {:noreply, socket}
  end

  def handle_event("edit", _, socket) do
    new_socket = assign(socket, :editing, true)

    {:noreply, new_socket}
  end

  def handle_event("cancel", _, socket) do
    {:noreply, assign(socket, :editing, false)}
  end

  def handle_event("save", %{"item" => params}, socket) do
    case Items.update_item(socket.assigns.item, params) do
      {:ok, _item} ->
        send(self(), :refresh_items)
        {:noreply, assign(socket, :editing, false)}

      {:error, _changeset} ->
        {:noreply, socket}
    end
  end

  def handle_event("change_status", %{"_target" => ["status"], "status" => params}, socket) do
    case Items.update_item(socket.assigns.item, %{status: params}) do
      {:ok, _item} ->
        send(self(), :refresh_items)
        {:noreply, socket}

      {:error, _changeset} ->
        {:noreply, socket}
    end
  end

  def handle_event("delete", _, socket) do
    case Items.delete_item(socket.assigns.item) do
      {:ok, _item} ->
        send(self(), :refresh_items)
        {:noreply, socket}

      {:error, _changeset} ->
        {:noreply, socket}
    end
  end

  def handle_event("toggle_like", _, socket) do
    case Items.toggle_like(socket.assigns.item) do
      {:ok, _item} ->
        send(self(), :refresh_items)
        {:noreply, socket}

      {:error, _changeset} ->
        {:noreply, socket}
    end
  end

  def handle_event("toggle_add_subtask", _, socket) do
    {:noreply, assign(socket, :adding_subtask, !socket.assigns.adding_subtask)}
  end

  def handle_event("cancel_subtask", _, socket) do
    {:noreply, assign(socket, :adding_subtask, false)}
  end

  def handle_event("save_subtask", %{"subtask" => %{"title" => title}}, socket) do
    params = %{
      title: title,
      parent_id: socket.assigns.item.id,
      user_id: socket.assigns.item.user_id,
      status: :pending
    }

    case Items.create_item(params) do
      {:ok, _} ->
        send(self(), :refresh_items)
        {:noreply, assign(socket, :adding_subtask, false)}

      {:error, _} ->
        {:noreply, socket}
    end
  end

  def handle_event("toggle_button", params, socket) do
    id = String.to_integer(params["id"])
    new_expanded_ids = Map.update(socket.assigns.expanded_ids, id, true, &(!&1))

    {:noreply, assign(socket, expanded_ids: new_expanded_ids)}
  end

  defp status_class(:completed), do: "bg-green-50 text-green-700 ring-green-600/20"
  defp status_class(:in_progress), do: "bg-yellow-50 text-yellow-800 ring-yellow-600/20"
  defp status_class(:pending), do: "bg-gray-50 text-gray-600 ring-gray-500/10"
  defp status_class(_), do: "bg-gray-50 text-gray-600 ring-gray-500/10"

  def render(assigns) do
    ~H"""
    <div>
      <tr class="hover:bg-gray-50 group transition-colors duration-150 ease-in-out">
        <td class="relative whitespace-nowrap py-4 pl-4 pr-3 text-sm sm:pl-6 w-12">
          <input
            type="checkbox"
            checked={@selected}
            phx-click="toggle_select"
            phx-target={@myself}
            class="h-4 w-4 rounded border-gray-300 text-indigo-600 focus:ring-indigo-600 cursor-pointer"
          />
        </td>

        <td class="whitespace-nowrap px-3 py-4 text-sm text-gray-900 w-full">
          <%= if @editing do %>
            <form phx-submit="save" phx-target={@myself} class="flex w-full items-center gap-2">
              <input
                name="item[title]"
                value={@item.title}
                class="block w-full rounded-md border-0 py-1.5 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-sm sm:leading-6"
                autofocus
              />
              <textarea
                id="description"
                name="item[description]"
                rows="2"
                value={@item.description}
                class="block w-full border-0 p-0 text-gray-900 placeholder:text-gray-400 focus:ring-0 sm:text-sm sm:leading-6 resize-none"
                placeholder="Add a description (optional)"
              ><%= @item.description %></textarea>
              <div class="flex items-center gap-1">
                <button
                  type="submit"
                  class="rounded-md p-1.5 text-green-600 hover:bg-green-50 transition-colors"
                  title="Save"
                >
                  <.icon name="hero-check" class="h-5 w-5" />
                </button>
                <button
                  type="button"
                  phx-click="cancel"
                  phx-target={@myself}
                  class="rounded-md p-1.5 text-gray-400 hover:text-gray-600 hover:bg-gray-50 transition-colors"
                  title="Cancel"
                >
                  <.icon name="hero-x-mark" class="h-5 w-5" />
                </button>
              </div>
            </form>
          <% else %>
            <%= if @adding_subtask do %>
              <form
                phx-submit="save_subtask"
                phx-target={@myself}
                class="mb-2 flex w-full items-center gap-2"
              >
                <input
                  name="subtask[title]"
                  placeholder="Subtask title"
                  class="block w-full rounded-md border-0 py-1 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-xs sm:leading-6"
                  autofocus
                />
                <button
                  type="submit"
                  class="rounded-md p-1 text-green-600 hover:bg-green-50 transition-colors"
                  title="Add"
                >
                  <.icon name="hero-check" class="h-4 w-4" />
                </button>
                <button
                  type="button"
                  phx-click="cancel_subtask"
                  phx-target={@myself}
                  class="rounded-md p-1 text-gray-400 hover:text-gray-600 hover:bg-gray-50 transition-colors"
                  title="Cancel"
                >
                  <.icon name="hero-x-mark" class="h-4 w-4" />
                </button>
              </form>
            <% end %>
            <div class="flex items-center gap-2">
              <button
                phx-click="toggle_like"
                phx-target={@myself}
                class="focus:outline-none transition-transform active:scale-95"
              >
                <%= if @item.is_liked do %>
                  <.icon name="hero-heart-solid" class="h-5 w-5 text-red-500" />
                <% else %>
                  <.icon
                    name="hero-heart"
                    class="h-5 w-5 text-gray-400 hover:text-red-500 transition-colors"
                  />
                <% end %>
              </button>

              <span class={"block truncate font-medium #{if @item.status == :completed, do: "line-through text-gray-500", else: "text-gray-900"}"}>
                {@item.title}
              </span>

              <div class="flex flex-wrap gap-1">
                <%= if Ecto.assoc_loaded?(@item.categories) do %>
                  <%= for cat <- @item.categories do %>
                    <span class="px-2 py-0.5 rounded text-xs font-medium bg-indigo-100 text-indigo-800">
                      {cat.title}
                    </span>
                  <% end %>
                <% end %>
              </div>
            </div>
            <span class={"block truncate pl-7 text-gray-500 #{if @item.status == :completed, do: "line-through", else: ""}"}>
              {@item.description}
            </span>
          <% end %>
        </td>

        <td class="relative whitespace-nowrap py-4 pl-3 pr-4 text-right text-sm font-medium sm:pr-6 w-24">
          <%= if !@editing do %>
            <div class="flex items-center justify-end gap-2 opacity-0 group-hover:opacity-100 transition-opacity duration-150">
              <button
                phx-click="toggle_add_subtask"
                phx-target={@myself}
                class="text-indigo-600 hover:text-indigo-900 transition-colors"
                title="Add Subtask"
              >
                <.icon name="hero-plus" class="h-5 w-5" />
              </button>

              <button
                phx-click="edit"
                phx-target={@myself}
                class="text-indigo-600 hover:text-indigo-900 transition-colors"
                title="Edit"
              >
                <.icon name="hero-pencil-square" class="h-5 w-5" />
              </button>

              <button
                phx-click="delete"
                phx-target={@myself}
                class="text-red-600 hover:text-red-900 transition-colors"
                title="Delete"
              >
                <.icon name="hero-trash" class="h-5 w-5" />
              </button>
            </div>
          <% end %>
        </td>

        <td class="whitespace-nowrap px-3 py-4 text-sm">
          <div class="flex items-center gap-2">
            <form phx-change="change_status" phx-target={@myself}>
              <div class={"relative inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ring-1 ring-inset #{status_class(@item.status)}"}>
                <select
                  name="status"
                  class="appearance-none block border-0 bg-transparent p-0 pr-5 text-inherit focus:ring-0 cursor-pointer z-10"
                >
                  <option
                    :for={status <- @statuses}
                    value={status}
                    selected={@item.status == status}
                    class="bg-white text-gray-900"
                  >
                    {status |> Atom.to_string() |> String.replace("_", " ") |> String.capitalize()}
                  </option>
                </select>
                <div class="pointer-events-none absolute right-1.5 top-1/2 -translate-y-1/2 text-current opacity-60">
                  <.icon name="hero-chevron-down" class="h-3 w-3" />
                </div>
              </div>
            </form>

            <%= if Ecto.assoc_loaded?(@item.children) do %>

              <button
                type="button"
                phx-click="toggle_button"
                phx-value-id={@item.id}
                phx-value={@item.id}
                phx-target={@myself}
                class="p-1 hover:bg-gray-100 rounded-full transition-colors"
              >
                <.icon
                  id={"icon-#{@item.id}"}
                  name="hero-chevron-down"
                  class="h-4 w-4 text-gray-400 transition-transform duration-200"
                />
              </button>
            <% end %>
          </div>
        </td>
      </tr>
      <%= if @expanded_ids[@item.id]   do %>
        <tr id={"subtasks-#{@item.id}"} class="bg-gray-50/50 border-l-4 border-indigo-400">
          <td colspan="5" class="py-3 pl-12 pr-4">
            <div class="flex flex-col gap-2">
              <h4 class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Subtasks</h4>
              <%= for child <-  @item.children do %>
                <div class="flex items-center justify-between group/sub py-1 border-b border-gray-100 last:border-0">
                  <div class="flex items-center gap-3">
                    <input
                      type="checkbox"
                      checked={child.status == :completed}
                      class="h-3.5 w-3.5 rounded border-gray-300 text-indigo-600"
                    />
                    <span class={[
                      "text-sm",
                      child.status == :completed && "line-through text-gray-400"
                    ]}>
                      {child.title}
                    </span>
                  </div>
                  <button class="opacity-0 group-hover/sub:opacity-100 text-gray-400 hover:text-red-500 transition-opacity">
                    <.icon name="hero-trash" class="h-4 w-4" />
                  </button>
                </div>
              <% end %>
            </div>
          </td>
        </tr>
      <% end %>
    </div>
    """
  end

  def handle_info({:update_rating, _id, rating}, socket) do
    case Items.update_item(socket.assigns.item, %{rating: rating}) do
      {:ok, _} ->
        send(self(), :refresh_items)
        {:noreply, socket}

      _ ->
        {:noreply, socket}
    end
  end
end
