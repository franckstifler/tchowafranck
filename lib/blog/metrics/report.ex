defmodule Blog.Metrics.Report do
  @moduledoc "Page views over the last days, for the admin overview. Days are in UTC."
  import Ecto.Query

  alias Blog.Metrics.{Metric, Referral}

  @doc """
  Views for the `days` days ending on `today`: the total, the total of the period before
  (`nil` when nothing was recorded that early), one `{date, views}` per day, and
  `{path, views}` for every page and `{source, visits}` for every source, highest first.
  """
  def build(days, today \\ Date.utc_today()) do
    from = Date.add(today, 1 - days)
    before = Date.add(from, -days)

    rows =
      from(m in Metric,
        where: m.date >= ^before and m.date <= ^today,
        select: {m.date, m.path, m.counter}
      )
      |> Blog.Repo.all()
      |> Enum.filter(fn {_, path, _} -> page?(path) end)

    {current, earlier} =
      Enum.split_with(rows, fn {date, _, _} -> Date.compare(date, from) != :lt end)

    by_day = sum_by(current, 0)

    %{
      total: total(current),
      previous: if(first_day_before?(before), do: total(earlier)),
      by_day: for(date <- Date.range(from, today), do: {date, Map.get(by_day, date, 0)}),
      by_page: current |> sum_by(1) |> Enum.sort_by(fn {path, views} -> {-views, path} end),
      by_source: by_source(from, today)
    }
  end

  defp by_source(from, today) do
    from(r in Referral,
      where: r.date >= ^from and r.date <= ^today,
      group_by: r.source,
      order_by: [desc: sum(r.counter), asc: r.source],
      select: {r.source, sum(r.counter)}
    )
    |> Blog.Repo.all()
  end

  # Older rows also counted feeds, robots.txt, the admin page and comment submissions.
  defp page?(path) do
    not (String.starts_with?(path, ["/feed", "/admin", "/dev/"]) or
           String.ends_with?(path, "/comments") or path in ["/sitemap.xml", "/robots.txt"])
  end

  defp first_day_before?(date) do
    Blog.Repo.exists?(from m in Metric, where: m.date <= ^date)
  end

  defp total(rows), do: rows |> Enum.map(&elem(&1, 2)) |> Enum.sum()

  defp sum_by(rows, position) do
    Enum.reduce(rows, %{}, fn row, acc ->
      Map.update(acc, elem(row, position), elem(row, 2), &(&1 + elem(row, 2)))
    end)
  end
end
