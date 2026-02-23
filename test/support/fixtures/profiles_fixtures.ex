defmodule Todo.ProfilesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Todo.Profiles` context.
  """

  @doc """
  Generate a profile.
  """
  def profile_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{

      })

    {:ok, profile} = Todo.Profiles.create_profile(scope, attrs)
    profile
  end
end
