defmodule TodoWeb.Index do
  alias Todo.Items
  use TodoWeb, :live_view

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(page: 1, per_page: 5, search: "", status: "all", is_liked: false)
      |> fetch_items()

    {:ok, socket}
  end

  def handle_event("nav", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(page: String.to_integer(page))
     |> fetch_items()}
  end

  def handle_event("search", %{"_target" => ["search"], "search" => search}, socket) do
    {:noreply, assign(socket, search: search, page: 1) |> fetch_items()}
  end

  def handle_event("filter", %{"status" => "liked"}, socket) do
    {:noreply, assign(socket, status: "liked", is_liked: true, page: 1) |> fetch_items()}
  end

  def handle_event("filter", %{"status" => status}, socket) do
    {:noreply, assign(socket, status: status, is_liked: false, page: 1) |> fetch_items()}
  end

  def handle_event("update_per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(per_page: String.to_integer(per_page), page: 1)
     |> fetch_items()}
  end

  def handle_event("update_per_page", _params, _socket) do
    # put_flash invalid
  end

  def handle_info(:refresh_items, socket) do
    {:noreply, fetch_items(socket)}
  end

  defp fetch_items(socket) do
    user_id = socket.assigns.current_scope.user.id
    page = socket.assigns.page
    per_page = socket.assigns.per_page
    search = socket.assigns.search
    status = socket.assigns.status
    is_liked = socket.assigns.is_liked

    status_filter =
      if status in ["all", "liked"], do: "all", else: String.to_existing_atom(status)

    items =
      Items.list_items(user_id,
        page: page,
        per_page: per_page,
        search: search,
        status: status_filter,
        is_liked: is_liked
      )

    grouped_tasks = Enum.group_by(items, & &1.parent_id)
    dbg(grouped_tasks)

    count = Items.count_items(user_id, search: search, status: status_filter, is_liked: is_liked)

    category = Items.list_categories(user_id)

    assign(socket, grouped_tasks: grouped_tasks, total_count: count, categories: category)
  end

  defp additional_filters(assigns) do
    ~H"""
    <div class="flex items-center gap-2 mb-4">
      <h3 class="text-sm font-medium text-gray-700">Filter by:</h3>
      <div class="flex rounded-md shadow-sm">
        <%= for {status, label} <- [{"all", "All"}, {"in_progress", "In Progress"}, {"pending", "Pending"}, {"completed", "Completed"}, {"liked", "Liked"}] do %>
          <button
            phx-click="filter"
            phx-value-status={status}
            class={"
              relative inline-flex items-center px-3 py-1.5 text-sm font-medium ring-1 ring-inset focus:z-10
              #{if @status == status, do: "bg-indigo-600 text-white ring-indigo-600 z-10", else: "bg-white text-gray-900 ring-gray-300 hover:bg-gray-50"}
              #{if status == "all", do: "rounded-l-md"}
              #{if status == "liked", do: "rounded-r-md"}
              #{if status not in ["all", "liked"], do: "-ml-px"}
            "}
          >
            {label}
          </button>
        <% end %>
      </div>
    </div>
    """
  end

  # defp flatten(items, depth \\ 0) do
  #   Enum.flat_map(items, fn item ->
  #     children = if Ecto.assoc_loaded?(item.children), do: item.children, else: []
  #     result = [{item, depth}] ++ flatten(children, depth + 1)
  #     dbg(result)
  #   end)
  # end

  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-3xl px-4 py-8 sm:px-6 lg:px-8">
      <div class="mb-8 flex items-center justify-between">
        <div>
          <h1 class="text-2xl font-bold leading-7 text-gray-900 sm:truncate sm:text-3xl sm:tracking-tight">
            Todo List
          </h1>
          <p class="mt-1 text-sm text-gray-500">Manage your tasks efficienty.</p>
        </div>
      </div>
      <div class="mb-4 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <.live_component
          module={TodoWeb.Categories}
          id="new-category"
          current_user={@current_scope.user}
        />
      </div>

      <div class="mb-4 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <.live_component
          module={TodoWeb.Input}
          id="new-item"
          current_user={@current_scope.user}
          categories={@categories}
        />
      </div>

      <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4">
        <form class="w-full sm:w-64" phx-submit="prevent_submit">
          <input
            type="text"
            name="search"
            value={@search}
            placeholder="Search tasks..."
            class="block w-full rounded-md border-0 py-1.5 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-sm sm:leading-6"
            phx-change="search"
            phx-debounce="300"
          />
        </form>
        <.additional_filters status={@status} />
      </div>
      <div class="overflow-hidden bg-white shadow sm:rounded-lg border border-gray-200">
        <table class="min-w-full divide-y divide-gray-300">
          <thead class="bg-gray-50">
            <tr>
              <th
                scope="col"
                class="py-3.5 pl-4 pr-3 text-left text-sm font-semibold text-gray-900 sm:pl-6 w-12"
              >
                <span class="sr-only">Select</span>
              </th>
              <th scope="col" class="px-3 py-3.5 text-left text-sm font-semibold text-gray-900">
                Task
              </th>
              <th scope="col" class="relative py-3.5 pl-3 pr-4 sm:pr-6">
                <span class="sr-only">Edit</span>
              </th>
            </tr>
          </thead>
          <tbody class="divide-y divide-gray-200 bg-white">
            <%= for child <- (Map.get(@grouped_tasks, nil, [])) do %>
              <.live_component
                module={TodoWeb.List}
                id={child.id}
                item={child}
                grouped_tasks = {@grouped_tasks}
              />
            <% end %>
          </tbody>
        </table>
      </div>
      <div class="mt-4 flex items-center justify-between border-t border-gray-200 bg-white px-4 py-3 sm:px-6">
        <div class="flex flex-1 justify-between sm:hidden">
          <button
            phx-click="nav"
            phx-value-page={@page - 1}
            disabled={@page == 1}
            class="relative inline-flex items-center rounded-md border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            Previous
          </button>
          <button
            phx-click="nav"
            phx-value-page={@page + 1}
            disabled={@page * @per_page >= @total_count}
            class="relative ml-3 inline-flex items-center rounded-md border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            Next
          </button>
        </div>
        <div class="hidden sm:flex sm:flex-1 sm:items-center sm:justify-between">
          <div>
            <p class="text-sm text-gray-700">
              Showing <span class="font-medium">{(@page - 1) * @per_page + 1}</span>
              to <span class="font-medium">{min(@page * @per_page, @total_count)}</span>
              of <span class="font-medium">{@total_count}</span>
              results
            </p>
          </div>
          <div class="flex items-center gap-x-4">
            <form phx-change="update_per_page" class="flex items-center gap-x-2">
              <label for="per_page" class="text-sm text-gray-700">Show</label>
              <select
                name="per_page"
                id="per_page"
                class="block w-full rounded-md border-0 py-1.5 pl-3 pr-10 text-gray-900 ring-1 ring-inset ring-gray-300 focus:ring-2 focus:ring-indigo-600 sm:text-sm sm:leading-6"
              >
                <option value="5" selected={@per_page == 5}>5</option>
                <option value="10" selected={@per_page == 10}>10</option>
                <option value="15" selected={@per_page == 15}>15</option>
                <option value="20" selected={@per_page == 20}>20</option>
              </select>
            </form>
            <nav class="isolate inline-flex -space-x-px rounded-md shadow-sm" aria-label="Pagination">
              <button
                phx-click="nav"
                phx-value-page={@page - 1}
                disabled={@page == 1}
                class="relative inline-flex items-center rounded-l-md px-2 py-2 text-gray-400 ring-1 ring-inset ring-gray-300 hover:bg-gray-50 focus:z-20 focus:outline-offset-0 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <span class="sr-only">Previous</span>
                <.icon name="hero-chevron-left" class="h-5 w-5" />
              </button>
              <button
                phx-click="nav"
                phx-value-page={@page + 1}
                disabled={@page * @per_page >= @total_count}
                class="relative inline-flex items-center rounded-r-md px-2 py-2 text-gray-400 ring-1 ring-inset ring-gray-300 hover:bg-gray-50 focus:z-20 focus:outline-offset-0 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <span class="sr-only">Next</span>
                <.icon name="hero-chevron-right" class="h-5 w-5" />
              </button>
            </nav>
          </div>
        </div>
      </div>
    </div>
    """
  end
end
