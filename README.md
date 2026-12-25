# Training

Aplicativo iOS nativo de exercícios sem máquinas ou equipamentos especializados.

## Produto

- Jornada: calendário vertical móvel de 12 meses, começando no mês atual. Fases independentes das fronteiras mensais; cores suaves para pendências e vibrantes para exercícios realizados.
- Header lúdico, streak grande alinhado à esquerda e personagem treinador animado no centro.
- Três congelamentos renovados semanalmente. Recuperação de streak mediante desafio seguro; regra exata ainda aberta.
- Treino: demonstração animada em loop (Rive, `.riv`, vinda do catálogo de exercícios), início, pausa, retomada, tempo, repetições, séries, voltas e descanso quando aplicáveis. Interface simples, sem distrações.
- Personal contextual: dúvidas, mudança de treino e congelamento. Não é uma aba permanente. Design da conversa em aberto.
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

Status: especificação inicial; implementação e testes ainda não realizados.
