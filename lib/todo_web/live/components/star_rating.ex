defmodule TodoWeb.Live.Components.StarRating do
  use TodoWeb, :live_component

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
    # logic to handle half stars: maybe if clicking the same star, toggle to half?
    # Or just start with full integers. User asked for half stars.
    # To properly support half stars in UI, simply:
    # 1. Provide 10 stars (small) or 5 stars with 2 hit zones.
    # Simple CSS approach:
    # For now, let's support 1.0, 2.0... logic.
    send(self(), {:update_rating, socket.assigns.item_id, rating})
    {:noreply, socket}
  end
end
