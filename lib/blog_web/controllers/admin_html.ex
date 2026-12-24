defmodule BlogWeb.AdminHTML do
  use BlogWeb, :html

  import BlogWeb.PageHTML, only: [language_label: 1]

  embed_templates "admin_html/*"

  attr :current, :atom, required: true

  def admin_nav(assigns) do
    ~H"""
    <nav class="admin-nav" aria-label="Admin">
      <a href={~p"/admin"} aria-current={@current == :overview && "page"}>Overview</a>
      <a href={~p"/admin/comments"} aria-current={@current == :comments && "page"}>Comments</a>
    </nav>
    """
  end

  attr :by_day, :list, required: true

  defp views_chart(assigns) do
    top = assigns.by_day |> Enum.map(&elem(&1, 1)) |> Enum.max() |> axis_top()
    count = length(assigns.by_day)

    assigns =
      assign(assigns,
        top: top,
        half: div(count, 2),
        dated: [0, div(count, 2), count - 1]
      )

    ~H"""
    <figure
      class="views-chart"
      role="img"
      aria-label="Page views per day. The table below has the numbers."
    >
      <div class="views-plot">
        <span
          :for={value <- [@top, div(@top, 2), 0]}
          class="views-tick"
          style={"bottom: #{percent(value, @top)}%"}
        >
          {number(value)}
        </span>
        <div class="views-columns">
          <div
            :for={{{date, views}, index} <- Enum.with_index(@by_day)}
            class={["views-day", index >= @half && "views-day-late"]}
          >
            <span class="views-bar" style={"height: #{percent(views, @top)}%"}></span>
            <span :if={index in @dated} class="views-date">{day(date)}</span>
            <span class="views-tip"><strong>{views(views)}</strong> {day(date)}</span>
          </div>
        </div>
      </div>
    </figure>
    """
  end

  # The first of 4, 10, 20, 40, 100, 200... that fits, so the middle line is a whole number.
  defp axis_top(max) do
    Stream.iterate(1, &(&1 * 10))
    |> Stream.flat_map(&[4 * &1, 10 * &1, 20 * &1])
    |> Enum.find(&(&1 >= max))
  end

  defp percent(value, top), do: Float.round(value / top * 100, 2)

  defp language_views(articles, language) do
    for({%{language: ^language}, views} <- articles, do: views) |> Enum.sum() |> number()
  end

  defp change(%{previous: nil}, _days), do: "No earlier period to compare"
  defp change(%{previous: 0}, days), do: "None in the #{days} days before"

  defp change(%{total: total, previous: previous}, days) do
    case round((total - previous) / previous * 100) do
      0 -> "Same as the #{days} days before"
      more when more > 0 -> "Up #{more}% on the #{days} days before"
      less -> "Down #{-less}% on the #{days} days before"
    end
  end

  defp page_name("/"), do: "Home"
  defp page_name("/tags/" <> tag), do: "Tag: #{tag}"
  defp page_name("/" <> page), do: String.capitalize(page)

  defp views(1), do: "1 view"
  defp views(count), do: "#{number(count)} views"

  defp number(count), do: Regex.replace(~r/\B(?=(\d{3})+$)/, to_string(count), ",")

  defp day(date), do: Calendar.strftime(date, "%-d %b")
end
