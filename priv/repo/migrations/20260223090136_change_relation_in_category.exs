defmodule Todo.Repo.Migrations.ChangeRelationInCategory do
  use Ecto.Migration

  def change do
    alter table(:categories) do
      remove :user_id
      add :user_id, references(:profiles, column: :id, type: :id, on_delete: :delete_all)
    end

  end
end
