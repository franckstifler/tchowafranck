defmodule Blog do
  import Ecto.Query

  alias Blog.{Post, Tag, Comment, Repo}

  def get_all_posts() do
    query =
      from p in Post,
        where: [published: true],
        preload: [:tags],
        order_by: [desc: :published_date]

    Repo.all(query)
  end

  def list_drafts() do
    Repo.all(from p in Post, where: p.published == false, order_by: [desc: :published_date])
  end

  def get_posts_by_language(language) do
    query =
      from p in Post,
        where: p.published == true and p.language == ^language,
        preload: [:tags],
        order_by: [desc: :published_date]

    Repo.all(query)
  end

  @doc """
  Deletes every post whose slug is not in `slugs` (orphans left behind when a post's
  title — and therefore its slug — changes, since `insert_post/1` upserts by slug and
  never removes). Tag associations are cleared first (the `posts_tags` join has no
  cascade); comments cascade via the DB. Returns the list of deleted slugs.

  No-op when `slugs` is empty, to avoid wiping the table if no source files were found.
  """
  def delete_posts_except([]), do: []

  def delete_posts_except(slugs) do
    orphans =
      from(p in Post, where: p.slug not in ^slugs, preload: [:tags])
      |> Repo.all()

    Enum.each(orphans, fn post ->
      post
      |> Ecto.Changeset.change()
      |> Ecto.Changeset.put_assoc(:tags, [])
      |> Repo.update!()
      |> Repo.delete!()
    end)

    Enum.map(orphans, & &1.slug)
  end

  def get_post_by_slug(slug) do
    comments_query = from(c in Comment, where: c.approved == true, order_by: [asc: :inserted_at])

    Repo.get_by(Post, slug: slug)
    |> Repo.preload([:tags, comments: comments_query])
  end

  def get_posts_by_tag(tag) do
    query =
      from p in Post,
        join: t in assoc(p, :tags),
        where: t.name == ^tag and p.published == true,
        preload: [:tags],
        order_by: [desc: :published_date]

    Repo.all(query)
  end

  def get_translations_for_post(%Post{translation_key: nil}), do: []
  def get_translations_for_post(%Post{translation_key: ""}), do: []

  def get_translations_for_post(%Post{} = post) do
    query =
      from p in Post,
        where:
          p.translation_key == ^post.translation_key and p.id != ^post.id and p.published == true,
        order_by: [asc: :language, asc: :title]

    Repo.all(query)
  end

  @doc """
  Collapses the language variants of an article into one `{post, translations}` entry,
  keeping the order of `posts`. The English variant leads when there is one.
  """
  def group_translations(posts) do
    variants =
      posts
      |> Enum.reject(&(&1.translation_key in [nil, ""]))
      |> Enum.group_by(& &1.translation_key)

    posts
    |> Enum.uniq_by(fn post ->
      if post.translation_key in [nil, ""], do: post.id, else: post.translation_key
    end)
    |> Enum.map(fn post ->
      group = Map.get(variants, post.translation_key, [post])
      lead = Enum.find(group, post, &(&1.language == "en"))
      {lead, Enum.reject(group, &(&1.id == lead.id))}
    end)
  end

  def insert_post(params) do
    Post
    |> Repo.get_by(slug: params.slug)
    |> Repo.preload([:tags])
    |> case do
      nil ->
        %Post{}
        |> Post.changeset(params)
        |> Ecto.Changeset.put_assoc(:tags, parse_tags(Map.get(params, :tags, "")))
        |> Repo.insert()

      post ->
        post
        |> Post.changeset(params)
        |> Ecto.Changeset.put_assoc(:tags, parse_tags(Map.get(params, :tags, "")))
        |> Repo.update()
    end
  end

  defp parse_tags(params) do
    params
    |> String.split(",")
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.map(&String.downcase/1)
    |> insert_and_get_all()
  end

  defp insert_and_get_all(names) do
    maps = Enum.map(names, &%{name: &1})
    Repo.insert_all(Tag, maps, on_conflict: :nothing)
    Repo.all(from t in Tag, where: t.name in ^names)
  end

  def change_comment(params \\ %{}), do: Comment.changeset(%Comment{}, params)

  def create_comment(params) do
    %Comment{}
    |> Comment.changeset(params)
    |> Repo.insert()
  end

  def get_comments_for_post(post_id) do
    from(c in Comment,
      where: c.post_id == ^post_id and c.approved == true,
      order_by: [asc: :inserted_at]
    )
    |> Repo.all()
  end

  def list_unapproved_comments() do
    from(c in Comment, where: c.approved == false, order_by: [desc: :inserted_at])
    |> Repo.all()
  end

  @doc "Every comment with its post, newest first."
  def list_comments() do
    from(c in Comment, order_by: [desc: :inserted_at], preload: [:post]) |> Repo.all()
  end

  def approve_comment(comment_id), do: set_approved(comment_id, true)
  def hide_comment(comment_id), do: set_approved(comment_id, false)
  def delete_comment(comment_id), do: Comment |> Repo.get!(comment_id) |> Repo.delete()

  defp set_approved(comment_id, approved) do
    Comment
    |> Repo.get!(comment_id)
    |> Ecto.Changeset.change(approved: approved)
    |> Repo.update()
  end

  def get_related_posts(post, limit \\ 3) do
    tag_names = Enum.map(post.tags, & &1.name)

    query =
      from p in Post,
        join: t in assoc(p, :tags),
        where: t.name in ^tag_names and p.id != ^post.id and p.published == true,
        where: p.language == ^post.language,
        preload: [:tags],
        group_by: p.id,
        order_by: [desc: fragment("COUNT(*)"), desc: :published_date],
        limit: ^limit

    Repo.all(query)
  end

  def get_latest_posts(limit \\ 3) do
    query =
      from p in Post,
        where: p.published == true,
        preload: [:tags],
        order_by: [desc: :published_date],
        limit: ^limit

    Repo.all(query)
  end
end
