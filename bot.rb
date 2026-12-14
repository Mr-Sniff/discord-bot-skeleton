require "discordrb"
require "net/http"
require "json"

require_relative "quote_book"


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

bot.run
