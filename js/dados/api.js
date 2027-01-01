// Chamadas às funções do banco pela Data API do Neon (POST /rpc/<nome>).
import { DATA_API_URL } from '../config.js';

export class ErroApi extends Error {
  constructor(mensagem, { status = 0, codigo = '', semRede = false } = {}) {
    super(mensagem);
    this.status = status;
    this.codigo = codigo;
    this.semRede = semRede;
  }
  /** O aparelho perdeu o acesso (sessão apagada) e precisa entrar de novo. */
  get sessaoInvalida() {
    return this.message === 'sessao_invalida';
  }
  get semFamilia() {
    return this.message === 'sem_familia';
  }
}

export async function rpc(nome, argumentos, jwt) {
  let resposta;
  try {
    resposta = await fetch(`${DATA_API_URL}/rpc/${nome}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${jwt}` },
      body: JSON.stringify(argumentos),
    });
  } catch {
    throw new ErroApi('sem_rede', { semRede: true });
  }
  const texto = await resposta.text();
  const corpo = texto ? JSON.parse(texto) : null;
  if (!resposta.ok) {
    throw new ErroApi(corpo?.message ?? `erro_${resposta.status}`, { status: resposta.status, codigo: corpo?.code });
  }
  return corpo;
}
