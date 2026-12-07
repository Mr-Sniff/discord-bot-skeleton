require "discordrb"
require "net/http"
require "json"


token = File.read("token.txt").strip
bot = Discordrb::Bot.new(token: token, intents: [:server_messages])

bot.message(content: "!hej") do |event|
  event.respond("Hej #{event.user.name}!")
  p event.content
  p event.user.name
end

#
# bot.message(start_with: "!hund") do |event|
#   ras = event.content.delete_prefix("!hund").strip.downcase
#   begin
#     event.respond("Här har du en hund bild")
#     if ras.empty?
#       body = Net::HTTP.get(URI("https://dog.ceo/api/breeds/image/random"))
#     else
#       begin
#         body = Net::HTTP.get(URI("https://dog.ceo/api/breed/#{ras}/images/random"))
#
#         if JSON.parse(body)["code"] == 404
#           raise
#         end
#
#       rescue
#         event.respond("jag kan inte hitta den rasen")
#       end
#     end
#     data = JSON.parse(body)
#     event.respond(data["message"])
#   rescue
#     event.respond("Jag kan inte hitta hundarna just nu")
#   end
# end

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

bot.run
