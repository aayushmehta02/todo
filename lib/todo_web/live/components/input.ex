defmodule TodoWeb.Input do
  use TodoWeb, :live_component
  alias Todo.Items

  def mount(socket) do
    {:ok, assign(socket, item: %{title: "", description: "", category_ids: []})}
  end

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:categories, fn -> [] end)
     |> assign_new(:show_new_category_form, fn -> false end)
     |> assign_new(:item, fn -> %{title: "", description: "", category_ids: []} end)}
  end

  def handle_event("save", %{"item" => params}, socket) do
    params =
      params
      |> Map.put("status", :pending)
      |> Map.put("user_id", socket.assigns.current_user.id)

    case(Items.create_item(params)) do
      {:ok, _item} ->
        send(self(), :refresh_items)

        {:noreply, assign(socket, item: %{title: "", description: "", category_ids: []})}

      {:error, _changeset} ->
        {:noreply, socket}
    end
  end

  def handle_event("validate", %{"item" => item_params}, socket) do
    title = Map.get(item_params, "title", "")
    description = Map.get(item_params, "description", "")
    category_ids = Map.get(item_params, "category_ids", [])

    {:noreply,
     assign(socket,
       item: %{
         title: title,
         description: description,
         category_ids: category_ids
       }
     )}
  end

  def render(assigns) do
    ~H"""
    <div class="mb-8 max-w-2xl mx-auto">
      <div class="bg-white shadow-sm ring-1 ring-gray-900/5 sm:rounded-xl md:col-span-2">
        <form phx-change="validate" phx-submit="save" phx-target={@myself} class="relative">
          <div class="px-4 py-6 sm:p-8">
            <div class="grid grid-cols-1 gap-x-6 gap-y-4 sm:grid-cols-6">
              <div class="sm:col-span-4">
                <label for="title" class="sr-only">Title</label>
                <div class="relative">
                  <input
                    id="title"
                    name="item[title]"
                    type="text"
                    value={@item.title}
                    required
                    class="block w-full border-0 p-0 text-gray-900 placeholder:text-gray-400 focus:ring-0 text-lg font-medium leading-6"
                    placeholder="What needs to be done?"
                  />
                </div>
              </div>

              <div class="sm:col-span-2">
                <label for="category" class="sr-only">Category</label>
                <div class="sm:col-span-full">
                  <label class="text-sm font-medium text-gray-700 mb-2 block">Categories</label>
                  <div class="flex flex-wrap gap-2">
                    <%= for category <- @categories do %>
                      <label class="cursor-pointer">
                        <input
                          type="checkbox"
                          name="item[category_ids][]"
                          value={category.id}
                          checked={"#{category.id}" in @item.category_ids}
                          class="sr-only peer"
                        />
                        <div class="
          px-3 py-1.5 rounded-full border border-gray-200 text-sm font-medium transition-all
          peer-checked:bg-indigo-600 peer-checked:text-white peer-checked:border-indigo-600
          hover:bg-gray-50 peer-focus:ring-2 peer-focus:ring-offset-1 peer-focus:ring-indigo-500
        ">
                          {category.title}
                        </div>
                      </label>
                    <% end %>
                  </div>
                </div>
                <%= if @show_new_category_form do %>
                  <div class="mt-2 flex gap-2">
                    <input
                      type="text"
                      name="category[title]"
                      placeholder="New Category"
                      class="block w-full rounded-md border-0 py-1.5 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-sm sm:leading-6"
                    />
                    <button
                      type="button"
                      phx-click="save_category"
                      phx-target={@myself}
                      class="rounded-md bg-indigo-600 px-2 py-1 text-sm font-semibold text-white shadow-sm hover:bg-indigo-500"
                    >
                      Save
                    </button>
                  </div>
                <% end %>
              </div>

              <div class="sm:col-span-full">
                <label for="description" class="sr-only">Description</label>
                <div class="relative">
                  <textarea
                    id="description"
                    name="item[description]"
                    rows="2"
                    value={@item.description}
                    class="block w-full border-0 p-0 text-gray-900 placeholder:text-gray-400 focus:ring-0 sm:text-sm sm:leading-6 resize-none"
                    placeholder="Add a description (optional)"
                  ><%= @item.description %></textarea>
                </div>
              </div>
            </div>
          </div>
          <div class="flex items-center justify-end gap-x-6 border-t border-gray-900/10 px-4 py-4 sm:px-8">
            <button
              type="submit"
              class="rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-sm hover:bg-indigo-500 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600"
            >
              Add Task
            </button>
          </div>
        </form>
      </div>
    </div>
    """
  end
end
