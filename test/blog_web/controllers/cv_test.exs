defmodule BlogWeb.CVTest do
  use BlogWeb.ConnCase, async: true

  @cv "/files/Franck_Tchowa_CV.pdf"

  test "the CV opens and the About and Contact pages link to it", %{conn: conn} do
    assert "%PDF" <> _ = conn |> get(@cv) |> response(200)

    for page <- ["/about", "/contact"] do
      assert conn |> get(page) |> html_response(200) =~ ~s(href="#{@cv}")
    end
  end
end
