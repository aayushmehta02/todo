defmodule TodoWeb.List do
  use TodoWeb, :live_component
  alias Todo.Items

  def mount(socket) do
    {:ok, assign(socket, editing: false, adding_subtask: false, expanded_ids: %{})}
  end

  def update(assigns, socket) do
    statuses = Ecto.Enum.values(Todo.Items.Item, :status)
    # assigns = assign_new(assigns, :expanded, fn -> false end)

    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:selected, fn -> false end)
     |> assign_new(:is_child, fn -> false end)
     |> assign_new(:expanded, fn -> false end)
     |> assign(:statuses, statuses)}

  end

  def handle_event("toggle_select", _, socket) do
    send(self(), {:toggle_select, socket.assigns.item.id})
    {:noreply, socket}
  end

  def handle_event("edit", _, socket) do
    {:noreply, assign(socket, :editing, true)}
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

  def handle_event("save_subtask", %{"subtask" => %{"title" => title, "description"=> description}}, socket) do
    params = %{
      title: title,
      description: description,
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

  def handle_event("toggle_expand", _, socket) do
    {:noreply, assign(socket, :expanded, !socket.assigns[:expanded] || false)}
  end

  defp status_class(:completed), do: "bg-green-50 text-green-700 ring-green-600/20"
  defp status_class(:in_progress), do: "bg-yellow-50 text-yellow-800 ring-yellow-600/20"
  defp status_class(:pending), do: "bg-gray-50 text-gray-600 ring-gray-500/10"
  defp status_class(_), do: "bg-gray-50 text-gray-600 ring-gray-500/10"

  def render(assigns) do
  ~H"""
  <div id={"list-item-#{@item.id}"}>
    <div class={"flex items-center gap-3 px-4 py-3 hover:bg-gray-50 group transition-colors duration-150 #{if @is_child, do: "pl-10 bg-gray-50/50 border-l-4 border-indigo-300"}"}>
      <div class="w-5 shrink-0">
        <%= if !@is_child do %>
          <input
            type="checkbox"
            checked={@selected}
            phx-click="toggle_select"
            phx-target={@myself}
            class="h-4 w-4 rounded border-gray-300 text-indigo-600 focus:ring-indigo-600 cursor-pointer"
          />

        <% end %>
      </div>
      <%= if !@is_child do %>
        <button
          phx-click="toggle_like"
          phx-target={@myself}
          class="shrink-0 focus:outline-none transition-transform active:scale-95"
        >
          <%= if @item.is_liked do %>
            <.icon name="hero-heart-solid" class="h-5 w-5 text-red-500" />
          <% else %>
            <.icon name="hero-heart" class="h-5 w-5 text-gray-400 hover:text-red-500 transition-colors" />
          <% end %>
        </button>
      <% end %>
      <div class="flex-1 min-w-0">
        <%= if @editing do %>
          <form phx-submit="save" phx-target={@myself} class="flex w-full items-center gap-2">
            <input
              name="item[title]"
              value={@item.title}
              class="block w-full rounded-md border-0 py-1.5 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-sm sm:leading-6"
              autofocus
            />
              <textarea
                name="item[description]"
                rows="2"
                class="block w-full border-0 p-0 text-gray-900 placeholder:text-gray-400 focus:ring-0 sm:text-sm sm:leading-6 resize-none"
                placeholder="Add a description (optional)"
              ><%= @item.description %></textarea>
            <div class="flex items-center gap-1">
              <button type="submit" class="rounded-md p-1.5 text-green-600 hover:bg-green-50 transition-colors" title="Save">
                <.icon name="hero-check" class="h-5 w-5" />
              </button>
              <button type="button" phx-click="cancel" phx-target={@myself} class="rounded-md p-1.5 text-gray-400 hover:text-gray-600 hover:bg-gray-50 transition-colors" title="Cancel">
                <.icon name="hero-x-mark" class="h-5 w-5" />
              </button>
            </div>
          </form>
        <% else %>
          <%= if @adding_subtask do %>
            <form phx-submit="save_subtask" phx-target={@myself} class="mb-2 flex w-full items-center gap-2">
              <input
                name="subtask[title]"
                placeholder="Subtask title"
                class="block w-full rounded-md border-0 py-1 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-xs sm:leading-6"
                autofocus
              />
              <input
                name="subtask[description]"
                placeholder="Subtask description"
                class="block w-full rounded-md border-0 py-1 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-xs sm:leading-6"
                autofocus
              />
              <button type="submit" class="rounded-md p-1 text-green-600 hover:bg-green-50 transition-colors" title="Add">
                <.icon name="hero-check" class="h-4 w-4" />
              </button>
              <button type="button" phx-click="cancel_subtask" phx-target={@myself} class="rounded-md p-1 text-gray-400 hover:text-gray-600 hover:bg-gray-50 transition-colors" title="Cancel">
                <.icon name="hero-x-mark" class="h-4 w-4" />
              </button>
            </form>
          <% end %>

          <div class="flex items-center gap-2 min-w-0">
            <.link navigate={"/#{@item.id}"} class="flex-1 min-w-0">
              <span class={"block truncate font-medium #{if @item.status == :completed, do: "line-through text-gray-500", else: "text-gray-900"}"}>
                {@item.title}
              </span>
            </.link>

            <%= if !@is_child do %>
              <div class="flex flex-wrap gap-1 shrink-0">
                <%= if Ecto.assoc_loaded?(@item.categories) do %>
                  <%= for cat <- @item.categories do %>
                    <span class="px-2 py-0.5 rounded text-xs font-medium bg-indigo-100 text-indigo-800">
                      {cat.title}
                    </span>
                  <% end %>
                <% end %>
              </div>
            <% end %>
          </div>


            <span class={"block truncate text-sm text-gray-500 #{if @item.status == :completed, do: "line-through"}"}>
              {@item.description}
            </span>
            <div>
          <.live_component module = {TodoWeb.Live.Components.StarRating} id={@item.id} items={@item} rating={@item.rating}/>
          </div>

        <% end %>
      </div>

      <%!-- Action buttons --%>
      <%= if !@editing do %>
        <div class="flex items-center gap-2 opacity-0 group-hover:opacity-100 transition-opacity duration-150 shrink-0">
          <%= if !@is_child do %>
            <button phx-click="toggle_add_subtask" phx-target={@myself} class="text-indigo-600 hover:text-indigo-900 transition-colors" title="Add Subtask">
              <.icon name="hero-plus" class="h-5 w-5" />
            </button>
          <% end %>
          <button phx-click="edit" phx-target={@myself} class="text-indigo-600 hover:text-indigo-900 transition-colors" title="Edit">
            <.icon name="hero-pencil-square" class="h-5 w-5" />
          </button>
          <button phx-click="delete" phx-target={@myself} class="text-red-600 hover:text-red-900 transition-colors" title="Delete">
            <.icon name="hero-trash" class="h-5 w-5" />
          </button>
        </div>
      <% end %>
      <div class="flex items-center gap-2 shrink-0">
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

        <%= if !@is_child && Ecto.assoc_loaded?(@item.children) && length(@item.children) > 0 do %>
          <button
            type="button"
            phx-click="toggle_expand"
            phx-target={@myself}
            class="p-1 hover:bg-gray-100 rounded-full transition-colors"
          >
            <.icon
              name="hero-chevron-down"
              class={"h-4 w-4 text-gray-400 transition-transform duration-200 #{if @expanded, do: "rotate-180"}"}
            />
          </button>
        <% end %>
      </div>
    </div>

    <%!-- Subtasks --%>
    <%= if !@is_child && @expanded && Ecto.assoc_loaded?(@item.children) do %>
      <div id={"subtasks-#{@item.id}"} class="border-l-4 border-indigo-400 ml-4">
        <%= for child <- @item.children do %>
          <.live_component
            module={TodoWeb.List}
            id={"item-#{child.id}"}
            item={child}
            is_child={true}
            statuses={@statuses}
          />
        <% end %>
      </div>
    <% end %>
  </div>
  """
end
end
