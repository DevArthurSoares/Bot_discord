defmodule MeuBot.Commands do
  def ping do
    "Pong!"
  end

  def cep(cep) do
    url = "https://viacep.com.br/ws/#{cep}/json/"

    case HTTPoison.get(url) do
      {:ok, response} ->
        data = Jason.decode!(response.body)
        "#{data["logradouro"]}, #{data["bairro"]} - #{data["localidade"]}/#{data["uf"]}"

      _ ->
        "Erro ao consultar CEP"
    end
  end

  def lembrar(usuario_id, texto) do
    MeuBot.Store.adicionar_lembrete(usuario_id, texto)
    "Anotado! Vou me lembrar disso para você."
  end

  def listar_lembretes(usuario_id) do
    lista = MeuBot.Store.listar_lembretes(usuario_id)

    if lista == [] do
      "Você ainda não me pediu para lembrar de nada!"
    else
      "Aqui estão suas anotações:\n- " <> Enum.join(lista, "\n- ")
    end
  end

  def clima(cidade) do
    url = "https://api.hgbrasil.com/weather?format=json-array&user_ip=remote&city_name=#{URI.encode(cidade)}"

    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        dados = Jason.decode!(body)
        temperatura = get_in(dados, ["results", "temp"])
        "A temperatura atual em #{cidade} é de #{temperatura}°C."

      _ ->
        "Não consegui buscar o clima agora."
    end
  end

  # Comando de Múltiplos Parâmetros  Conversor de Moedas
  def converter(valor_str, de, para) do
    url = "https://open.er-api.com/v6/latest/#{String.upcase(de)}"

    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        taxas = Jason.decode!(body)["rates"]
        taxa = Map.get(taxas, String.upcase(para))

        if taxa do
          # Converte string para número
          valor = case Float.parse(valor_str) do
            {f, _} -> f
            :error ->
              case Integer.parse(valor_str) do
                {i, _} -> i * 1.0
                :error -> 0.0
              end
          end

          resultado = valor * taxa
          "💸 #{valor_str} #{String.upcase(de)} equivale a #{Float.round(resultado, 2)} #{String.upcase(para)}."
        else
          "Moeda de destino não encontrada."
        end
      _ ->
        "Erro na API de conversão."
    end
  end

  # Comando de Múltiplos Parâmetros  Info do GitHub
  def github(usuario, repositorio) do
    # User-Agent é obrigatório para a API do GitHub
    headers = [{"User-Agent", "MeuBot-Elixir"}]
    url = "https://api.github.com/repos/#{usuario}/#{repositorio}"

    case HTTPoison.get(url, headers) do
      {:ok, %{status_code: 200, body: body}} ->
        dados = Jason.decode!(body)
        estrelas = dados["stargazers_count"]
        linguagem = dados["language"] || "Múltiplas/Texto"

        "🐙 O repositório #{usuario}/#{repositorio} foi escrito principalmente em #{linguagem} e possui #{estrelas} estrelas!"
      _ ->
        "Repositório não encontrado ou limite da API atingido."
    end
  end
  # Comando que combina duas APIs
  def info_completa(cep) do

    with {:ok, %{body: body_cep}} <- HTTPoison.get("https://viacep.com.br/ws/#{cep}/json/"),
         data_cep <- Jason.decode!(body_cep),
         cidade when is_binary(cidade) <- data_cep["localidade"],
         # Cidade da 1 api pra 2api
         {:ok, %{body: body_clima}} <- HTTPoison.get("https://api.hgbrasil.com/weather?format=json-array&city_name=#{URI.encode(cidade)}"),
         data_clima <- Jason.decode!(body_clima) do

      temp = get_in(data_clima, ["results", "temp"])
      "📍 Localizado: #{cidade}. 🌡️ O clima lá agora é de #{temp}°C."
    else
      _ -> "Não consegui combinar as informações para este CEP. Verifique se o CEP é válido."
    end
  end
end
