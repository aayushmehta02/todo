defmodule TodoWeb.SessionController do
  use TodoWeb, :controller

  def create(conn, %{"id" => id}) do
    conn
    |> configure_session(renew: true)
    |> put_session(:user_id, String.to_integer(id))
    |> redirect(to: "/")
  end

  def delete(conn, _params) do
    conn
    |> configure_session(drop: true)
    |> redirect(to: "/login")
  end
end
