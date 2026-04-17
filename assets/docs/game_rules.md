# REGRAS DO JOGO — RPG MULTIPLAYER
## Sistema de Jogo: Fantasia Heroica (D&D 5e Simplificado)

---

## 📖 VISÃO GERAL

Este é um RPG de mesa digital e cooperativo. Um Mestre (IA) narra a história, e os jogadores controlam seus personagens individualmente. O jogo possui dois modos: **Exploração** e **Combate**.

---

## 👥 JOGADORES E PERSONAGENS

- Cada jogador entra na campanha com um único personagem.
- O personagem possui: **Raça, Classe, Nível, HP, Atributos (FOR, DES, CON, INT, SAB, CAR)** e **Inventário**.
- Personagens podem subir de nível ao acumular pontos de XP.

---

## 🗺️ MODO EXPLORAÇÃO

No modo exploração, **qualquer jogador pode agir a qualquer momento**.

- Descreva o que seu personagem faz, diz ou tenta fazer.
- O Mestre (IA) narra as consequências e pode solicitar **Testes de Habilidade**.
- **Testes de Habilidade:** Quando o Mestre pede, o servidor rola `1d20 + Modificador do Atributo` automaticamente.
  - **Sucesso:** A ação ocorre como planejado.
  - **Fracasso:** O Mestre narra um resultado inesperado ou negativo.
- Não há limite de ações por turno.

---

## ⚔️ MODO COMBATE

O combate entra em cena quando há uma ameaça iminente. A tela muda de aparência.

### Iniciativa
1. O servidor rola `1d20 + Modificador de Destreza` para cada personagem e inimigo.
2. A **Fila de Turnos** é criada do maior para o menor resultado.
3. No empate, personagens jogadores têm prioridade.

### Estrutura de um Turno
Cada personagem tem uma **Economia de Ações** por turno:

| Ação | Descrição |
|------|-----------|
| 🗡️ **Ação Principal** | Atacar, Lançar Magia, Esquivar, Ajudar, Correr (Dash) |
| ⚡ **Ação Bônus** | Poção de Cura, Magias Bônus, Habilidades de Classe |
| 🏃 **Movimento** | Mover até o seu limite de deslocamento (padrão: 9m) |
| 💬 **Ação Livre** | Falar uma frase, largar um item |

### Resolvendo um Ataque
1. Jogador declara: *"Ataco o Goblin com minha espada."*
2. O servidor rola `1d20 + Bônus de Ataque`.
3. Compara com o **Armor Class (AC)** do alvo.
   - **Resultado ≥ AC → ACERTO**: Rola dado de dano (ex: `1d8 + Modificador de Força`). HP diminui.
   - **Resultado < AC → ERRO**: O golpe erra ou é bloqueado.
4. O Mestre narra o resultado.

### Fim de Turno
- O jogador aperta "Passar Turno" ou o tempo esgota.
- O servidor passa para o próximo na fila.

### Morte e Incapacitação
- **HP = 0:** O personagem fica Inconsciente. Aliados podem estabilizá-lo.
- **HP < 0 (dano em excesso):** Morto. O personagem é removido da campanha.

---

## 💊 CURA E RECUPERAÇÃO

- **Poção de Cura:** `2d4 + 2` HP. Consome uma Ação Bônus em Combate.
- **Descanso Curto** (1 hora fora da batalha): Gasta Dados de Vida para recuperar HP.
- **Descanso Longo** (8 horas): Recupera todo o HP e metade dos Dados de Vida.

---

## 💰 OURO E INVENTÁRIO

- Cada personagem possui uma bolsa de **Ouro (GP)**.
- Itens podem ser comprados em locais de comércio ou encontrados em pilhagens.
- O inventário tem peso máximo: `15 × Modificador de Força`.

---

## 🌟 EXPERIÊNCIA E NÍVEL

| Nível | XP Necessário |
|-------|--------------|
| 1     | 0            |
| 2     | 100          |
| 3     | 300          |
| 4     | 600          |
| 5     | 1000         |
| ...   | +500/nível   |

- XP é concedido pelo Mestre ao fim de confrontos e pela conclusão de objetivos.
- **Subir de Nível:** HP máximo aumenta, novos poderes desbloqueiam, atributos melhoram.

---

## 🎭 ROLEPLAY E CANAIS DE COMUNICAÇÃO

| Canal | Descrição |
|-------|-----------|
| 🎭 **Personagem (IC)** | Roleplay puro. Suas ações e falas. O Mestre responde e narra. |
| 💬 **Grupo (OOC)** | Chat fora do personagem. Para dúvidas técnicas ou papo livre. A IA não responde. |

### 🔗 Sistema de Resposta (Reply)
- Use o ícone de seta em qualquer mensagem para responder diretamente.
- Isso cria uma citação visual, facilitando a organização da conversa.

### 🔒 Trava de Turno (Turn-Lock)
Para manter o fluxo narrativo organizado, o canal **Personagem (IC)** possui uma trava automática:
- Ao responder ou ser marcado para uma interação, seu campo de texto no canal IC ficará bloqueado ("esperando resposta").
- Isso evita que múltiplos jogadores ajam ao mesmo tempo de forma confusa.
- **Importante:** O canal **Grupo (OOC)** nunca trava. Você pode se comunicar fora do personagem a qualquer momento.

---

## 🎭 ENTRADA NA AVENTURA (AI NARRATION)

Sua chegada à mesa é sempre um evento narrativo:
- **Início da Jornada:** Se você é o primeiro herói em uma nova campanha, o Mestre apresentará o mundo e dará o ponto de partida épico.
- **Juntando-se ao Grupo:** Se você entrar em uma aventura em andamento, o Mestre narrará sua chegada ao local atual (ex: entrando na taberna onde o grupo está) de forma orgânica.

---

## 🤝 COOPERAÇÃO E ESTRATÉGIA

- Jogadores podem usar a Ação Principal para **Ajudar** um aliado, dando vantagem na próxima rolagem dele.
- Compartilhar Poções, ouro e itens é possível durante Exploração.
- Combinações de classe criam sinergia: Paladino protege → Mago ataca de longe.

---

## ⚠️ REGRAS DA MESA

1. Respeite os outros jogadores.
2. Não envie ações fora do seu turno em Combate (o campo estará bloqueado).
3. O Mestre (IA) tem a palavra final sobre regras ambíguas.
4. Você pode descrever qualquer ação — a criatividade é bem-vinda!

---

*Versão 1.0 — Última atualização: Abril 2026*
