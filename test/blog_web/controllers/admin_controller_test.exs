defmodule BlogWeb.AdminControllerTest do
  use BlogWeb.ConnCase, async: false

  alias Blog.Metrics.{Metric, Referral, Report}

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

  # Counts waiting to be saved.
  defp counted(path), do: waiting({Metric, :path, path})
  defp counted_source(source), do: waiting({Referral, :source, source})

  defp waiting(key) do
    case Registry.lookup(Blog.Metrics.Registry, key) do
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
    Blog.Repo.insert!(%Referral{date: today, source: "LinkedIn", counter: 77})
    Blog.Repo.insert!(%Referral{date: Date.add(today, -7), source: "Too old", counter: 1})

    page = conn |> sign_in() |> get("/admin?days=7") |> html_response(200)
    assert page =~ "1,239"
    assert page =~ "Read a lot"
    assert page =~ "Not ready"
    assert page =~ "LinkedIn"
    assert page =~ "77"
    refute page =~ "Too old"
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

  test "names where a visit comes from", %{conn: conn} do
    source = fn path, referer ->
      conn = Phoenix.ConnTest.build_conn(:get, path)
      conn = if referer, do: put_req_header(conn, "referer", referer), else: conn
      conn |> Plug.Conn.fetch_query_params() |> BlogWeb.VisitSource.name()
    end

    assert source.("/", "https://www.linkedin.com/feed/") == "LinkedIn"
    assert source.("/", "android-app://com.linkedin.android/") == "LinkedIn"
    assert source.("/", "https://www.google.co.uk/") == "Google"
    assert source.("/", "https://jobs.example.org/a?private=1") == "jobs.example.org"
    assert source.("/", "https://google.evil.example/") == "google.evil.example"
    assert source.("/?utm_source=WhatsApp", nil) == "WhatsApp"
    assert source.("/", nil) == "Direct or unknown"
    assert source.("/", "not a url %%") == "Direct or unknown"
    assert source.("/?utm_source=<script>", nil) == "Direct or unknown"
    assert source.("/?utm_source[]=x", nil) == "Direct or unknown"
    assert source.("/?utm_source=#{String.duplicate("a", 300)}", nil) == "Direct or unknown"
    assert source.("/", "http://#{conn.host}/about") == nil
  end

  test "counts a visit once, not each page read", %{conn: conn} do
    conn = put_req_header(conn, "user-agent", @browser)
    before = counted_source("LinkedIn")

    conn |> put_req_header("referer", "https://www.linkedin.com/") |> get("/about")
    conn |> put_req_header("referer", "http://#{conn.host}/about") |> get("/contact")

    assert counted_source("LinkedIn") == before + 1
  end

  test "saves counts to the day's row" do
    key = {Referral, :source, "Saved"}
    today = Date.utc_today()

    for counter <- [2, 3], do: Blog.Metrics.Worker.terminate(:shutdown, {key, counter})

    assert [%{date: ^today, source: "Saved", counter: 5}] = Blog.Repo.all(Referral)
  end
end
