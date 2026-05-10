require "rails_helper"

RSpec.describe "Statistics", type: :request do
  before { delete "/transacao" }

  it "returns zeroed statistics when there are no recent transactions" do
    get "/estatistica"

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq(
      "count" => 0,
      "sum" => 0.0,
      "avg" => 0.0,
      "min" => 0.0,
      "max" => 0.0
    )
  end

  it "returns statistics from the last 60 seconds" do
    post "/transacao", params: { valor: 10, dataHora: 1.second.ago.iso8601 }.to_json
    post "/transacao", params: { valor: 20, dataHora: 2.seconds.ago.iso8601 }.to_json
    post "/transacao", params: { valor: 50, dataHora: 2.minutes.ago.iso8601 }.to_json

    get "/estatistica"

    expect(response.parsed_body).to eq(
      "count" => 2,
      "sum" => 30.0,
      "avg" => 15.0,
      "min" => 10.0,
      "max" => 20.0
    )
  end
end
