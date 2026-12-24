defmodule Blog.Metrics.Worker do
  @moduledoc """
  Adds up the counts for one `{schema, field, value}` key, such as a page's path, and saves
  them to that day's row every few seconds.
  """
  use GenServer, restart: :temporary

  @registry Blog.Metrics.Registry
  @repo Blog.Repo

  def start_link(key) do
    GenServer.start_link(__MODULE__, key, name: {:via, Registry, {@registry, key}})
  end

  @impl true
  def init(key) do
    Process.flag(:trap_exit, true)
    {:ok, {key, _counter = 0}}
  end

  @impl true
  def handle_info(:bump, {key, 0}) do
    schedule_upsert()
    {:noreply, {key, 1}}
  end

  @impl true
  def handle_info(:bump, {key, counter}) do
    {:noreply, {key, counter + 1}}
  end

  @impl true
  def handle_info(:upsert, {key, counter}) do
    upsert!(key, counter)
    {:noreply, {key, 0}}
  end

  defp schedule_upsert() do
    Process.send_after(self(), :upsert, Enum.random(10..20) * 1_000)
  end

  defp upsert!({schema, field, value}, counter) do
    import Ecto.Query

    date = Date.utc_today()

    query = from(m in schema, update: [inc: [counter: ^counter]])

    @repo.insert!(
      struct!(schema, [{field, value}, date: date, counter: counter]),
      on_conflict: query,
      conflict_target: [:date, field]
    )
  end

  @impl true
  def terminate(_, {_key, 0}), do: :ok
  def terminate(_, {key, counter}), do: upsert!(key, counter)
end
