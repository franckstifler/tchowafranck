defmodule BlogWeb.AdminCommentHTML do
  use BlogWeb, :html

  import BlogWeb.AdminHTML, only: [admin_nav: 1]
  import BlogWeb.PageHTML, only: [format_date: 1]

  embed_templates "admin_comment_html/*"

  attr :comment, :map, required: true
  slot :inner_block, required: true, doc: "the actions"

  defp comment_card(assigns) do
    ~H"""
    <article class="comment">
      <header>
        <strong>{@comment.author}</strong>
        <a href={"mailto:#{@comment.email}"}>{@comment.email}</a>
        <time datetime={NaiveDateTime.to_iso8601(@comment.inserted_at)}>
          {format_date(@comment.inserted_at)}
        </time>
      </header>
      <p>{@comment.content}</p>
      <p class="comment-source">
        On <a href={~p"/posts/#{@comment.post.slug}"}>{@comment.post.title}</a>
      </p>
      <div class="comment-actions">{render_slot(@inner_block)}</div>
    </article>
    """
  end

  attr :action, :string, required: true
  attr :label, :string, required: true
  attr :comment, :map, required: true
  attr :class, :string, default: "button"
  attr :confirm, :string, default: nil

  defp action_button(assigns) do
    ~H"""
    <form
      action={@action}
      method="post"
      onsubmit={@confirm && "return confirm(this.dataset.confirmText)"}
      data-confirm-text={@confirm}
    >
      <input type="hidden" name="_csrf_token" value={get_csrf_token()} />
      <button type="submit" class={@class} aria-label={"#{@label} the comment by #{@comment.author}"}>
        {@label}
      </button>
    </form>
    """
  end

  attr :comment, :map, required: true

  defp delete_button(assigns) do
    ~H"""
    <.action_button
      action={~p"/admin/comments/#{@comment.id}/delete"}
      label="Delete"
      comment={@comment}
      class="button button-danger"
      confirm={"Delete the comment by #{@comment.author}? This cannot be undone."}
    />
    """
  end
end
