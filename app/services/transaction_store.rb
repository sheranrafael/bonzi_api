class TransactionStore
  Transaction = Data.define(:valor, :data_hora)

  class << self
    def add(valor:, data_hora:)
      mutex.synchronize do
        transactions << Transaction.new(valor: valor, data_hora: data_hora)
      end
    end

    def clear
      mutex.synchronize { transactions.clear }
    end

    def since(time)
      mutex.synchronize do
        transactions.select { |transaction| transaction.data_hora >= time }
      end
    end

    private

    def transactions
      @transactions ||= []
    end

    def mutex
      @mutex ||= Mutex.new
    end
  end
end
