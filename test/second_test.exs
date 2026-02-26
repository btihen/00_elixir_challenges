defmodule WarehouseLookupTest do
  use ExUnit.Case, async: true

  describe "resolve/2" do
    setup do
      warehouses = [
        %{code: "PROD-001", prefix: "PRO", location: "Warehouse A", default_zone: false},
        %{code: "PROD-002", prefix: "PRO", location: "Warehouse B", default_zone: false},
        %{code: "INV-123", prefix: "INV", location: "Warehouse C", default_zone: false},
        %{code: "DEFAULT", prefix: "DEF", location: "Warehouse D", default_zone: true}
      ]

      {:ok, warehouses: warehouses}
    end

    test "resolves exact code match", %{warehouses: warehouses} do
      assert {:ok, "Warehouse A"} = WarehouseLookup.resolve("PROD-001", warehouses)
      assert {:ok, "Warehouse B"} = WarehouseLookup.resolve("PROD-002", warehouses)
      assert {:ok, "Warehouse C"} = WarehouseLookup.resolve("INV-123", warehouses)
    end

    test "resolves prefix match when exact match not found", %{warehouses: warehouses} do
      # PROD-999 doesn't exist, but prefix "PRO" matches first warehouse with that prefix
      assert {:ok, "Warehouse A"} = WarehouseLookup.resolve("PROD-999", warehouses)

      # INV-456 doesn't exist, but prefix "INV" matches
      assert {:ok, "Warehouse C"} = WarehouseLookup.resolve("INV-456", warehouses)
    end

    test "resolves to default zone when no exact or prefix match", %{warehouses: warehouses} do
      # XYZ-123 has no exact match and prefix "XYZ" doesn't match any warehouse
      assert {:ok, "Warehouse D"} = WarehouseLookup.resolve("XYZ-123", warehouses)

      # ABC-999 also falls back to default
      assert {:ok, "Warehouse D"} = WarehouseLookup.resolve("ABC-999", warehouses)
    end

    test "returns error when no match found and no default zone" do
      warehouses_no_default = [
        %{code: "PROD-001", prefix: "PRO", location: "Warehouse A", default_zone: false},
        %{code: "INV-123", prefix: "INV", location: "Warehouse C", default_zone: false}
      ]

      assert {:error, :not_found} = WarehouseLookup.resolve("XYZ-999", warehouses_no_default)
    end

    test "exact match takes precedence over prefix match", %{warehouses: warehouses} do
      # Even though "PROD-001" has prefix "PRO" that matches other warehouses,
      # the exact match should win
      assert {:ok, "Warehouse A"} = WarehouseLookup.resolve("PROD-001", warehouses)
    end

    test "prefix match takes precedence over default zone" do
      warehouses = [
        %{code: "EXACT-123", prefix: "EXA", location: "Warehouse A", default_zone: false},
        %{code: "PREFIX-456", prefix: "PRE", location: "Warehouse B", default_zone: false},
        %{code: "DEFAULT", prefix: "DEF", location: "Warehouse C", default_zone: true}
      ]

      # PRE-999 has no exact match, but prefix "PRE" matches before falling to default
      assert {:ok, "Warehouse B"} = WarehouseLookup.resolve("PRE-999", warehouses)
    end

    test "handles empty warehouse list" do
      assert {:error, :not_found} = WarehouseLookup.resolve("ANY-CODE", [])
    end

    test "handles product codes shorter than 3 characters" do
      warehouses = [
        %{code: "AB", prefix: "AB", location: "Warehouse A", default_zone: false},
        %{code: "DEFAULT", prefix: "DEF", location: "Warehouse B", default_zone: true}
      ]

      # Short code with exact match
      assert {:ok, "Warehouse A"} = WarehouseLookup.resolve("AB", warehouses)

      # Short code without exact match falls to default
      assert {:ok, "Warehouse B"} = WarehouseLookup.resolve("XY", warehouses)
    end

    test "first matching warehouse wins when multiple have same prefix" do
      warehouses = [
        %{code: "PROD-001", prefix: "PRO", location: "Warehouse A", default_zone: false},
        %{code: "PROD-002", prefix: "PRO", location: "Warehouse B", default_zone: false},
        %{code: "PROD-003", prefix: "PRO", location: "Warehouse C", default_zone: false}
      ]

      # PROD-999 doesn't exist, so prefix match should return first warehouse with "PRO"
      assert {:ok, "Warehouse A"} = WarehouseLookup.resolve("PROD-999", warehouses)
    end

    test "first default zone wins when multiple defaults exist" do
      warehouses = [
        %{code: "PROD-001", prefix: "PRO", location: "Warehouse A", default_zone: false},
        %{code: "DEFAULT-1", prefix: "DEF", location: "Warehouse B", default_zone: true},
        %{code: "DEFAULT-2", prefix: "DEF", location: "Warehouse C", default_zone: true}
      ]

      # No match for XYZ, should return first default zone
      assert {:ok, "Warehouse B"} = WarehouseLookup.resolve("XYZ-999", warehouses)
    end
  end
end
