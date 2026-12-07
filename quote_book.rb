class QuoteBook
  def initialize
    @quotes = []
  end

  def add(text)
    text = text.strip
    raise ArgumentError, "Ett citat kan inte vara tomt." if text.empty?
    raise ArgumentError, "Det citatet finns redan." if @quotes.include?(text)

    @quotes << text
  end

  def random
    @quotes.sample
  end

  def count
    @quotes.length
  end
end
