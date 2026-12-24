defmodule BlogWeb.Router do
  use BlogWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {BlogWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :count_views do
    plug BlogWeb.Plugs.MetricsPlug
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", BlogWeb do
    pipe_through [:browser, :count_views]

    get "/", PageController, :home
    get "/posts/:slug", PageController, :show
    post "/posts/:slug/comments", PageController, :create_comment
    get "/tags/:tag", PageController, :tag

    get "/products", PageController, :products
    get "/about", PageController, :about
    get "/contact", PageController, :contact

    get "/feed.xml", FeedController, :index
    get "/feed/:language", FeedController, :index
    get "/sitemap.xml", SitemapController, :index
    get "/robots.txt", SitemapController, :robots
  end

  scope "/admin", BlogWeb do
    pipe_through [:browser, BlogWeb.Plugs.AdminAuth]

    get "/", AdminController, :index
    get "/comments", AdminCommentController, :index
    post "/comments/:id/approve", AdminCommentController, :approve
    post "/comments/:id/hide", AdminCommentController, :hide
    post "/comments/:id/delete", AdminCommentController, :delete
  end

  # Other scopes may use custom stacks.
  # scope "/api", BlogWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:blog, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: BlogWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
