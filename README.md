# Training

Aplicativo iOS nativo de exercícios sem máquinas ou equipamentos especializados.

## Produto

- Jornada: calendário vertical móvel de 12 meses, começando no mês atual. Fases independentes das fronteiras mensais; cores suaves para pendências e vibrantes para exercícios realizados.
- Header lúdico, streak grande alinhado à esquerda e personagem treinador animado no centro.
- Três congelamentos renovados semanalmente, aos domingos. Se o streak zerar, recuperação uma única vez com dois treinos no mesmo dia, com intervalo mínimo de 4 horas entre eles, em até 1 semana.
- Treino: demonstração animada em loop (Rive, `.riv`, vinda do catálogo de exercícios), início, pausa, retomada, tempo, repetições, séries, voltas e descanso quando aplicáveis. Interface simples, sem distrações.
- Personal: a tela de personal fica fora por enquanto. Ainda em aberto se o botão de dúvidas na execução do treino permanece.
- Login Google; avaliar alternativa Apple conforme requisitos de distribuição.
- Neon para persistência; integração com OpenAI API por backend seguro. Treinos elaborados no ChatGPT também poderão ser cadastrados no Neon.

## Arquitetura proposta

Swift e SwiftUI; componentes reutilizáveis, estado centralizado, reatividade, continuidade visual, animações, transições, feedback háptico e acessibilidade. Desenvolvimento e testes em nuvem via GitHub Actions. Nenhum segredo no cliente ou repositório.

## Escopo inicial

1. Fundação nativa.
2. Jornada.
3. Execução do treino.
4. Persistência e API.
5. Autenticação.
6. Personal contextual.
7. Polimento e testes.

As demonstrações de exercícios precisam de revisão técnica. Não armazenar dados pessoais de saúde neste repositório público.

## Como compilar

O projeto Xcode é gerado pelo [XcodeGen](https://github.com/yonaskolb/XcodeGen) a partir de `project.yml` e não fica no repositório. Para instalar num iPhone, copie `Config/Local.xcconfig.example` para `Config/Local.xcconfig` e coloque o seu Team ID; esse arquivo fica fora do Git e sobrevive a cada `xcodegen generate`. O GitHub Actions (`.github/workflows/ios.yml`) gera o projeto, compila e roda os testes em simulador de iPhone a cada push.

Status: fundação inicial (três abas vazias, splash e primeira proposta da capivara) em revisão; conteúdo das telas ainda não implementado.
