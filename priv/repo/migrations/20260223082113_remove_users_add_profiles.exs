defmodule Todo.Repo.Migrations.RemoveUsersAddProfiles do
  use Ecto.Migration

  def change do
    drop constraint(:profiles, "profiles_user_id_fkey")
  drop constraint(:items, "items_user_id_fkey")
  drop constraint(:categories, "categories_user_id_fkey")
  drop constraint(:users_tokens, "users_tokens_user_id_fkey")

  drop table(:users)


    alter table(:items) do
      remove :user_id
      add :user_id, references(:profiles, column: :id, type: :id, on_delete: :delete_all)
    end
  end
end
