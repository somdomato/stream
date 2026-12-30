#!/usr/bin/env liquidsoap
# Versão Docker do somdomato.liq
# Diferenças da produção:
#   - API Next.js: nextjs:3000 (Docker DNS) em vez de localhost:3000
#   - Icecast host: icecast (Docker DNS) em vez de localhost

settings.init.allow_root := false
settings.harbor.bind_addrs := ["0.0.0.0"]
settings.log.stdout := true
settings.log.level := 3

# Input ao vivo (DJ broadcast)
live = input.harbor("aovivo", port=8010, user="dj", password="hackme")

# Escapa aspas/barras para os valores entre aspas do protocolo annotate:.
def annotate_value(s) =
  s = string.replace(pattern="\\\\", fun (_) -> "\\\\", s)
  string.replace(pattern="\"", fun (_) -> "\\\"", s)
end

# Próxima música via API do Next.js
def next()
  def request_function() =
    resp = http.get(timeout=10., "http://nextjs:3000/api/music")
    # JSON lido pelo próprio Liquidsoap: passar título/artista por um shell
    # deixaria uma tag com aspas executar comandos.
    try
      let json.parse (track : {path?: string, title?: string, artist?: string}) = resp
      path = track.path ?? ""
      if path == "" then
        null()
      else
        title = annotate_value(track.title ?? "")
        artist = annotate_value(track.artist ?? "")
        log("Próxima música: #{path}")
        request.create("annotate:title=\"#{title}\",artist=\"#{artist}\":#{path}")
      end
    catch err do
      log("Resposta inválida da API: #{err}")
      null()
    end
  end
  request.dynamic(id="next_track", request_function)
end

autodj = next()

# Prioridade: ao vivo > autodj
radio = fallback(track_sensitive=false, [live, autodj])

output.icecast(
  %mp3(bitrate=128, samplerate=44100, id3v2=true),
  name = "Radio Som do Mato",
  description = "A mais sertaneja!",
  genre = "Sertanejo",
  url = "https://somdomato.com",
  host = "icecast",
  port = 8000,
  password = "hackme",
  mount = "/radio.mp3",
  encoding = "UTF-8",
  mksafe(radio))
