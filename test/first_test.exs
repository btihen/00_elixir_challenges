defmodule UserRegistrationTest do
  use ExUnit.Case, async: true

  describe "register/1" do
    test "registers a regular user" do
      params = %{email: "alice@example.com", age: 25, admin: false}
      assert {:ok, %{email: "alice@example.com", age: 25, role: :user}} = UserRegistration.register(params)
    end

    test "registers an admin user" do
      params = %{email: "bob@example.com", age: 30, admin: true}
      assert {:ok, %{email: "bob@example.com", age: 30, role: :admin}} = UserRegistration.register(params)
    end

    test "returns error for nil email" do
      assert {:error, :missing_email} = UserRegistration.register(%{email: nil, age: 25, admin: false})
    end

    test "returns error for empty email" do
      assert {:error, :missing_email} = UserRegistration.register(%{email: "", age: 25, admin: false})
    end

    test "returns error for email without @" do
      assert {:error, :invalid_email} = UserRegistration.register(%{email: "invalid", age: 25, admin: false})
    end

    test "returns error when underage" do
      assert {:error, :underage} = UserRegistration.register(%{email: "young@example.com", age: 17, admin: false})
    end

    test "accepts exactly 18 years old" do
      assert {:ok, %{age: 18}} = UserRegistration.register(%{email: "just18@example.com", age: 18, admin: false})
    end
  end
end
