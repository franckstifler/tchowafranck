defmodule BlogWeb.Plugs.AdminAuth do
  @moduledoc """
  Asks for the username and password in `config :blog, :admin` (`ADMIN_USERNAME` and
  `ADMIN_PASSWORD` in production). Without a password the admin pages answer 404, so a
  forgotten setting never leaves them open.
  """
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    admin = Application.get_env(:blog, :admin, [])

    if admin[:password] in [nil, ""] do
      conn
      |> put_resp_content_type("text/plain")
      |> send_resp(404, "Not Found")
      |> halt()
    else
      conn
      |> put_resp_header("cache-control", "no-store")
      |> Plug.BasicAuth.basic_auth(username: admin[:username], password: admin[:password])
      |> remember()
    end
  end

  # Lets BlogWeb.Plugs.MetricsPlug leave the admin's own visits out. It opens nothing.
  defp remember(%{halted: true} = conn), do: conn
  defp remember(conn), do: put_session(conn, :admin, true)
end
