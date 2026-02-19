defmodule Todo.Items do
  @moduledoc """
  The Items context.
  """

  import Ecto.Query, warn: false
  alias Todo.Repo
  alias Todo.Items.Item
  alias Todo.Items.Category

  @doc """
  Returns the list of items.

  ## Examples

      iex> list_items()
      [%Item{}, ...]

  """
  def list_items(user_id, opts \\ []) do
    Item
    |> where(user_id: ^user_id)
    |> where([i], is_nil(i.parent_id))
    |> preload([:categories, children: :categories])
    |> filter_items(opts)
    |> order_by(desc: :id)
    |> paginate(opts)
    |> Repo.all()
  end

  def count_items(user_id, opts \\ []) do
    Item
    |> where(user_id: ^user_id)
    |> where([i], is_nil(i.parent_id))
    |> filter_items(opts)
    |> Repo.aggregate(:count, :id)
  end

  def list_categories(user_id) do
    Category
    |> where(user_id: ^user_id)
    |> Repo.all()
  end

  def create_category(attrs) do
    %Category{}
    |> Category.changeset(attrs)
    |> Repo.insert()
  end

  defp filter_items(query, opts) do
    query
    |> filter_by_search(opts[:search])
    |> filter_by_status(opts[:status])
    |> filter_by_is_liked(opts[:is_liked])
  end

  defp filter_by_search(query, ""), do: query
  defp filter_by_search(query, nil), do: query

  defp filter_by_search(query, search) do
    where(query, [i], like(i.title, ^"%#{search}%"))
  end

  defp filter_by_status(query, ""), do: query
  defp filter_by_status(query, nil), do: query
  defp filter_by_status(query, "all"), do: query

  defp filter_by_status(query, status) do
    where(query, [i], i.status == ^status)
  end

  defp filter_by_is_liked(query, true), do: where(query, [i], i.is_liked == true)
  defp filter_by_is_liked(query, _), do: query

  defp paginate(query, opts) do
    page = opts[:page] || 1
    per_page = opts[:per_page] || 5
    offset = (page - 1) * per_page

    query
    |> limit(^per_page)
    |> offset(^offset)
  end

  @doc """
  Gets a single item.

  Raises `Ecto.NoResultsError` if the Item does not exist.

  ## Examples

      iex> get_item!(123)
      %Item{}

      iex> get_item!(456)
      ** (Ecto.NoResultsError)

  """
  def get_item!(id), do: Repo.get!(Item, id)

  @doc """
  Creates a item.

  ## Examples

      iex> create_item(%{field: value})
      {:ok, %Item{}}

      iex> create_item(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_item(attrs) do

  category_ids = Map.get(attrs, "category_ids", [])
  categories = Repo.all(from c in Todo.Items.Category, where: c.id in ^category_ids)

  %Item{}
  |> Item.changeset(attrs, categories) # Pass the structs here
  |> Repo.insert()
end

  @doc """
  Updates a item.

  ## Examples

      iex> update_item(item, %{field: new_value})
      {:ok, %Item{}}

      iex> update_item(item, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
 def update_item(%Item{} = item, attrs) do
  categories =
    if ids = Map.get(attrs, "category_ids") do
      Repo.all(from c in Category, where: c.id in ^ids)
    else
      # Ensure existing categories are loaded so put_assoc doesn't delete them
      item = Repo.preload(item, :categories)
      item.categories
    end

  item
  |> Repo.preload(:categories)
  |> Item.changeset(attrs, categories) # passing the 3rd argument explicitly
  |> Repo.update()
end



  @doc """
  Deletes a item.

  ## Examples

      iex> delete_item(item)
      {:ok, %Item{}}

      iex> delete_item(item)
      {:error, %Ecto.Changeset{}}

  """
  def delete_item(%Item{} = item) do
    Repo.delete(item)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking item changes.

  ## Examples

      iex> change_item(item)
      %Ecto.Changeset{data: %Item{}}

  """
  def change_item(%Item{} = item, attrs \\ %{}) do
    item = Repo.preload(item, :categories)
  Item.changeset(item, attrs, item.categories)
  end

  def toggle_like(%Item{} = item) do
    update_item(item, %{is_liked: !item.is_liked})
  end
end
