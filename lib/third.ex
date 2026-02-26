## Challenge 3: Memory-Efficient Data Transformation

# We deal with large numbers of documents and simultaneous document processing.
# We need efficient memory usage to handle both large documents and large numbers of documents.

# Testing Instructions:
#
# 1. Run unit tests:
#    mix test test/third_test.exs
#
# 2. Run memory benchmark (requires Benchee):
#    mix run bench/third_bench.exs
#
# The benchmark compares find_completed/2 vs find_completed_optimized/2
# with 1 million records, finding only the first 100 matches.
#
# Goal: Optimize find_completed_optimized/2 to use significantly less memory
# while producing identical results to find_completed/2.

defmodule TransactionProcessor do
  # An API returns a large list of raw transaction records. We need to find the first N
  # completed/refunded transactions, normalize them, and return them as a list.

  # What happens if `raw_transactions` contains 10 million records but we only need the first 100?
  # How would you optimize memory usage?

  # Example input:
  # raw_transactions = [
  #   %{"id" => "tx_001", "amount" => 150, "currency" => "CHF", "status" => "completed"},
  #   %{"id" => "tx_002", "amount" => 200, "currency" => "EUR", "status" => "pending"},
  #   %{"id" => "tx_003", "amount" => 80, "currency" => "CHF", "status" => "refunded"}
  # ]
  #
  # find_completed(raw_transactions, 2) =>
  #   [%{id: "tx_001", amount: 150, status: "completed"}, %{id: "tx_003", amount: 80, status: "refunded"}]

  @doc """
  Find the first N completed or refunded transactions.
  Returns a list of normalized transactions.
  """
  def find_completed(raw_transactions, limit) do
    raw_transactions
    |> Enum.map(fn %{"id" => id, "amount" => amt, "currency" => cur, "status" => status} ->
      %{id: id, amount: normalize_amount(amt, cur), status: status}
    end)
    |> Enum.filter(fn %{status: status} -> status in ["completed", "refunded"] end)
    |> Enum.take(limit)
  end

  @doc """
  Optimized version - implement this to use less memory while producing identical results.

  Requirements:
  - Must return same results as find_completed/2 for any input
  - Should use significantly less memory for large datasets with small limits

  Hint: Consider how Elixir's lazy evaluation could help when you only need
  a subset of results from a large dataset.
  """
  def find_completed_optimized(raw_transactions, limit) do
    # original
    raw_transactions
    |> Enum.map(fn %{"id" => id, "amount" => amt, "currency" => cur, "status" => status} ->
      %{id: id, amount: normalize_amount(amt, cur), status: status}
    end)
    |> Enum.filter(fn %{status: status} -> status in ["completed", "refunded"] end)
    |> Enum.take(limit)
    # Memory usage statistics:
    # Name                                 Memory usage
    # Optimized (filter -> map -> take)       116.99 MB
    # Original (map -> filter -> take)        116.99 MB - 1.00x memory usage +0 MB
  end

  defp normalize_amount(amount, "CHF"), do: amount
  defp normalize_amount(amount, "EUR"), do: round(amount * 1.08)
  defp normalize_amount(amount, _), do: amount
end
