// Estado central da tela: um objeto e quem quer saber quando ele muda.
export function criarLoja(inicial) {
  let estado = inicial;
  const ouvintes = new Set();
  return {
    get: () => estado,
    set(parcial) {
      estado = { ...estado, ...(typeof parcial === 'function' ? parcial(estado) : parcial) };
      ouvintes.forEach((fn) => fn(estado));
    },
    ouvir(fn) {
      ouvintes.add(fn);
      return () => ouvintes.delete(fn);
    },
  };
}
