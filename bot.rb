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
  body = ""
  begin
    body = if ras.empty? 
      Net::HTTP.get(URI("https://dog.ceo/api/breeds/image/random"))
    else
      body = Net::HTTP.get(URI("https://dog.ceo/api/breed/#{ras}/images/random"))
    end
  rescue
    event.respond("Jag kan inte nå hundarna just nu")
  end

  data = JSON.parse(body)

  begin
    if body == "" then raise end
    if data["code"] == 404 then raise end

    event.respond(data["message"])
    pp data
  rescue
    event.respond("jag kan inte hitta den rasen just nu")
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
