require "discordrb"
require "net/http"
require "json"

require_relative "quote_book"
require_relative "omröstning"


token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])

bot.message(content: "!hej") do |event|
  event.respond("Hej #{event.user.name}!")
  p event.content
  p event.user.name
end

bot.message(start_with: "!hund") do |event|
  ras = event.content.delete_prefix("!hund").strip.downcase

  url = if ras.empty?
    "https://dog.ceo/api/breeds/image/random"
  else
    "https://dog.ceo/api/breed/#{ras}/images/random"
  end

  begin
    response = Net::HTTP.get(URI(url))
  rescue SocketError
    event.respond("Jag kan inte nå hundarna just nu")
  end

  data = JSON.parse(response)

  if data["status"] == "success"
    event.respond(data["message"])
    pp data
  else
    event.respond("Jag kan inte hitta den rasen just nu")
  end
end





book = QuoteBook.new

bot.message(start_with: "!citat ny") do |event|
  text = event.content.delete_prefix("!citat ny")
  book.add(text)
  event.respond("Sparat. Citatboken har #{book.count} citat.")
end

bot.message(content: "!citat") do |event|
  quote = book.random
  if quote
    event.respond(quote)
  else
    event.respond("Citatboken är tom.")
  end
end

omröstning = nil

bot.message(start_with: "!omröstning") do |event|
  input = event.content.delete_prefix("!omröstning").strip.split(";")
  input.map! {|e| e.strip}
  fråga, *alternativ = input

  omröstning = Omröstning.new(fråga, alternativ)

  output = fråga + " "
  alternativ.each_with_index { |e, i|  
    output += "\n#{i}. #{e}"
  }

  puts output
  event.respond(output)
end

bot.message(start_with: "!rösta") do |event|
  input = event.content.delete_prefix("!rösta").strip
  antal_röster = omröstning.rösta(Integer(input))
  output = "Du har röstat på: #{input}. Den har nu #{antal_röster} röster"
  event.respond(output)
end

bot.message(start_with: "!resultat") do |event|
  event.respond(omröstning.resultat)
end

bot.message(start_with: "!avsluta") do |event|
  event.respond("#{omröstning.resultat} \n \n AVSLUTAD")
  omröstning = nil
end


bot.run
