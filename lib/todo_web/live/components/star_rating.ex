defmodule TodoWeb.Live.Components.StarRating do
alias Todo.Items
alias Todo.Items.Item
  use TodoWeb, :live_component

  # def update(assigns, socket) do
  #   {:ok, assign(socket, assigns)}
  # end
    def update(assigns, socket) do

    {:ok, assign(socket, assigns)}
  end
  def render(assigns) do
    ~H"""
    <div class="flex items-center">
      <%= for i <- 1..5 do %>
        <button
          type="button"
          phx-click="rate"
          phx-value-rating={i}
          phx-target={@myself}
          class="focus:outline-none"
        >
          <%= if @rating >= i do %>
            <.icon name="hero-star-solid" class="h-5 w-5 text-yellow-400" />
          <% else %>
            <%= if @rating >= i - 0.5 do %>
              <!-- Simulating half star with full for now as placeholder or use custom SVG -->
              <.icon name="hero-star-solid" class="h-5 w-5 text-yellow-400 opacity-50" />
            <% else %>
              <.icon name="hero-star" class="h-5 w-5 text-gray-300" />
            <% end %>
          <% end %>
        </button>
      <% end %>
    </div>
    """
  end

  def handle_event("rate", %{"rating" => rating}, socket) do
    rating = String.to_integer(rating)
    dbg(socket.assigns)
    case Items.update_item(socket.assigns.items, %{rating: rating}) do
      {:ok, _item}->
      send(self(), :refresh_items)
      {:noreply, socket}

      {:error, __changeset} ->
        {:noreply, socket}
    end
  end
end
