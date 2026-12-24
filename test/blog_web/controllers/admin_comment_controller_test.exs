defmodule BlogWeb.AdminCommentControllerTest do
  use BlogWeb.ConnCase, async: false

  setup %{conn: conn} do
    post =
      %Blog.Post{}
      |> Blog.Post.changeset(%{
        title: "Reviewed",
        slug: "reviewed",
        blurb: "A blurb",
        content: "<p>Content</p>",
        published_date: ~N[2026-05-19 12:00:00],
        published: true,
        language: "en"
      })
      |> Blog.Repo.insert!()

    {:ok, comment} =
      Blog.create_comment(%{
        "author" => "Awa",
        "email" => "awa@example.com",
        "content" => "<b>Well explained</b>",
        "post_id" => post.id
      })

    admin = Application.fetch_env!(:blog, :admin)
    header = Plug.BasicAuth.encode_basic_auth(admin[:username], admin[:password])
    %{anonymous: conn, conn: put_req_header(conn, "authorization", header), comment: comment}
  end

  test "asks for the password, for reading and for every action", context do
    %{anonymous: conn, comment: comment} = context
    wrong = Plug.BasicAuth.encode_basic_auth("franck", "wrong")

    assert conn |> get("/admin/comments") |> response(401)

    assert conn
           |> put_req_header("authorization", wrong)
           |> get("/admin/comments")
           |> response(401)

    for action <- ~w(approve hide delete) do
      assert conn |> post("/admin/comments/#{comment.id}/#{action}") |> response(401)
    end

    assert [%{approved: false}] = Blog.list_comments()
  end

  test "does not exist without a password", %{conn: conn} do
    admin = Application.fetch_env!(:blog, :admin)
    on_exit(fn -> Application.put_env(:blog, :admin, admin) end)

    for password <- [nil, ""] do
      Application.put_env(:blog, :admin, username: "franck", password: password)
      header = Plug.BasicAuth.encode_basic_auth("franck", "")
      conn = conn |> put_req_header("authorization", header) |> get("/admin/comments")
      assert response(conn, 404)
    end
  end

  test "approves, hides and deletes a comment", %{conn: conn, comment: comment} do
    page = conn |> get("/admin/comments") |> html_response(200)
    assert page =~ "Waiting for you (1)"
    assert page =~ "&lt;b&gt;Well explained"
    assert page =~ "noindex, nofollow"

    assert conn |> post("/admin/comments/#{comment.id}/approve") |> redirected_to() ==
             "/admin/comments"

    assert conn |> get("/posts/reviewed") |> html_response(200) =~ "Well explained"

    post(conn, "/admin/comments/#{comment.id}/hide")
    refute conn |> get("/posts/reviewed") |> html_response(200) =~ "Well explained"

    post(conn, "/admin/comments/#{comment.id}/delete")
    assert Blog.list_comments() == []
  end
end
