defmodule Todo.Repo.Migrations.AddFields do
  use Ecto.Migration

  def change do
    alter table(:items) do
      add :title, :string
      add :description, :string
      add :status, :string
    end
  end
end
