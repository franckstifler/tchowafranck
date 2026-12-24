defmodule BlogWeb.AdminController do
  use BlogWeb, :controller

  @periods [7, 30, 90]

  def index(conn, params) do
    days = Enum.find(@periods, 30, &(to_string(&1) == params["days"]))
    report = Blog.Metrics.Report.build(days)
    posts = Map.new(Blog.get_all_posts(), &{"/posts/#{&1.slug}", &1})

    {articles, others} =
      report.by_page
      |> Enum.map(fn {path, views} -> {URI.decode(path), views} end)
      |> Enum.split_with(fn {path, _} -> String.starts_with?(path, "/posts/") end)

    # Articles since renamed or unpublished stay in the total but have no title to show.
    articles = for {path, views} <- articles, post = posts[path], do: {post, views}

    render(conn, :index,
      days: days,
      periods: @periods,
      report: report,
      articles: articles,
      others: others,
      waiting: length(Blog.list_unapproved_comments()),
      drafts: Blog.list_drafts(),
      page_title: "Overview",
      page_robots: "noindex, nofollow"
    )
  end
end
