defmodule MeuBot.Consumer do
  use Nostrum.Consumer

  alias Nostrum.Api
  alias MeuBot.Commands

  def handle_event({:MESSAGE_CREATE, msg, _ws_state}) do
    # Evita loop
    if msg.author.bot != true do
      msg.content
      |> String.trim()
      |> despachar_comando(msg)
    end
  end

  def handle_event(_event) do
    :noop
  end


  # Comando sem parâmetro
  defp despachar_comando("!ping", msg) do
    Api.Message.create(msg.channel_id, Commands.ping())
  end

  # Comando com um parâmetro
  defp despachar_comando("!cep " <> cep, msg) do
    Api.Message.create(msg.channel_id, Commands.cep(cep))
  end

  # Comando com um parâmetro
  defp despachar_comando("!clima " <> cidade, msg) do
    Api.Message.create(msg.channel_id, Commands.clima(cidade))
  end
  # Comando que combina duas APIs
  defp despachar_comando("!info_completa " <> cep, msg) do
    Api.Message.create(msg.channel_id, Commands.info_completa(cep))
  end

  # Comando com persistência
  defp despachar_comando("!lembrar " <> texto, msg) do
    # ID do usuario pra cada um ter seus lembretes
    usuario_id = to_string(msg.author.id)
    Api.Message.create(msg.channel_id, Commands.lembrar(usuario_id, texto))
  end

  # Comando com persistência
  defp despachar_comando("!lembretes", msg) do
    usuario_id = to_string(msg.author.id)
    Api.Message.create(msg.channel_id, Commands.listar_lembretes(usuario_id))
  end
# Comandos com 2 ou mais parâmetro
  defp despachar_comando(conteudo, msg) do
    partes = String.split(conteudo, " ")

    case partes do
      ["!conv", valor, de, para] ->
        Api.Message.create(msg.channel_id, Commands.converter(valor, de, para))

      ["!github", usuario, repositorio] ->
        Api.Message.create(msg.channel_id, Commands.github(usuario, repositorio))

      # Se não for um dos comando ignorar
      _ ->
        :ignore
    end
  end
  # Quando não for meu comando
  defp despachar_comando(_conteudo, _msg) do
    :ignore
  end
end
