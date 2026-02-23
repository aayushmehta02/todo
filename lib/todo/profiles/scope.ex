defmodule Todo.Profiles.Scope do


  alias Todo.Profiles.Profile

  defstruct user: nil

  def for_user(%Profile{} = profile), do: %__MODULE__{user: profile}

  def for_user(nil), do: nil

end
