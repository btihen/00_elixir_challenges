# Benchmark for TransactionProcessor: Original vs Optimized
#
# Run with: mix run bench/third_bench.exs

Application.ensure_all_started(:code_exercises)

# Generate test data - 1 million records, but we only need 100
IO.puts("\nGenerating 1,000,000 transaction records...")

transactions =
  for i <- 1..1_000_000 do
    %{
      "id" => "tx_#{String.pad_leading(to_string(i), 8, "0")}",
      "amount" => i,
      "currency" => if(rem(i, 2) == 0, do: "EUR", else: "CHF"),
      "status" => if(rem(i, 3) == 0, do: "pending", else: "completed"),
      "description" => "Transaction #{i} - #{String.duplicate("Lorem ipsum dolor sit amet. ", 10)}"
    }
  end

IO.puts("Data generated. Starting benchmark...\n")
IO.puts("Scenario: Find first 100 completed/refunded transactions from 1M records\n")

Benchee.run(
  %{
    "Original (map -> filter -> take)" => fn ->
      TransactionProcessor.find_completed(transactions, 100)
    end,
    "Optimized (filter -> map -> take)" => fn ->
      TransactionProcessor.find_completed_optimized(transactions, 100)
    end
  },
  time: 10,
  memory_time: 2,
  warmup: 2,
  formatters: [
    Benchee.Formatters.Console,
    {Benchee.Formatters.Console, extended_statistics: true}
  ]
)
