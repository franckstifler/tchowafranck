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

  test "an invalid comment shows the article again with an error", %{conn: conn} do
    insert_post!(slug: "commented")

    conn =
      post(conn, "/posts/commented/comments", %{
        "comment" => %{"author" => "Awa", "email" => "awa@example.com", "content" => "Hi"}
      })

    html = html_response(conn, 200)
    assert html =~ "Your comment was not sent"
    assert html =~ "Write between 3 and 1000 characters."
    refute html =~ "Write a valid email address."
    assert html =~ ~s(value="awa@example.com")
  end

  test "a French article thanks the reader in French, by the comments", %{conn: conn} do
    insert_post!(slug: "bonjour", language: "fr")

    conn =
      post(conn, "/posts/bonjour/comments", %{
        "comment" => %{"author" => "Awa", "email" => "awa@example.com", "content" => "Merci !"}
      })

    assert redirected_to(conn) == "/posts/bonjour#comments"

    assert conn |> get("/posts/bonjour") |> html_response(200) =~
             "votre commentaire est bien arrivé"
  end

  test "commenting on an unknown article shows a not found page", %{conn: conn} do
    conn = post(conn, "/posts/nope/comments", %{"comment" => %{"content" => "Hello"}})
    assert html_response(conn, 404) =~ "Article not found"
  end

  test "a visitor cannot approve their own comment", %{conn: conn} do
    post = insert_post!(slug: "moderated")

    post(conn, "/posts/moderated/comments", %{
      "comment" => %{
        "post_id" => post.id,
        "author" => "Visitor",
        "email" => "visitor@example.com",
        "content" => "Buy my things",
        "approved" => "true"
      }
    })

    assert [comment] = Blog.list_unapproved_comments()
    refute conn |> get("/posts/moderated") |> html_response(200) =~ "Buy my things"

    assert {:ok, _} = Blog.approve_comment(comment.id)
    assert conn |> get("/posts/moderated") |> html_response(200) =~ "Buy my things"
  end

  test "an unknown article address shows a not found page", %{conn: conn} do
    assert conn |> get("/posts/nope") |> html_response(404) =~ "Article not found"
  end

  test "an article links its language versions for search engines", %{conn: conn} do
    insert_post!(slug: "hello", language: "en", translation_key: "greeting")
    insert_post!(slug: "bonjour", language: "fr", translation_key: "greeting")

    page = conn |> get("/posts/bonjour") |> html_response(200) |> LazyHTML.from_document()
    links = LazyHTML.query(page, "link[hreflang]")

    assert Enum.zip(LazyHTML.attribute(links, "hreflang"), LazyHTML.attribute(links, "href")) == [
             {"en", BlogWeb.Endpoint.url() <> "/posts/hello"},
             {"fr", BlogWeb.Endpoint.url() <> "/posts/bonjour"},
             {"x-default", BlogWeb.Endpoint.url() <> "/posts/hello"}
           ]
  end

  test "an article describes itself in structured data", %{conn: conn} do
    insert_post!(
      slug: "structured",
      title: "A </script> title",
      content: ~s(<p><img alt="A photo" src="/images/products/menda.jpg"></p>)
    )

    json =
      conn
      |> get("/posts/structured")
      |> html_response(200)
      |> LazyHTML.from_document()
      |> LazyHTML.query("script[type='application/ld+json']")
      |> LazyHTML.text()
      |> Jason.decode!()

    assert %{"@type" => "BlogPosting", "headline" => "A </script> title"} = json
    assert json["datePublished"] == "2026-05-19T12:00:00Z"
    assert json["author"]["name"] == "Franck Tchowa"
    assert json["image"] == BlogWeb.Endpoint.url() <> "/images/products/menda.jpg"
  end

  test "drafts and unknown tags stay out of search engines", %{conn: conn} do
    insert_post!(slug: "draft", published: false)

    assert conn |> get("/posts/draft") |> html_response(200) =~ "noindex, nofollow"
    assert conn |> get("/tags/nothing-here") |> html_response(404) =~ "Tag not found"
  end

  test "the blog's other addresses redirect to the main one", %{conn: conn} do
    conn = get(%{conn | host: "francktchowa.lesnumeriquessarl.com"}, "/posts/hello?a=1")

    assert conn.status == 301
    assert get_resp_header(conn, "location") == [BlogWeb.Endpoint.url() <> "/posts/hello?a=1"]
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
