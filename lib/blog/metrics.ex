defmodule Blog.Metrics do
  use Supervisor

  @worker Blog.Metrics.Worker
  @registry Blog.Metrics.Registry
  @supervisor Blog.Metrics.WorkerSupervisor
  @max_workers 1_000

  def start_link(_opts) do
    Supervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    children = [
      {Registry, keys: :unique, name: @registry},
      {DynamicSupervisor, name: @supervisor, strategy: :one_for_one}
    ]

    Supervisor.init(children, strategy: :one_for_all)
  end

  @doc "Counts a view of a page."
  def bump(path) when is_binary(path), do: count({Blog.Metrics.Metric, :path, path})

  @doc "Counts a visit from another site."
  def bump_source(source) when is_binary(source) do
    key = {Blog.Metrics.Referral, :source, source}

    # Visitors can make sources up, so their number is limited.
    if Registry.lookup(@registry, key) == [] and Registry.count(@registry) >= @max_workers do
      count({Blog.Metrics.Referral, :source, "Other"})
    else
      count(key)
    end
  end

  defp count(key) do
    pid =
      case Registry.lookup(@registry, key) do
        [{pid, _}] ->
          pid

        [] ->
          case DynamicSupervisor.start_child(@supervisor, {@worker, key}) do
            {:ok, pid} -> pid
            {:error, {:already_started, pid}} -> pid
          end
      end

    send(pid, :bump)
    :ok
  end
end
