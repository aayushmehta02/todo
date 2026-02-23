defmodule Todo.ProfilesTest do
  use Todo.DataCase

  alias Todo.Profiles

  describe "profiles" do
    alias Todo.Profiles.Profile

    import Todo.AccountsFixtures, only: [user_scope_fixture: 0]
    import Todo.ProfilesFixtures

    @invalid_attrs %{}

    test "list_profiles/1 returns all scoped profiles" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      profile = profile_fixture(scope)
      other_profile = profile_fixture(other_scope)
      assert Profiles.list_profiles(scope) == [profile]
      assert Profiles.list_profiles(other_scope) == [other_profile]
    end

    test "get_profile!/2 returns the profile with given id" do
      scope = user_scope_fixture()
      profile = profile_fixture(scope)
      other_scope = user_scope_fixture()
      assert Profiles.get_profile!(scope, profile.id) == profile
      assert_raise Ecto.NoResultsError, fn -> Profiles.get_profile!(other_scope, profile.id) end
    end

    test "create_profile/2 with valid data creates a profile" do
      valid_attrs = %{}
      scope = user_scope_fixture()

      assert {:ok, %Profile{} = profile} = Profiles.create_profile(scope, valid_attrs)
      assert profile.user_id == scope.user.id
    end

    test "create_profile/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Profiles.create_profile(scope, @invalid_attrs)
    end

    test "update_profile/3 with valid data updates the profile" do
      scope = user_scope_fixture()
      profile = profile_fixture(scope)
      update_attrs = %{}

      assert {:ok, %Profile{} = profile} = Profiles.update_profile(scope, profile, update_attrs)
    end

    test "update_profile/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      profile = profile_fixture(scope)

      assert_raise MatchError, fn ->
        Profiles.update_profile(other_scope, profile, %{})
      end
    end

    test "update_profile/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      profile = profile_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Profiles.update_profile(scope, profile, @invalid_attrs)
      assert profile == Profiles.get_profile!(scope, profile.id)
    end

    test "delete_profile/2 deletes the profile" do
      scope = user_scope_fixture()
      profile = profile_fixture(scope)
      assert {:ok, %Profile{}} = Profiles.delete_profile(scope, profile)
      assert_raise Ecto.NoResultsError, fn -> Profiles.get_profile!(scope, profile.id) end
    end

    test "delete_profile/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      profile = profile_fixture(scope)
      assert_raise MatchError, fn -> Profiles.delete_profile(other_scope, profile) end
    end

    test "change_profile/2 returns a profile changeset" do
      scope = user_scope_fixture()
      profile = profile_fixture(scope)
      assert %Ecto.Changeset{} = Profiles.change_profile(scope, profile)
    end
  end
end
