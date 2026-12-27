defmodule BlogWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use BlogWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :hero, doc: "full-width content shown between the header and the page"
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <header class="site-header">
      <a class="site-name" href={~p"/"}>Franck Tchowa</a>
      <nav aria-label="Main">
        <a href={~p"/"}>Writing</a>
        <a href={~p"/products"}>Products</a>
        <a href={~p"/about"}>About</a>
        <a href={~p"/contact"}>Contact</a>
      </nav>
    </header>

    <main>
      {render_slot(@hero)}
      {render_slot(@inner_block)}
    </main>

    <footer class="site-footer">
      <a href="https://github.com/franckstifler">GitHub</a>
      <a href="https://linkedin.com/in/franck-tchowa">LinkedIn</a>
      <a href={~p"/feed/en"}>RSS in English</a>
      <a href={~p"/feed/fr"}>RSS in French</a>
    </footer>
    """
  end

  @site_title "Franck Tchowa, full stack developer"
  @site_description "I build web and mobile products end to end, with Elixir and Ash as my specialty, and write about what I learn doing it."

  defp page_title(%{page_title: title}), do: "#{title} | Franck Tchowa"
  defp page_title(_assigns), do: @site_title

  defp page_description(%{page_description: description}) when is_binary(description),
    do: description

  defp page_description(_assigns), do: @site_description

  # Built from the path alone, so tracking parameters never reach the canonical URL.
  defp page_url(conn), do: BlogWeb.Endpoint.url() <> conn.request_path
end
