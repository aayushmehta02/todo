defmodule Todo.Repo.Migrations.DropUserIdFromProfiles do
  use Ecto.Migration

  def change do
    alter table(:profiles) do
      remove :user_id
    end
  end
end
