# Training — Diretrizes de produto e implementação

Registro de decisões de 25/12/2026. Este documento distingue decisões aprovadas de propostas e questões abertas. Não constitui implementação nem prescrição clínica.

## 1. Propósito

Aplicativo iOS nativo para estabelecer e manter uma rotina de exercícios sem máquinas ou equipamentos especializados. Calistenia, mobilidade e práticas como tai chi sentado são possibilidades. O foco é executar o treino, não conversar com uma IA. Simplicidade e continuidade são prioridades.

## 2. Identidade visual

Decisões aprovadas:
- Personagem treinador: capivara esportista.
- Estética: massinha (clay).
- Ícone do aplicativo: a própria capivara, reconhecível em tamanho reduzido.
- Interface lúdica, leve, com personagem animado e integração visual inspirada na experiência dos Dots.
- Cores suaves para atividades pendentes; versões vibrantes das mesmas cores para atividades realizadas.

Direção proposta, ainda não aprovada: explorar acessórios esportivos simples, expressão amigável, silhueta reconhecível e fundo limpo. Criar uma referência visual canônica antes de produzir variações e animações. Paleta definitiva, nome do personagem e vestuário permanecem abertos. Nenhuma imagem foi gerada ou aprovada até esta data.

## 3. Jornada — tela principal aprovada

- Calendário vertical com rolagem, começando no mês corrente e abrangendo os onze meses seguintes.
- Fases de exercícios representadas por blocos cromáticos, independentes das fronteiras dos meses.
- Header dinâmico, sem título fixo; streak em destaque, grande, lúdico e alinhado à esquerda.
- Treinador animado, exercitando-se no centro do header.
- Indicadores de congelamento disponíveis.
- Três congelamentos renovados semanalmente, aos domingos, para dias perdidos.
- Caso o streak seja zerado, possibilidade de recuperá-lo uma única vez fazendo dois treinos no mesmo dia, com intervalo mínimo de 4 horas entre eles. O prazo para a recuperação é de 1 semana. Não duplicar automaticamente carga ou intensidade dentro de um mesmo treino.
- Nomes, duração e conteúdo das fases são definidos pelo próprio treino. Os nomes Despertar, Fundação, Construção, Evolução, Consolidação e Autonomia foram ilustrativos, não definitivos.
- Dias de descanso são estabelecidos pelo usuário no Perfil.
- Datas e horários seguem o fuso local do aparelho.

## 4. Execução do treino — tela aprovada

Uma tela simples, com preparação e execução no mesmo contexto, sem navegação desnecessária.

Elementos:
- Nome do exercício e progresso no treino.
- Animação Rive (`.riv`) em loop demonstrando o movimento, ocupando a maior parte da área útil. As demonstrações vêm do catálogo de exercícios descrito em `TRAINING_FORMAT.md`.
- Botão principal Iniciar, transformando-se em Pausar ou Continuar conforme o estado.
- Cronômetro regressivo quando aplicável.
- Repetições e séries quando aplicáveis.
- Voltas de circuito quando aplicáveis.
- Descanso entre séries ou exercícios quando aplicável.
- Reiniciar, avançar e consultar dúvidas.
- Indicação do próximo exercício.
- Sem TabBar durante a execução.

Comportamento aprovado como direção de interface:
- Demonstração visível antes do início.
- Transições coordenadas de título, animação e controles.
- Sinalização sonora e háptica nos segundos finais.
- Personagem descansando durante intervalos.
- Dúvidas acionam o personal contextual; o treino é pausado.

O protótipo apresentado era ilustrativo. Não há detecção automática de movimentos aprovada. A contagem manual foi demonstrada; o mecanismo definitivo de registro de repetições permanece aberto. As demonstrações devem ser tecnicamente revisadas antes do uso real.

## 5. Navegação e personal trainer

Decisão de 25/12/2026: o aplicativo terá três abas, Jornada, Treino e Perfil. A tela de personal fica fora por enquanto. Ainda em aberto: se o botão de dúvidas da execução do treino permanece.

Treinos: a ideia é que uma IA elabore o treino fora do aplicativo e o usuário envie o arquivo resultante ao app por upload. O formato desse arquivo e do catálogo de exercícios está em [`TRAINING_FORMAT.md`](TRAINING_FORMAT.md).

Registro anterior, mantido como histórico:

- Conversa contextual para dúvidas no treino, mudanças de treino e congelamentos.
- Não manter uma aba permanente de chat.
- O treinador conversa para estabelecer ou adaptar treinos.
- A referência visual discutida foi um personagem pequeno flutuando no centro de um header translúcido sobre a conversa.
- O usuário decidiu deixar a tela de chat em aberto por enquanto. Não consolidar seu layout nem implementar entradas adicionais sem revisão.

## 6. Dados e integrações

Decisões de 25/12/2026:
- Sem login.
- Sem Neon e sem servidor: tudo fica no aparelho.
- Sem integração com OpenAI no app. A IA elabora o treino fora do aplicativo e o usuário envia o arquivo por upload (`TRAINING_FORMAT.md`).
- Demonstrações dos exercícios em arquivos `.riv` (Rive), referenciados pelo catálogo de exercícios.

Registro anterior, substituído pelas decisões acima: login Google, Neon como persistência, cadastro de treinos do ChatGPT no Neon e integração com IA para o treinador conversacional.

Implementação atual:
- Dados guardados num arquivo JSON no próprio iPhone (Application Support), com proteção de arquivo do sistema. Apagar o app apaga os dados.
- Sem sincronização entre aparelhos e sem backup próprio do app.
- Rive como possibilidade também para animações do personagem.

Não expor credenciais, tokens ou strings de conexão no aplicativo ou no GitHub. O repositório é público. Não registrar dados pessoais de saúde, conversas privadas ou treinos individualizados sensíveis em arquivos públicos.

## 7. Princípios de engenharia

- Desenvolvimento iOS nativo em Swift.
- DRY, componentização, separação de responsabilidades, estado centralizado e reatividade.
- Animações e transições como parte da experiência, não como decoração desconectada do estado.
- Continuidade visual, feedback háptico, acessibilidade e respeito à redução de movimento.
- Liquid Glass quando apropriado à plataforma, sem prejudicar legibilidade.
- Builds e testes em nuvem via GitHub Actions; não executar localmente sem autorização.
- Trabalhar em branch separada de desenvolvimento após a documentação inicial; não mesclar código sem revisão.
- Não presumir que protótipos visuais equivalem a implementações funcionais.

## 8. Ordem de implementação

1. Identidade visual: capivara e ícone; aprovar referência canônica.
2. Fundação mínima SwiftUI, navegação e componentes compartilhados.
3. Jornada e calendário.
4. Execução do treino e máquina de estados.
5. Persistência local no aparelho.
6. Perfil: dias de descanso, planos enviados e preferências.
7. Personal contextual, após retomar a definição da interface.
8. Polimento, acessibilidade e testes.

A primeira entrega deve permanecer básica e simples. Não ampliar o escopo sem aprovação. Navegação aprovada em 25/12/2026: Jornada, Treino e Perfil, sem aba de progresso nem de personal.

## 9. Estado verificável

- Repositório: paulosince/training.
- README inicial registrado no commit 10f2eb612694bbff2040d8181052383324f7d151.
- Capivara: proposta 2 (com braços e sorriso) no ícone e na splash, aguardando aprovação como referência canônica.
- Implementado no PR #1, ainda em revisão: abas que deslizam, Jornada com dados reais, execução do treino, upload com validação e versões, sequência, congelamentos, recuperação e Perfil.
- Demonstrações: o app toca `.riv` pelo runtime do Rive quando o arquivo existe; até lá mostra um substituto provisório. Nenhum `.riv` foi produzido.
- Chat e personal contextual adiados.
- Builds e testes rodam no GitHub Actions a cada push.
