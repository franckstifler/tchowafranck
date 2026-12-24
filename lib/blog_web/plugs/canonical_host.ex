defmodule BlogWeb.Plugs.CanonicalHost do
  @moduledoc """
  Sends the blog's other addresses to the one in `PHX_HOST` with a permanent redirect, so old
  links and their search ranking follow. Other hosts are left alone: health checks may call the
  server by IP.
  """
  import Plug.Conn

  @other_hosts ~w(francktchowa.com www.francktchowa.com francktchowa.lesnumeriquessarl.com)

  def init(opts), do: opts

  def call(%{method: method, host: host} = conn, _opts)
      when method in ["GET", "HEAD"] and host in @other_hosts do
    if host == BlogWeb.Endpoint.host() do
      conn
    else
      query = if conn.query_string == "", do: "", else: "?" <> conn.query_string

      conn
      |> put_resp_header("location", BlogWeb.Endpoint.url() <> conn.request_path <> query)
      |> send_resp(301, "")
      |> halt()
    end
  end

  def call(conn, _opts), do: conn
end
