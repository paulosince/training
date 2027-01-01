# Training — decisões de produto

Registro de 01/01/2027, quando o app passou a ser uma PWA da família. Substitui o registro de 25/12/2026, que descrevia um app iOS nativo.

## 1. Propósito

Ajudar a família a manter uma rotina de exercícios sem máquinas nem equipamentos. O foco é fazer o treino do dia e manter a sequência.

## 2. Plataforma

- App web instalável (PWA), em JavaScript puro com módulos ES, sem framework.
- Separação de responsabilidades, sem repetição de código.
- Funciona sem internet: o app fica guardado no aparelho e os registros sobem quando a conexão voltar.
- Tema claro e escuro, escolhido à mão ou seguindo o aparelho.
- Login com e-mail e senha (decisão de 01/01/2027, no lugar do Google). O e-mail é confirmado com um código na criação da conta. Dados no Neon.

## 3. Família e perfis

- Uma conta da família entra uma vez por aparelho. Outra conta entra na mesma família com um código de convite gerado na aba Perfil.
- Ao abrir o app, aparece uma fotinha para cada pessoa cadastrada, como na escolha de usuário do Windows.
- Cada pessoa tem nome, cor, foto, dias de descanso, plano de treino e sequência próprios.

## 4. Calendário

- Rolagem vertical sem fim, para o passado e para o futuro.
- Cada fase do plano é uma faixa de cor contínua, que atravessa semanas. Feito fica na cor viva da fase; a fazer, na mesma cor suave.
- No topo: a sequência de dias, os congelamentos da semana e a fase atual.
- Datas no fuso do aparelho.

## 5. Sequência, congelamento e recuperação

- A sequência conta os dias com treino feito. Dia de descanso não quebra a sequência.
- O treino não tem dia marcado: o app encaixa a fila do plano nos dias que não são de descanso. Dia perdido empurra a fase; nenhum treino é pulado.
- Até 3 dias perdidos por semana (de domingo a sábado) são cobertos por congelamento e não quebram a sequência. Os congelamentos renovam aos domingos.
- O quarto dia perdido na semana zera a sequência. Dá para recuperá-la uma única vez, em até 7 dias, fazendo dois treinos no mesmo dia, com pelo menos 4 horas entre eles.

## 6. Treino

- Mostra o próximo treino do plano, com o nome da fase e a posição nela.
- Cada exercício tem de 1 a 3 desenhos de como é feito, para reconhecer só de bater o olho.
- Exercício por repetições: um botão para cada série. Tocar marca a série; tocar de novo na última marcada desmarca.
- Exercício por tempo: cronômetro com iniciar, pausar e continuar. Ao terminar, a série é marcada sozinha. Vibra nos 3 segundos finais, onde o aparelho permite.
- Descanso entre séries aparece como contagem regressiva quando o plano define.
- Concluir treino fica disponível quando todas as séries estão marcadas.

## 7. Movimento

Nada surge nem some do nada: trocas de tela deslizam, a foto escolhida voa até o topo do calendário, a pílula da barra de abas acompanha o dedo, séries se enchem de cor a partir do centro, cartões feitos se recolhem e os números da sequência rolam. Com "reduzir movimento" ligado no aparelho, as animações ficam curtas.

## 8. Fora por enquanto

Personal trainer com IA, conversa dentro do app e personagem animado.
