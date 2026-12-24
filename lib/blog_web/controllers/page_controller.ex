defmodule BlogWeb.PageController do
  use BlogWeb, :controller

  def home(conn, _params) do
    render(conn, :home,
      posts: Blog.group_translations(Blog.get_all_posts()),
      page_json_ld: BlogWeb.SEO.website()
    )
  end

  def show(conn, %{"slug" => slug}) do
    case Blog.get_post_by_slug(slug) do
      nil -> not_found(conn, "Article not found")
      post -> render_post(conn, post, Blog.change_comment())
    end
  end

  def create_comment(conn, %{"slug" => slug, "comment" => params}) do
    with %Blog.Post{} = post <- Blog.get_post_by_slug(slug),
         {:ok, _comment} <- Blog.create_comment(Map.put(params, "post_id", post.id)) do
      conn
      |> put_flash(:info, BlogWeb.PageHTML.post_text(post.language).sent)
      |> redirect(to: ~p"/posts/#{post.slug}" <> "#comments")
    else
      nil -> not_found(conn, "Article not found")
      {:error, changeset} -> render_post(conn, Blog.get_post_by_slug(slug), changeset)
    end
  end

  def tag(conn, %{"tag" => tag}) do
    case Blog.group_translations(Blog.get_posts_by_tag(tag)) do
      [] ->
        not_found(conn, "Tag not found")

      posts ->
        render(conn, :tag,
          posts: posts,
          tag: tag,
          page_title: "Articles about #{tag}",
          page_description:
            "Articles by Franck Tchowa about #{tag}: lessons from building software in Cameroon.",
          # A list of one article repeats that article: search engines get the article only.
          page_robots: if(length(posts) == 1, do: "noindex, follow")
        )
    end
  end

  def products(conn, _) do
    render(conn, :products,
      page_title: "Products",
      page_description:
        "Software I build for Cameroon: business management, schools, Wi-Fi billing, exams, vehicle fleets, deliveries and school books."
    )
  end

  def about(conn, _) do
    render(conn, :about,
      page_json_ld: BlogWeb.SEO.profile(),
      page_title: "About",
      page_description:
        "Franck Tchowa is a full stack developer and computer science teacher in Yaoundé, specialised in Elixir, Phoenix and Ash."
    )
  end

  def contact(conn, _) do
    render(conn, :contact,
      page_title: "Contact",
      page_description: "Email Franck Tchowa, or find him on GitHub, LinkedIn, X and GitLab."
    )
  end

  defp not_found(conn, title) do
    conn
    |> put_status(:not_found)
    |> render(:not_found, page_title: title, page_robots: "noindex, follow")
  end

  defp render_post(conn, post, comment_changeset) do
    related_posts =
      case Blog.get_related_posts(post, 3) do
        [] -> Blog.get_latest_posts(3)
        posts -> posts
      end

    translations = Blog.get_translations_for_post(post)

    render(conn, :show,
      post: post,
      comment_form: Phoenix.Component.to_form(comment_changeset),
      related_posts: related_posts,
      translations: translations,
      page_title: post.title,
      page_description: post.blurb,
      page_language: post.language,
      page_type: "article",
      page_alternates: BlogWeb.SEO.alternates(post, translations),
      page_robots: unless(post.published, do: "noindex, nofollow"),
      page_json_ld: BlogWeb.SEO.article(post)
    )
  end
end
