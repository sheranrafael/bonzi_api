require "rails_helper"

RSpec.describe "Transactions", type: :request do
  before { delete "/transacao" }

  describe "POST /transacao" do
    it "stores a valid transaction" do
      post "/transacao", params: {
        valor: 10.50,
        dataHora: 1.second.ago.iso8601
      }.to_json

      expect(response).to have_http_status(:created)
    end

    it "accepts zero value transactions" do
      post "/transacao", params: {
        valor: 0,
        dataHora: 1.second.ago.iso8601
      }.to_json

      expect(response).to have_http_status(:created)
    end

    it "rejects malformed JSON" do
      post "/transacao", params: "{"

      expect(response).to have_http_status(:bad_request)
    end

    it "rejects invalid payloads" do
      post "/transacao", params: { valor: "abc", dataHora: 1.second.ago.iso8601 }.to_json

      expect(response).to have_http_status(:bad_request)
    end

    it "rejects negative values" do
      post "/transacao", params: {
        valor: -1,
        dataHora: 1.second.ago.iso8601
      }.to_json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "rejects future dates" do
      post "/transacao", params: {
        valor: 1,
        dataHora: 1.minute.from_now.iso8601
      }.to_json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "DELETE /transacao" do
    it "clears stored transactions" do
      post "/transacao", params: { valor: 10, dataHora: 1.second.ago.iso8601 }.to_json
      delete "/transacao"
      get "/estatistica"

      expect(response.parsed_body).to include("count" => 0, "sum" => 0.0)
    end
  end
end
