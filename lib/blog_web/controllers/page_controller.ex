defmodule BlogWeb.PageController do
  use BlogWeb, :controller

  def home(conn, _params) do
    render(conn, :home, posts: Blog.group_translations(Blog.get_all_posts()))
  end

  def show(conn, %{"slug" => slug}) do
    case Blog.get_post_by_slug(slug) do
      nil ->
        conn
        |> put_status(:not_found)
        |> render(:not_found, page_title: "Article not found")

      post ->
        render_post(conn, post)
    end
  end

  def create_comment(conn, %{"comment" => %{"post_id" => post_id} = comment_params}) do
    case Blog.create_comment(comment_params) do
      {:ok, _comment} ->
        post = Blog.Repo.get!(Blog.Post, post_id)

        conn
        |> put_flash(:info, "Comment submitted successfully! It will be visible after approval.")
        |> redirect(to: "/posts/#{post.slug}")

      {:error, _changeset} ->
        post = Blog.get_post_by_slug(Blog.Repo.get!(Blog.Post, post_id).slug)

        conn
        |> put_flash(:error, "Your comment was not sent. Fill in your name, email and comment.")
        |> render_post(post)
    end
  end

  def tag(conn, %{"tag" => tag}) do
    render(conn, :tag,
      posts: Blog.group_translations(Blog.get_posts_by_tag(tag)),
      tag: tag,
      page_title: "Articles about #{tag}",
      page_description: "Articles by Franck Tchowa about #{tag}."
    )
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

  defp render_post(conn, post) do
    related_posts =
      case Blog.get_related_posts(post, 3) do
        [] -> Blog.get_latest_posts(3)
        posts -> posts
      end

    render(conn, :show,
      post: post,
      related_posts: related_posts,
      translations: Blog.get_translations_for_post(post),
      page_title: post.title,
      page_description: post.blurb,
      page_language: post.language,
      page_type: "article"
    )
  end
end
