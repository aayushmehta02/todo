defmodule Todo.Profiles do
  @moduledoc """
  The Profiles context.
  """

  import Ecto.Query, warn: false
  alias Todo.Repo

  alias Todo.Profiles.Profile
  alias Todo.Profiles.Scope

  @doc """
  Subscribes to scoped notifications about any profile changes.

  The broadcasted messages match the pattern:

    * {:created, %Profile{}}
    * {:updated, %Profile{}}
    * {:deleted, %Profile{}}

  """
  # def subscribe_profiles(%Scope{} = scope) do
  #   key = scope.user.id

  #   Phoenix.PubSub.subscribe(Todo.PubSub, "user:#{key}:profiles")
  # end

  # defp broadcast_profile(%Scope{} = scope, message) do
  #   key = scope.user.id

  #   Phoenix.PubSub.broadcast(Todo.PubSub, "user:#{key}:profiles", message)
  # end

  @doc """
  Returns the list of profiles.

  ## Examples

      iex> list_profiles(scope)
      [%Profile{}, ...]

  """
  def list_profiles(%Scope{} = scope) do
    Repo.all_by(Profile, user_id: scope.user.id)
  end

  @doc """
  Gets a single profile.

  Raises `Ecto.NoResultsError` if the Profile does not exist.

  ## Examples

      iex> get_profile!(scope, 123)
      %Profile{}

      iex> get_profile!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_profile!(%Scope{} = scope, id) do
    Repo.get_by!(Profile, id: id, user_id: scope.user.id)
  end
  def get_profile!(id) do
  Repo.get!(Profile, id)
end

  @doc """
  Creates a profile.

  ## Examples

      iex> create_profile(scope, %{field: value})
      {:ok, %Profile{}}

      iex> create_profile(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_profile(attrs) do
    dbg(attrs)
    %Profile{}
           |> Profile.changeset(attrs)
           |> Repo.insert()
  end

  def change_registration(%Profile{} = profile, attrs \\ %{}) do
    Profile.changeset(profile, attrs)
  end

  def authenticate(email, password) do
   profile = Repo.get_by(Profile, email: email)

   cond do
    profile == nil ->
      {:error, :not_found}

    profile.password != password ->
      {:error, :invalid_password}

    true ->
      {:ok, profile}
  end

  end

  @doc """
  Updates a profile.

  ## Examples

      iex> update_profile(scope, profile, %{field: new_value})
      {:ok, %Profile{}}

      iex> update_profile(scope, profile, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_profile(%Scope{} = scope, %Profile{} = profile, attrs) do
    true = profile.user_id == scope.user.id

           profile
           |> Profile.changeset(attrs, scope)
           |> Repo.update() do
      # broadcast_profile(scope, {:updated, profile})
      {:ok, profile}
    end
  end

  @doc """
  Deletes a profile.

  ## Examples

      iex> delete_profile(scope, profile)
      {:ok, %Profile{}}

      iex> delete_profile(scope, profile)
      {:error, %Ecto.Changeset{}}

  """
  def delete_profile(%Scope{} = scope, %Profile{} = profile) do
    true = profile.user_id == scope.user.id

    # with {:ok, profile = %Profile{}} <-
           Repo.delete(profile) do
      # broadcast_profile(scope, {:deleted, profile})
      {:ok, profile}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking profile changes.

  ## Examples

      iex> change_profile(scope, profile)
      %Ecto.Changeset{data: %Profile{}}

  """
  # def change_profile(%Scope{} = scope, %Profile{} = profile, attrs \\ %{}) do
  #   true = profile.user_id == scope.user.id

  #   Profile.changeset(profile, attrs, scope)
  # end
end
