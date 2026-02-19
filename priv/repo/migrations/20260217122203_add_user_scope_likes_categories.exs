defmodule Todo.Repo.Migrations.AddUserScopeLikesCategories do
  use Ecto.Migration

  def change do
    alter table(:items) do
      add :user_id, references(:users, on_delete: :delete_all)
      add :is_liked, :boolean, default: false, null: false
      add :category, :string
    end

    create index(:items, [:user_id])
  end
end
