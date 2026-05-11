defmodule MeuBot.Store do
  use GenServer

  # Aqui é o nome do caderninho onde vamos escrever
  @file_path "lembretes.json"

  # --- Peça de encaixe: Iniciar a memória ---
  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  # --- Peça de encaixe: Guardar um segredo ---
  def adicionar_lembrete(usuario_id, texto) do
    GenServer.cast(__MODULE__, {:adicionar, usuario_id, texto})
  end

  # --- Peça de encaixe: Mostrar os segredos ---
  def listar_lembretes(usuario_id) do
    GenServer.call(__MODULE__, {:listar, usuario_id})
  end

  # --- Lógica interna (O que acontece dentro da mochila) ---
  @impl true
  def init(_state) do
    {:ok, carregar_do_arquivo()}
  end

  @impl true
  def handle_cast({:adicionar, usuario_id, texto}, estado_atual) do
    lista_do_usuario = Map.get(estado_atual, usuario_id, [])
    novo_estado = Map.put(estado_atual, usuario_id, lista_do_usuario ++ [texto])

    salvar_no_arquivo(novo_estado)
    {:noreply, novo_estado}
  end

  @impl true
  def handle_call({:listar, usuario_id}, _from, estado_atual) do
    lista = Map.get(estado_atual, usuario_id, [])
    {:reply, lista, estado_atual}
  end

  defp carregar_do_arquivo do
    case File.read(@file_path) do
      {:ok, conteudo} -> Jason.decode!(conteudo)
      {:error, _} -> %{}
    end
  end

  defp salvar_no_arquivo(dados) do
    File.write!(@file_path, Jason.encode!(dados))
  end
end
