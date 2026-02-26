# Challenge 2: First-Match Strategy Pattern

# Refactor`resolve/2` to idiomatic Elixir. The behavior must remain identical.
# The strategy helpers are already provided.

defmodule WarehouseLookup do
  @moduledoc """
  A system resolves a product code to a warehouse location.
  There are 3 lookup strategies tried in order — the **first match wins**.
  If none match, return `{:error, :not_found}`.
  """

  @doc """
  Resolves a product code to a warehouse location.
  Tries: exact code match, then prefix match, then default zone.
  First match wins.

  Returns {:ok, location} | {:error, :not_found}
  """
  def resolve(product_code, warehouses) do
    exact_result = try_exact(product_code, warehouses)

    if exact_result == :no_match do
      prefix_result = try_prefix(product_code, warehouses)

      if prefix_result == :no_match do
        default_result = try_default_zone(warehouses)

        if default_result == :no_match do
          {:error, :not_found}
        else
          default_result
        end
      else
        prefix_result
      end
    else
      exact_result
    end
  end

  defp try_exact(product_code, warehouses) do
    case Enum.find(warehouses, &(&1.code == product_code)) do
      nil -> :no_match
      w -> {:ok, w.location}
    end
  end

  defp try_prefix(product_code, warehouses) do
    prefix = String.slice(product_code, 0, 3)

    case Enum.find(warehouses, &(&1.prefix == prefix)) do
      nil -> :no_match
      w -> {:ok, w.location}
    end
  end

  defp try_default_zone(warehouses) do
    case Enum.find(warehouses, & &1.default_zone) do
      nil -> :no_match
      w -> {:ok, w.location}
    end
  end
end
