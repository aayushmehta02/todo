defmodule Todo.Repo.Migrations.AddSubtasksCategoriesRatings do
  use Ecto.Migration

  def change do
    create table(:categories) do
      add :title, :string
      add :color, :string
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:categories, [:user_id])

    alter table(:items) do
      remove :category
      add :category_id, references(:categories, on_delete: :nilify_all)
      add :parent_id, references(:items, on_delete: :delete_all)
      add :rating, :float, default: 0.0
    end

    create index(:items, [:category_id])
    create index(:items, [:parent_id])
  end
end
