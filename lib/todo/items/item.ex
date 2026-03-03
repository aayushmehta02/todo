defmodule Todo.Items.Item do
  use Ecto.Schema
  import Ecto.Changeset

  schema "items" do
    field :title, :string
    field :description, :string
    field :status, Ecto.Enum, values: [:in_progress, :pending, :completed]
    field :is_liked, :boolean, default: false
    field :rating, :float, default: 0.0

    belongs_to :profiles, Todo.Profiles.Profile, foreign_key: :user_id
    many_to_many :categories, Todo.Items.Category, join_through: "items_categories", on_replace: :delete
    belongs_to :parent, Todo.Items.Item, foreign_key: :parent_id
    has_many :children, Todo.Items.Item, foreign_key: :parent_id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(item, attrs, categories) do
    item
    |> cast(attrs, [
      :title,
      :description,
      :status,
      :is_liked,
      :rating,
      :user_id,
      :parent_id
    ])
    |> validate_required([:title])
    |> foreign_key_constraint(:user_id)
    |> foreign_key_constraint(:parent_id)
    |> put_assoc(:categories, categories)
  end
end
