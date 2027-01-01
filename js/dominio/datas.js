// Datas como chaves "AAAA-MM-DD" no fuso do aparelho. Comparar chaves como
// texto dá a mesma ordem que comparar as datas.

const dois = (n) => String(n).padStart(2, '0');

export function chaveDe(data) {
  return `${data.getFullYear()}-${dois(data.getMonth() + 1)}-${dois(data.getDate())}`;
}

export function dataDe(chave) {
  const [a, m, d] = chave.split('-').map(Number);
  return new Date(a, m - 1, d);
}

export const hoje = (agora = new Date()) => chaveDe(agora);

export function somarDias(chave, dias) {
  const d = dataDe(chave);
  d.setDate(d.getDate() + dias);
  return chaveDe(d);
}

/** 0 = domingo ... 6 = sábado */
export const diaDaSemana = (chave) => dataDe(chave).getDay();

/** Domingo da semana do dia: os congelamentos renovam aos domingos. */
export const inicioDaSemana = (chave) => somarDias(chave, -diaDaSemana(chave));

export const menor = (a, b) => (a <= b ? a : b);
export const maior = (a, b) => (a >= b ? a : b);

export function diasEntre(de, ate) {
  return Math.round((dataDe(ate) - dataDe(de)) / 86400000);
}

/** Mês como { ano, mes } com mes de 0 a 11. */
export function somarMeses({ ano, mes }, n) {
  const d = new Date(ano, mes + n, 1);
  return { ano: d.getFullYear(), mes: d.getMonth() };
}

export const mesDe = (chave) => {
  const d = dataDe(chave);
  return { ano: d.getFullYear(), mes: d.getMonth() };
};

export function diasDoMes({ ano, mes }) {
  const total = new Date(ano, mes + 1, 0).getDate();
  return Array.from({ length: total }, (_, i) => chaveDe(new Date(ano, mes, i + 1)));
}

const nomesMes = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho',
  'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];
const nomesDia = ['domingo', 'segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado'];

export const nomeDoMes = (mes) => nomesMes[mes];
export const nomeDoDia = (dia) => nomesDia[dia];

export function descreverDia(chave) {
  const d = dataDe(chave);
  const texto = `${nomesDia[d.getDay()]}, ${d.getDate()} de ${nomesMes[d.getMonth()]}`;
  return texto[0].toUpperCase() + texto.slice(1);
}
