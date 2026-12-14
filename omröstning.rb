class Omröstning
  def initialize(fråga, alternativ)
    @fråga = fråga
    @alternativ = {}
    alternativ.each { |a| @alternativ[a] = 0 }
  end

  def set_alternativ(alternativ)
    @alternativ = {}
    alternativ.each { |a| @alternativ[a] = 0 }
  end

  def set_fråga(fråga)
    @fråga = fråga
  end

  def rösta(nummer)
    val = @alternativ.keys[nummer - 1]
    @alternativ[val] += 1
    @alternativ[val]
  end

  def count
    @alternativ.length
  end

  def resultat
    text = @fråga
    @alternativ.each.with_index(1) do |(val, röster), nummer|
      text += "\n#{nummer}. #{val}: #{röster} röster"
    end
    text
  end

end
