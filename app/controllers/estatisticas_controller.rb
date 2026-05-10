class EstatisticasController < ApplicationController
  def index
    transactions = TransactionStore.since(60.seconds.ago)

    render json: statistics_for(transactions)
  end

  private

  def statistics_for(transactions)
    values = transactions.map(&:valor)
    return empty_statistics if values.empty?

    sum = values.sum

    {
      count: values.size,
      sum: sum,
      avg: sum / values.size,
      min: values.min,
      max: values.max
    }
  end

  def empty_statistics
    { count: 0, sum: 0.0, avg: 0.0, min: 0.0, max: 0.0 }
  end
end
