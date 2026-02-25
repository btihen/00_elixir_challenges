## Challenge 3: Memory-Efficient Data Transformation

defmodule TransactionProcessor do

  # An API returns a large list of raw transaction records. We need to normalize, filter, and convert them into a map keyed by transaction ID.

  # What happens if `raw_transactions` contains 10 million records? How would you fix it?

  # Example input:


  # raw_transactions = [
  #   %{"id" => "tx_001", "amount" => 150, "currency" => "CHF", "status" => "completed"},
  #   %{"id" => "tx_002", "amount" => 200, "currency" => "EUR", "status" => "pending"},
  #   %{"id" => "tx_003", "amount" => 80, "currency" => "CHF", "status" => "refunded"}
  # ]

  # # Expected output ("pending" is filtered out, EUR amount is converted):
  # %{
  #   "tx_001" => %{id: "tx_001", amount: 150, status: "completed"},
  #   "tx_003" => %{id: "tx_003", amount: 80, status: "refunded"}
  # }

  def process(raw_transactions) do
    raw_transactions
    |> Enum.map(fn %{"id" => id, "amount" => amt, "currency" => cur, "status" => status} ->
      %{id: id, amount: normalize_amount(amt, cur), status: status}
    end)
    |> Enum.filter(fn %{status: status} -> status in ["completed", "refunded"] end)
    |> Enum.into(%{}, fn %{id: id} = txn -> {id, txn} end)
  end

  defp normalize_amount(amount, "CHF"), do: amount
  defp normalize_amount(amount, "EUR"), do: round(amount * 1.08)
  defp normalize_amount(amount, _), do: amount
end
