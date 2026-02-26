# Elixir Code Exercises

Quick coding challenges to assess Elixir fundamentals and idiomatic patterns.

## Setup

```bash
mix deps.get
mix test
```

## Exercises

### Challenge 1: Refactor Nested Conditionals
**File:** `lib/first.ex`
**Tests:** `test/first_test.exs`

Refactor deeply nested `if` statements to idiomatic Elixir using pattern matching, guards, and `with`.

### Challenge 2: First-Match Strategy Pattern
**File:** `lib/second.ex`

Implement a warehouse lookup system that tries multiple strategies in order, returning the first match.

### Challenge 3: Memory-Efficient Data Transformation
**File:** `lib/third.ex`

Optimize a data processing pipeline to handle millions of records efficiently using streams.

## Running Tests

```bash
# Run all tests
mix test
```

## Running Benchmarks

```bash
# Run memory benchmark for Challenge 3
mix run bench/third_bench.exs
```
