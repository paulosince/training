-- Catálogo de exercícios sem equipamento. Cada código tem um desenho no app
-- (js/dominio/figuras.js). Um exercício novo pode entrar aqui direto pelo
-- banco; enquanto não tiver desenho, o app mostra um desenho genérico.
insert into treino.exercicios (codigo, nome, tipo, dica) values
  ('agachamento', 'Agachamento', 'repeticoes', 'Pés na largura dos ombros, desça como quem vai sentar e suba empurrando o chão.'),
  ('agachamento_isometrico', 'Agachamento na parede', 'tempo', 'Costas apoiadas na parede, joelhos dobrados perto de 90 graus. Segure.'),
  ('afundo', 'Afundo', 'repeticoes', 'Um passo à frente e desça até os dois joelhos dobrarem. Alterne as pernas.'),
  ('ponte_gluteo', 'Ponte de glúteo', 'repeticoes', 'Deitado, pés no chão: suba o quadril até alinhar com os joelhos e desça devagar.'),
  ('flexao', 'Flexão', 'repeticoes', 'Corpo reto, desça o peito perto do chão e empurre de volta.'),
  ('flexao_joelhos', 'Flexão com joelhos', 'repeticoes', 'Joelhos no chão, corpo reto dos joelhos à cabeça. Desça e empurre.'),
  ('flexao_inclinada', 'Flexão inclinada', 'repeticoes', 'Mãos num apoio alto e firme, como uma mesa. Quanto mais alto, mais fácil.'),
  ('prancha', 'Prancha', 'tempo', 'Antebraços e pontas dos pés no chão, corpo reto. Segure sem deixar o quadril cair.'),
  ('prancha_lateral', 'Prancha lateral', 'tempo', 'De lado, apoiado num antebraço, quadril alto. Troque de lado na série seguinte.'),
  ('abdominal', 'Abdominal curto', 'repeticoes', 'Deitado, joelhos dobrados: tire os ombros do chão e volte devagar.'),
  ('escalador', 'Escalador', 'tempo', 'Na posição de flexão, traga um joelho de cada vez em direção ao peito.'),
  ('polichinelo', 'Polichinelo', 'tempo', 'Abra pernas e braços ao mesmo tempo e feche, num ritmo constante.'),
  ('marcha_no_lugar', 'Marcha no lugar', 'tempo', 'Levante os joelhos alternadamente, braços acompanhando.'),
  ('corrida_parada', 'Corrida parada', 'tempo', 'Corra sem sair do lugar, na ponta dos pés.'),
  ('superman', 'Super-homem', 'repeticoes', 'De bruços, tire braços e pernas do chão ao mesmo tempo e volte.'),
  ('elevacao_panturrilha', 'Elevação de panturrilha', 'repeticoes', 'Em pé, suba na ponta dos pés e desça devagar.'),
  ('elevacao_bracos', 'Elevação dos braços', 'repeticoes', 'Em pé, leve os braços esticados do lado do corpo até acima da cabeça.'),
  ('rotacao_ombros', 'Rotação dos ombros', 'tempo', 'Braços abertos, faça círculos pequenos com as mãos.'),
  ('perdigueiro', 'Perdigueiro', 'repeticoes', 'De quatro apoios, estique um braço e a perna oposta. Alterne.'),
  ('alongamento_posterior', 'Alongamento posterior', 'tempo', 'Sentado com as pernas esticadas, leve as mãos em direção aos pés sem forçar.')
on conflict (codigo) do update set nome = excluded.nome, tipo = excluded.tipo, dica = excluded.dica;
