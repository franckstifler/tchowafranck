defmodule BlogWeb.VisitSource do
  @moduledoc """
  Names the site a visit comes from, and nothing more: never the full address or the visitor.

  A `utm_source` in the link wins over the browser's `referer`, because apps like WhatsApp
  often send none: share `https://francktchowa.com/?utm_source=whatsapp` to recognise them.
  """
  import Plug.Conn

  @unknown "Direct or unknown"

  # Android apps send their package name as the host.
  @names %{
    "LinkedIn" => ~w(linkedin linkedin.com lnkd.in com.linkedin.android),
    "Facebook" => ~w(facebook facebook.com fb.com fb.me com.facebook.katana),
    "Messenger" => ~w(messenger messenger.com com.facebook.orca),
    "Instagram" => ~w(instagram instagram.com com.instagram.android),
    "WhatsApp" => ~w(whatsapp whatsapp.com web.whatsapp.com wa.me com.whatsapp),
    "Telegram" => ~w(telegram t.me web.telegram.org org.telegram.messenger),
    "X" => ~w(x twitter x.com twitter.com t.co com.twitter.android),
    "YouTube" => ~w(youtube youtube.com youtu.be),
    "GitHub" => ~w(github github.com),
    "Reddit" => ~w(reddit reddit.com old.reddit.com),
    "Gmail" => ~w(gmail mail.google.com com.google.android.gm),
    "Google" => ~w(google com.google.android.googlequicksearchbox),
    "Bing" => ~w(bing bing.com),
    "DuckDuckGo" => ~w(duckduckgo duckduckgo.com),
    "Hacker News" => ~w(hackernews news.ycombinator.com),
    "Elixir Forum" => ~w(elixirforum elixirforum.com),
    "CV" => ~w(cv)
  }
  @known for {name, values} <- @names, value <- values, into: %{}, do: {value, name}

  @doc "The source's name, or `nil` when the reader was already on the blog."
  def name(conn) do
    from_link(conn.query_params["utm_source"]) || from_referer(conn)
  end

  defp from_link(source) when is_binary(source), do: clean(source)
  defp from_link(_), do: nil

  defp from_referer(conn) do
    with [referer | _] <- get_req_header(conn, "referer"),
         {:ok, %URI{host: host}} when is_binary(host) <- URI.new(referer) do
      if host in [conn.host, BlogWeb.Endpoint.host()], do: nil, else: clean(host) || @unknown
    else
      _ -> @unknown
    end
  end

  # Anyone can send any value here, so only short, plain names are kept.
  defp clean(value) do
    value = value |> String.downcase() |> String.replace(~r/^(www|m|l|lm)\./, "")

    cond do
      name = @known[value] -> name
      value =~ ~r/\Agoogle\.[a-z]{2,3}(\.[a-z]{2})?\z/ -> "Google"
      value =~ ~r/\A[a-z0-9][a-z0-9._-]{0,59}\z/ -> value
      true -> nil
    end
  end
end
