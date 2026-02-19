defmodule Todo.Repo.Migrations.CreateItemsCategories do
  use Ecto.Migration

  def change do
    create table(:items_categories, primary_key: false) do
    add :item_id, references(:items, on_delete: :delete_all), primary_key: true
    add :category_id, references(:categories, on_delete: :delete_all), primary_key: true
  end

  # Optional: Indexing for faster lookups
  create index(:items_categories, [:item_id])
  create index(:items_categories, [:category_id])
  end
end
