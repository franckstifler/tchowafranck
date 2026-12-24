defmodule BlogWeb.AdminControllerTest do
  use BlogWeb.ConnCase, async: false

  alias Blog.Metrics.{Metric, Report}

  @browser "Mozilla/5.0 (Linux; Android 13; CUBOT NOTE 40) AppleWebKit/537.36 Chrome/140.0 Mobile Safari/537.36"

  defp insert_post(title, attrs \\ %{}) do
    slug = title |> String.downcase() |> String.replace(" ", "-")

    attrs =
      Map.merge(
        %{
          title: title,
          slug: slug,
          blurb: "A blurb",
          content: "<p>Content</p>",
          published_date: ~N[2026-05-19 12:00:00],
          published: true,
          language: "en"
        },
        attrs
      )

    %Blog.Post{} |> Blog.Post.changeset(attrs) |> Blog.Repo.insert!()
  end

  defp record(date, path, counter) do
    Blog.Repo.insert!(%Metric{date: date, path: path, counter: counter})
  end

  defp sign_in(conn) do
    admin = Application.fetch_env!(:blog, :admin)

    put_req_header(
      conn,
      "authorization",
      Plug.BasicAuth.encode_basic_auth(admin[:username], admin[:password])
    )
  end

  # Views waiting to be saved for a path.
  defp counted(path) do
    case Registry.lookup(Blog.Metrics.Registry, path) do
      [{pid, _}] -> pid |> :sys.get_state() |> elem(1)
      [] -> 0
    end
  end

  test "asks for the password", %{conn: conn} do
    assert conn |> get("/admin") |> response(401)
  end

  test "shows views, articles by title, and drafts", %{conn: conn} do
    insert_post("Read a lot")
    insert_post("Lu souvent", %{language: "fr"})
    insert_post("Not ready", %{published: false})
    today = Date.utc_today()
    record(today, "/posts/read-a-lot", 1200)
    record(today, "/posts/lu-souvent", 34)
    record(today, "/", 5)

    page = conn |> sign_in() |> get("/admin?days=7") |> html_response(200)
    assert page =~ "1,239"
    assert page =~ "Read a lot"
    assert page =~ "Not ready"
    assert page =~ "noindex, nofollow"
  end

  test "works with no views and with an unknown period", %{conn: conn} do
    page = conn |> sign_in() |> get("/admin?days=oops") |> html_response(200)
    assert page =~ "No article views in this period."
  end

  test "the report compares periods and ignores what is not a page" do
    today = ~D[2026-06-30]
    record(~D[2026-06-30], "/", 3)
    record(~D[2026-06-24], "/about", 2)
    record(~D[2026-06-23], "/", 4)

    for path <- [
          "/feed.xml",
          "/robots.txt",
          "/sitemap.xml",
          "/admin/comments",
          "/posts/a/comments"
        ],
        do: record(today, path, 50)

    report = Report.build(7, today)
    assert report.total == 5
    assert report.previous == nil
    assert length(report.by_day) == 7
    assert List.first(report.by_day) == {~D[2026-06-24], 2}
    assert report.by_page == [{"/", 3}, {"/about", 2}]

    record(~D[2026-06-01], "/", 1)
    assert Report.build(7, today).previous == 4
  end

  test "counts people only", %{conn: conn} do
    visit = fn conn, path, agent -> conn |> put_req_header("user-agent", agent) |> get(path) end

    before = counted("/about")
    visit.(conn, "/about", @browser)
    assert counted("/about") == before + 1

    get(conn, "/about")
    visit.(conn, "/about", "Mozilla/5.0 (compatible; Googlebot/2.1)")
    visit.(conn, "/about", "curl/8.7.1")
    conn |> put_req_header("sec-purpose", "prefetch") |> visit.("/about", @browser)
    visit.(conn, "/feed.xml", @browser)

    admin = conn |> sign_in() |> visit.("/admin", @browser)
    admin |> recycle() |> visit.("/about", @browser)

    assert counted("/about") == before + 1
    assert counted("/feed.xml") == 0
    assert counted("/admin") == 0
  end
end
