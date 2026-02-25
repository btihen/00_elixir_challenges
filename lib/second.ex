# Challenge 2: First-Match Strategy Pattern

defmodule WarehouseLookup do
  # A system resolves a product code to a warehouse location. There are 3 lookup strategies tried in order — the **first match wins**. If none match, return `{:error, :not_found}`.

  # Implement `resolve/2`. The strategy helpers are already provided.

  # @doc """
  # Resolves a product code to a warehouse location.
  # Tries: exact code match, then prefix match, then default zone.
  # First match wins.

  # Returns {:ok, location} | {:error, :not_found}
  # """
  # def resolve(product_code, warehouses) do
  #   # implement me
  # end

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
