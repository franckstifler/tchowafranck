defmodule BlogWeb.Plugs.MetricsPlug do
  @moduledoc """
  Counts page views and the sites visits come from, without keeping anything about the visitor.

  Only HTML pages shown to people count: feeds, comment submissions, known bots, pages
  loaded ahead by the browser and visits by the signed-in admin are left out.
  """

  import Plug.Conn

  # Cubot is a phone brand, not a robot.
  @bots ~r/(?<!cu)bot|crawl|spider|slurp|preview|facebookexternalhit|whatsapp|lighthouse|headless|monitor|uptime|curl|wget|python|scrapy|ruby|java\/|go-http|okhttp|axios|http-?client/i

  def init(opts), do: opts

  def call(conn, _opts) do
    register_before_send(conn, fn conn ->
      if conn.status == 200 and conn.method == "GET" and html?(conn) and person?(conn) do
        Blog.Metrics.bump("/" <> Enum.join(conn.path_info, "/"))
        if source = BlogWeb.VisitSource.name(conn), do: Blog.Metrics.bump_source(source)
      end

      conn
    end)
  end

  defp html?(conn) do
    conn |> get_resp_header("content-type") |> Enum.any?(&String.starts_with?(&1, "text/html"))
  end

  defp person?(conn) do
    case get_req_header(conn, "user-agent") do
      [agent | _] ->
        agent != "" and not Regex.match?(@bots, agent) and
          get_req_header(conn, "sec-purpose") == [] and !get_session(conn, :admin)

      [] ->
        false
    end
  end
end
