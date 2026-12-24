defmodule BlogWeb.PageControllerTest do
  use BlogWeb.ConnCase

  alias Blog.Post

  test "GET /", %{conn: conn} do
    conn = get(conn, "/")
    assert html_response(conn, 200) =~ "<main>"
  end

  test "GET /posts/:slug shows available translations", %{conn: conn} do
    post = insert_post!(slug: "source", language: "en", translation_key: "shared")

    translation =
      insert_post!(slug: "version-francaise", language: "fr", translation_key: "shared")

    conn = get(conn, "/posts/#{post.slug}")
    response = html_response(conn, 200)

    assert response =~ "Also available in"
    assert response =~ "French"
    assert response =~ ~s(/posts/#{translation.slug})
  end

  test "GET /posts/:slug hides translations section when there is no published translation", %{
    conn: conn
  } do
    post = insert_post!(slug: "source", language: "en", translation_key: "shared")

    _draft =
      insert_post!(
        slug: "version-francaise",
        published: false,
        language: "fr",
        translation_key: "shared"
      )

    conn = get(conn, "/posts/#{post.slug}")

    refute html_response(conn, 200) =~ "Also available in"
  end

  test "GET / lists a translated article once, led by the English version", %{conn: conn} do
    insert_post!(slug: "en-post", title: "English title", translation_key: "shared")

    insert_post!(
      slug: "fr-post",
      title: "Titre français",
      language: "fr",
      translation_key: "shared",
      published_date: ~N[2026-05-20 12:00:00]
    )

    insert_post!(slug: "alone", title: "French only", language: "fr")

    html = conn |> get("/") |> html_response(200) |> LazyHTML.from_document()

    assert html |> LazyHTML.query(".post-listing") |> Enum.count() == 2

    assert html |> LazyHTML.query(~s(.post-listing h2 a[href="/posts/en-post"])) |> Enum.count() ==
             1

    assert html |> LazyHTML.query(~s(.translations a[href="/posts/fr-post"])) |> Enum.count() == 1
  end

  test "GET /products shows every product linked from the home page", %{conn: conn} do
    home = conn |> get("/") |> html_response(200) |> LazyHTML.from_document()
    products = conn |> get("/products") |> html_response(200) |> LazyHTML.from_document()

    ids = products |> LazyHTML.query(".product") |> LazyHTML.attribute("id")
    assert ids != []

    links = home |> LazyHTML.query(".product-list a") |> LazyHTML.attribute("href")
    assert links == Enum.map(ids, &"/products##{&1}")

    for src <- products |> LazyHTML.query(".product img") |> LazyHTML.attribute("src") do
      assert conn |> get(src) |> response(200)
    end
  end

  test "articles carry their own link preview", %{conn: conn} do
    insert_post!(slug: "preview", title: "Un titre", blurb: "Le résumé", language: "fr")

    html =
      conn |> get("/posts/preview?utm_source=x") |> html_response(200) |> LazyHTML.from_document()

    meta = fn property ->
      html |> LazyHTML.query(~s(meta[property="#{property}"])) |> LazyHTML.attribute("content")
    end

    assert meta.("og:title") == ["Un titre"]
    assert meta.("og:description") == ["Le résumé"]
    assert meta.("og:type") == ["article"]
    assert meta.("og:url") == ["http://localhost:4002/posts/preview"]
    assert html |> LazyHTML.query("html") |> LazyHTML.attribute("lang") == ["fr"]
  end

  test "static pages and tag pages render", %{conn: conn} do
    {:ok, _} =
      Blog.insert_post(%{
        title: "Tagged",
        blurb: "Blurb",
        slug: "tagged",
        content: "<p>Hi</p>",
        published_date: ~N[2026-05-19 12:00:00],
        published: true,
        language: "en",
        tags: "elixir"
      })

    assert conn |> get("/about") |> html_response(200) =~ "About | Franck Tchowa"
    assert conn |> get("/contact") |> html_response(200) =~ "Contact | Franck Tchowa"
    assert conn |> get("/tags/elixir") |> html_response(200) =~ "/posts/tagged"
  end

  test "articles invite readers to write, in the article's language", %{conn: conn} do
    insert_post!(slug: "english", title: "Q & A")
    insert_post!(slug: "french", language: "fr")

    english = conn |> get("/posts/english") |> html_response(200) |> LazyHTML.from_document()

    assert english |> LazyHTML.query(".reply a") |> LazyHTML.attribute("href") ==
             ["mailto:francktchowa@gmail.com?subject=Q%20%26%20A"]

    assert conn |> get("/posts/french") |> html_response(200) =~ "Écrivez-moi"
  end

  test "an unknown article address shows a not found page", %{conn: conn} do
    assert conn |> get("/posts/nope") |> html_response(404) =~ "Article not found"
  end

  defp insert_post!(attrs) do
    defaults = %{
      title: "Post #{System.unique_integer([:positive])}",
      blurb: "A short blurb",
      slug: "post-#{System.unique_integer([:positive])}",
      content: "<p>Post content</p>",
      published_date: ~N[2026-05-19 12:00:00],
      published: true,
      language: "en",
      translation_key: nil
    }

    %Post{}
    |> Post.changeset(Map.merge(defaults, Map.new(attrs)))
    |> Blog.Repo.insert!()
  end
end
