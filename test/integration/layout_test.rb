require "test_helper"

class LayoutTest < ActionDispatch::IntegrationTest
  test "AC-1: a request to / renders with the pt-BR locale" do
    get "/"
    assert_response :success
    assert_equal :"pt-BR", I18n.locale
    assert_select "html[lang=?]", "pt-BR"
  end

  test "AC-6: root page renders the placeholder content" do
    get "/"
    assert_response :success
    assert_select "html[lang=?]", "pt-BR"
    assert_select "title", text: "Painel Brasil"
    assert_select "h1", text: "Painel Brasil"
    assert_includes response.body, "Site em construção."
  end

  test "AC-7: layout header links the site name to /" do
    get "/"
    assert_select "header a[href=?]", "/", text: "Painel Brasil"
  end

  test "AC-8: layout footer shows the license and the source code link" do
    get "/"
    assert_select "footer", text: /Código sob licença MIT/
    assert_select "footer a[href=?]", "https://github.com/pbragamiranda/painel-brasil", text: "Ver o código"
  end
end
