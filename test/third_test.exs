defmodule TransactionProcessorTest do
  use ExUnit.Case, async: true

  describe "find_completed/2 with small dataset" do
    test "finds first N completed/refunded transactions" do
      raw_transactions = [
        %{"id" => "tx_001", "amount" => 150, "currency" => "CHF", "status" => "completed"},
        %{"id" => "tx_002", "amount" => 200, "currency" => "EUR", "status" => "pending"},
        %{"id" => "tx_003", "amount" => 80, "currency" => "CHF", "status" => "refunded"},
        %{"id" => "tx_004", "amount" => 300, "currency" => "CHF", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 2)

      # Should return exactly 2 transactions
      assert length(result) == 2

      # Should be the first 2 completed/refunded (tx_001 and tx_003)
      assert [%{id: "tx_001"}, %{id: "tx_003"}] = result
    end

    test "converts EUR amounts correctly" do
      raw_transactions = [
        %{"id" => "tx_100", "amount" => 100, "currency" => "EUR", "status" => "completed"},
        %{"id" => "tx_200", "amount" => 200, "currency" => "EUR", "status" => "refunded"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 10)

      # 100 EUR * 1.08 = 108
      assert Enum.at(result, 0).amount == 108

      # 200 EUR * 1.08 = 216
      assert Enum.at(result, 1).amount == 216
    end

    test "keeps CHF amounts unchanged" do
      raw_transactions = [
        %{"id" => "tx_chf", "amount" => 250, "currency" => "CHF", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 10)

      assert Enum.at(result, 0).amount == 250
    end

    test "handles unknown currencies" do
      raw_transactions = [
        %{"id" => "tx_usd", "amount" => 300, "currency" => "USD", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 10)

      assert Enum.at(result, 0).amount == 300
    end

    test "returns fewer results if not enough matches" do
      raw_transactions = [
        %{"id" => "tx_001", "amount" => 100, "currency" => "CHF", "status" => "completed"},
        %{"id" => "tx_002", "amount" => 200, "currency" => "CHF", "status" => "pending"},
        %{"id" => "tx_003", "amount" => 300, "currency" => "CHF", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 10)

      # Only 2 completed, so returns 2 even though limit is 10
      assert length(result) == 2
    end

    test "handles empty list" do
      result = TransactionProcessor.find_completed([], 10)

      assert result == []
    end

    test "handles limit of 0" do
      raw_transactions = [
        %{"id" => "tx_001", "amount" => 100, "currency" => "CHF", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 0)

      assert result == []
    end
  end

  describe "find_completed_optimized/2" do
    test "produces same results as original" do
      raw_transactions =
        for i <- 1..100 do
          %{
            "id" => "tx_#{String.pad_leading(to_string(i), 3, "0")}",
            "amount" => i * 10,
            "currency" => if(rem(i, 2) == 0, do: "EUR", else: "CHF"),
            "status" => if(rem(i, 3) == 0, do: "pending", else: "completed")
          }
        end

      original = TransactionProcessor.find_completed(raw_transactions, 20)
      optimized = TransactionProcessor.find_completed_optimized(raw_transactions, 20)

      assert original == optimized
    end
  end

  describe "performance with large dataset" do
    test "finds 100 transactions from 100k efficiently" do
      raw_transactions =
        for i <- 1..100_000 do
          %{
            "id" => "tx_#{String.pad_leading(to_string(i), 6, "0")}",
            "amount" => i,
            "currency" => if(rem(i, 2) == 0, do: "EUR", else: "CHF"),
            "status" => if(rem(i, 3) == 0, do: "pending", else: "completed"),
            "description" => "Transaction #{i}"
          }
        end

      {time, result} = :timer.tc(fn ->
        TransactionProcessor.find_completed(raw_transactions, 100)
      end)

      assert length(result) == 100

      IO.puts("\n  === Find 100 from 100,000 Transactions ===")
      IO.puts("  Time: #{Float.round(time / 1000, 2)}ms")
      IO.puts("  Result: #{length(result)} transactions")
      IO.puts("  ---")
    end
  end

  describe "edge cases" do
    test "handles decimal EUR conversion rounding" do
      raw_transactions = [
        %{"id" => "tx_001", "amount" => 99, "currency" => "EUR", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 10)

      # 99 * 1.08 = 106.92, should round to 107
      assert Enum.at(result, 0).amount == 107
    end

    test "preserves transaction structure" do
      raw_transactions = [
        %{"id" => "tx_test", "amount" => 500, "currency" => "CHF", "status" => "completed"}
      ]

      result = TransactionProcessor.find_completed(raw_transactions, 10)

      txn = Enum.at(result, 0)
      assert Map.keys(txn) |> Enum.sort() == [:amount, :id, :status]
      assert txn.id == "tx_test"
      assert txn.amount == 500
      assert txn.status == "completed"
    end
  end
end
