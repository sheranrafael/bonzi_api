class TransacoesController < ApplicationController
  def create
    transaction = transaction_params
    return head :bad_request unless transaction
    return head :unprocessable_entity if transaction[:valor].negative?
    return head :unprocessable_entity if transaction[:data_hora].future?

    TransactionStore.add(**transaction)

    head :created
  end

  def destroy
    TransactionStore.clear

    head :ok
  end

  private

  def transaction_params
    payload = JSON.parse(request.body.read)
    return unless payload.is_a?(Hash)
    return unless payload.key?("valor") && payload.key?("dataHora")

    {
      valor: parse_value(payload["valor"]),
      data_hora: Time.iso8601(payload["dataHora"].to_s)
    }
  rescue JSON::ParserError, ArgumentError, TypeError
    nil
  end

  def parse_value(value)
    return value.to_f if value.is_a?(Numeric)

    Float(value)
  end
end
