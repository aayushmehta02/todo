defmodule TodoWeb.Plugs.FetchScope do
  import Plug.Conn
  alias Todo.Profiles
  alias Todo.Profiles.Scope

  def init(opts), do: opts

  def call(conn, _opts) do
    user_id = get_session(conn, :user_id)
    scope =
      if user_id do
        case Profiles.get_profile!(user_id) do
          nil -> nil
          profile -> Scope.for_user(profile)
        end
      end
    assign(conn, :current_scope, scope)
  end


end
