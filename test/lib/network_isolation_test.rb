require "test_helper"

# Guards the "no real HTTP in tests" rule. If this fails, someone loosened
# WebMock in test_helper.rb: stub the request with a fixture instead.
class NetworkIsolationTest < ActiveSupport::TestCase
  test "real HTTP to external hosts is blocked" do
    assert_raises(WebMock::NetConnectNotAllowedError) do
      Net::HTTP.get(URI("https://api.bcb.gov.br/dados/serie/bcdata.sgs.433/dados/ultimos/1?formato=json"))
    end
  end

  test "stubbed requests work" do
    stub_request(:get, "https://servicodados.ibge.gov.br/api/v1/localidades/estados")
      .to_return(status: 200, body: "[]", headers: { "Content-Type" => "application/json" })

    assert_equal "[]", Net::HTTP.get(URI("https://servicodados.ibge.gov.br/api/v1/localidades/estados"))
  end
end
