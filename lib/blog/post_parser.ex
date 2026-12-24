defmodule Blog.PostParser do
  use Task

  def start_link(_) do
    Task.start_link(__MODULE__, :run, [])
  end

  def run() do
    app_dir = Application.app_dir(:blog)
    posts_location = "priv/posts/*.md"

    results =
      app_dir
      |> Path.join(posts_location)
      |> Path.wildcard()
      |> Stream.map(&read_file/1)
      |> Enum.to_list()

    slugs = for {:ok, post} <- results, do: post.slug
    Blog.delete_posts_except(slugs)

    results
  end

  defp read_file(path) do
    [metadata, content] =
      path
      |> File.read!()
      |> String.split("-----", trim: true)

    metadata =
      metadata
      |> parse_metadata()
      |> put_slug()

    content = parse_content(content)

    Map.merge(metadata, content)
    |> Blog.insert_post()
  end

  defp parse_metadata(metadata) do
    metadata
    |> String.split("\n", trim: true)
    |> Enum.into(%{}, fn line ->
      [key, value] = String.split(line, ": ", trim: true)
      {String.to_atom(key), value}
    end)
  end

  defp parse_content(content) do
    content
    |> Earmark.as_html()
    |> case do
      {:ok, doc, _} -> %{content: doc}
      {:error, doc, errors} -> %{content: "#{doc} </br> #{errors}"}
    end
  end

  # A `slug` in the frontmatter wins, so a title can change without breaking its links.
  defp put_slug(metadata) do
    Map.put_new_lazy(metadata, :slug, fn -> slugify(metadata.title) end)
  end

  defp slugify(text) when is_binary(text) do
    text
    |> String.downcase()
    # Replace non-word chars with hyphens
    |> String.replace(~r/[^\w-]/u, "-")
    # Replace multiple hyphens with single
    |> String.replace(~r/-+/, "-")
    # Trim hyphens from start/end
    |> String.replace(~r/^-|-$/, "")
  end
end
