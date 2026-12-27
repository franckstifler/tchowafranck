defmodule BlogWeb.SEO do
  @moduledoc """
  What search engines and link previews read in the page's head: language versions,
  preview image and structured data (schema.org JSON-LD).
  """
  use BlogWeb, :verified_routes

  @profiles [
    "https://github.com/franckstifler",
    "https://linkedin.com/in/franck-tchowa",
    "https://x.com/FranckTchowa",
    "https://gitlab.com/franckstifler"
  ]

  @doc """
  The language versions of an article as `{hreflang, url}`, itself included, or `[]` when it
  has no translation. `x-default` is the English version when there is one.
  """
  def alternates(_post, []), do: []

  def alternates(post, translations) do
    versions = Enum.sort_by([post | translations], & &1.language)
    default = Enum.find(versions, hd(versions), &(&1.language == "en"))

    Enum.map(versions, &{&1.language, post_url(&1)}) ++ [{"x-default", post_url(default)}]
  end

  @doc "The article's first image, or the site's preview image."
  def image(%{content: content}) when is_binary(content) do
    case Regex.run(~r/<img [^>]*src="(\/images\/[^"]+)"/, content) do
      [_, path] -> BlogWeb.Endpoint.url() <> path
      nil -> image(nil)
    end
  end

  def image(_), do: url(~p"/images/share.png")

  def locale("fr"), do: "fr_FR"
  def locale(_), do: "en_US"

  def iso8601(%NaiveDateTime{} = date), do: NaiveDateTime.to_iso8601(date) <> "Z"

  @doc "The JSON-LD of a page, safe to put inside a script element."
  def json_ld(data) do
    data
    |> Map.put("@context", "https://schema.org")
    |> Jason.encode!(escape: :html_safe)
    |> Phoenix.HTML.raw()
  end

  def website do
    %{
      "@graph" => [
        %{
          "@type" => "WebSite",
          "@id" => url(~p"/") <> "#website",
          "name" => "Franck Tchowa",
          "url" => url(~p"/"),
          "inLanguage" => ["en", "fr"],
          "publisher" => %{"@id" => person_id()}
        },
        person()
      ]
    }
  end

  def profile, do: %{"@type" => "ProfilePage", "mainEntity" => person()}

  def article(post) do
    %{
      "@type" => "BlogPosting",
      "headline" => post.title,
      "description" => post.blurb,
      "image" => image(post),
      "datePublished" => iso8601(post.published_date),
      "inLanguage" => post.language,
      "keywords" => Enum.map(post.tags, & &1.name),
      "mainEntityOfPage" => post_url(post),
      "author" => person()
    }
  end

  defp person do
    %{
      "@type" => "Person",
      "@id" => person_id(),
      "name" => "Franck Tchowa",
      "url" => url(~p"/about"),
      "jobTitle" => "Full stack developer",
      "address" => %{
        "@type" => "PostalAddress",
        "addressLocality" => "Yaoundé",
        "addressCountry" => "CM"
      },
      "knowsAbout" => [
        "Elixir",
        "Phoenix",
        "Ash Framework",
        "PostgreSQL",
        "TypeScript",
        "React",
        "Vue.js",
        "Flutter"
      ],
      "sameAs" => @profiles
    }
  end

  defp person_id, do: url(~p"/about") <> "#franck-tchowa"
  defp post_url(post), do: url(~p"/posts/#{post.slug}")
end
