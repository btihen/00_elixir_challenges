# Elixir Coding Challenges

defmodule UserRegistration do

  # ## Challenge 1: Refactor Nested Conditionals

  # Refactor the following function to idiomatic Elixir. The behavior must remain identical.
  # All tests (see below) must pass.
  def register(params) do
    if params[:email] != nil and params[:email] != "" do
      if String.contains?(params[:email], "@") do
        if params[:age] != nil and params[:age] >= 18 do
          role = if params[:admin] do
            :admin
          else
            :user
          end
          {:ok, %{email: params[:email], age: params[:age], role: role}}
        else
          {:error, :underage}
        end
      else
        {:error, :invalid_email}
      end
    else
      {:error, :missing_email}
    end
  end
end
