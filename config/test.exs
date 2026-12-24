import Config

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :blog, Blog.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "blog_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :blog, BlogWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "IomUtuGf72gQKF0cbTGPP12Mbb2h2WsrD0xdJ2x7OO4trVbnyFBSgF2QAlHM88jS",
  server: false

# In test we don't send emails.
config :blog, Blog.Mailer, adapter: Swoosh.Adapters.Test

config :blog, start_post_parser: false

# Print only warnings and errors during test
config :logger, level: :warn

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Signs in to /admin/comments on this machine only.
config :blog, :admin, username: "franck", password: "local-only"
