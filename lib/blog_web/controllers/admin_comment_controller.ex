defmodule BlogWeb.AdminCommentController do
  use BlogWeb, :controller

  def index(conn, _params) do
    {published, waiting} = Enum.split_with(Blog.list_comments(), & &1.approved)

    render(conn, :index,
      waiting: waiting,
      published: published,
      page_title: "Comments to review",
      page_robots: "noindex, nofollow"
    )
  end

  def approve(conn, %{"id" => id}) do
    {:ok, comment} = Blog.approve_comment(id)
    back(conn, "The comment by #{comment.author} is now visible.")
  end

  def hide(conn, %{"id" => id}) do
    {:ok, comment} = Blog.hide_comment(id)
    back(conn, "The comment by #{comment.author} is hidden.")
  end

  def delete(conn, %{"id" => id}) do
    {:ok, comment} = Blog.delete_comment(id)
    back(conn, "The comment by #{comment.author} is deleted.")
  end

  defp back(conn, message) do
    conn |> put_flash(:info, message) |> redirect(to: ~p"/admin/comments")
  end
end
