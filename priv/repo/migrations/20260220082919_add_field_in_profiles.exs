defmodule Todo.Repo.Migrations.AddFieldInProfiles do
  use Ecto.Migration

  def change do
    alter table(:profiles) do
      add :email, :string
      add :username, :string
      add :password, :string
    end
  end
end
