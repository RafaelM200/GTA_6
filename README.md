# Fuga Neon
![Fuga Neon](captura-jogo.png)


Fuga Neon é um pequeno jogo de condução e fuga, em vista de cima, feito para correr no navegador. É um jogo **original**, inspirado no género dos jogos de mundo aberto com perseguições policiais. Não usa personagens, mapas, logótipos nem outros materiais de nenhum jogo existente e **não tem qualquer ligação à Rockstar Games nem à Take-Two**.

## Como jogar

Apanha as malas de dinheiro espalhadas pela cidade e foge à polícia. Cada mala dá **$100** e sobe o nível de procurado, e quanto mais estrelas tiveres, mais carros da polícia te perseguem e mais depressa andam. O nível desce devagar com o tempo. Os choques contra prédios e os abalroamentos da polícia gastam a vida do carro.

Para guardar o dinheiro no banco tens de o **lavar** num esconderijo: um círculo azul a pulsar no chão (há 4 na cidade, também marcados no mapa). Pára o carro lá dentro durante **3 segundos** e o dinheiro é guardado. Se a vida chegar a zero, és apanhado e a polícia fica com 40% do dinheiro.

| Tecla | Ação |
| --- | --- |
| `W` / `↑` | Acelerar |
| `S` / `↓` | Travar e marcha-atrás |
| `A` `D` / `←` `→` | Virar |
| `Espaço` | Travão de mão (derrapar) |
| `Shift` | Nitro (precisa de carga, ver abaixo) |
| `R` | Mudar de estação de rádio |
| `F` | Sair do carro (quando está quase parado) ou, a pé, entrar no carro estacionado ou roubar um carro civil |
| `L` | Modo furtivo (luzes apagadas) |
| `Esc` | Fechar o painel aberto ou, sem painel, pausar |
| Rato (botão esquerdo) | Disparar na direção do cursor |
| `Q` | Trocar de arma (entre as que já compraste) |
| `P` | Pausar o jogo (mostra um resumo dos controlos) |
| `M` | Abrir ou fechar o mapa da cidade (pausa o jogo) |
| `Enter` | Começar ou recomeçar |

## Interface

- **Minimapa** no canto inferior direito, com a zona à volta do carro, as malas (amarelo) e a polícia (vermelho e azul).
- **Mapa completo** com a cidade toda e os nomes dos bairros.
- Uma seta néon à volta do carro aponta para a mala mais próxima (amarela) ou, quando a vida está baixa, para o esconderijo mais próximo (azul).
- **Textos flutuantes** no local da ação (`+$125`, `Combo x2.00`, `-15 HP`, `Carro roubado`).
- **Mira néon** no lugar do cursor, que se expande a cada tiro.
- **Resumo no fim de cada corrida:** tempo, contratos concluídos, maior combo, dinheiro ganho, dinheiro perdido (oficinas e polícia) e dinheiro guardado.
- **Setas à volta do carro:** amarela para a mala mais próxima, azul para o esconderijo mais próximo e roxa para o objetivo do contrato. No mapa, os esconderijos ficam **vermelhos** quando há polícia perto, e a moldura do minimapa muda de cor com o nível de procurado.
- **Contorno no chão** dos prédios, que mostra a caixa de colisão (o telhado em 2.5D desloca-se, o chão não).
- **Carreira** no menu: polícias abatidos, carros roubados, contratos concluídos, helicópteros abatidos, distância percorrida e dinheiro lavado, tudo guardado no navegador.
- **Velocímetro** em km/h, com o nome do veículo, ao fundo do ecrã.
- **Combo:** cada mala seguida vale mais 25% (até 3 vezes o valor). Tens **8 segundos** entre malas para o manter, e uma barra fina por baixo do dinheiro mostra o tempo que falta. O combo também volta ao início com qualquer dano.
- **Fogo no capô** quando a vida está abaixo de 20%.
- **Loja** no menu inicial, para gastar o dinheiro do banco:
  - **Motor** (5 níveis): mais aceleração e velocidade máxima.
  - **Pneus** (4 níveis): mais aderência e resposta na direção.
  - **Blindagem** (5 níveis): mais vida.
  - **Cores** do carro.
  - **Veículos** (desportivo, todo-o-terreno e mota), com barras que comparam velocidade, aceleração, blindagem e aderência antes de comprares.
  - **Armas** (metralhadora, caçadeira, lança-granadas e pulso EMP).
  - **Radar** (3 níveis): aumenta o alcance do minimapa.
  - **Lavagem rápida** (3 níveis): tira 0,5 segundos de cada nível ao tempo de espera nos esconderijos.
- O banco, as melhorias, a cor e o melhor resultado ficam guardados no navegador.

## Veículos

O teu carro inicial é o **Cupê**. Na loja podes comprar outros modelos, e os carros civis na estrada também são de vários tipos (podes roubá-los com `F`).

| Modelo | Característica |
| --- | --- |
| Cupê | Equilibrado. Recebe as melhorias da loja. |
| Desportivo ($2500) | Muito rápido e com boa aderência, mas frágil. |
| Todo-o-terreno ($2000) | Pesado e resistente, esmaga os bloqueios da SWAT ao passar. |
| Muscle blindado ($3500) | O mais resistente de todos, também esmaga bloqueios, mas é pesado e tem pouca aderência. |
| Mota ($1500) | Ágil e rápida, mas muito frágil. |
| Sedan | Só aparece como carro civil. |

As melhorias de motor, pneus e blindagem só se aplicam ao veículo que comprares. Um carro roubado tem os atributos de fábrica e a vida cheia, mas roubá-lo sobe meia estrela de procurado.

## Combate

Clica com o rato para disparar na direção da mira, de dentro do carro ou a pé. A pistola é gratuita e as outras armas compram-se na loja:

| Arma | Preço | Como funciona |
| --- | --- | --- |
| Pistola | grátis | Precisa e equilibrada. |
| Metralhadora | $1800 | Cadência altíssima, pouco dano por tiro. |
| Caçadeira | $1500 | 5 projéteis em leque, curto alcance. |
| Lança-granadas | $3000 | Explosão em área que destrói bloqueios e carros civis e danifica a polícia e o helicóptero. |
| Pulso EMP | $2200 | Sem dano: abranda e atordoa os carros da polícia num raio curto e pára o trânsito à volta durante alguns segundos. |

- **3 acertos** num carro da polícia desativam-no, e cada acerto fura-lhe os pneus (anda mais devagar durante alguns segundos).
- **Explosões:** um carro da polícia desativado explode ao fim de cerca de 1 segundo. A onda de choque danifica os polícias e os carros civis à volta (e a ti, se estiveres perto), o que pode provocar uma reação em cadeia.
- **3 acertos** num bloqueio da SWAT destroem-no.
- **Helicóptero:** a 5 estrelas podes disparar contra ele. Com dano suficiente cai em chamas, dá **$1000** e o holofote desaparece durante 30 segundos.
- Os peões polícias disparam em ti se passares devagar perto deles com nível de procurado ativo. Cada tiro tira 4 de vida.

## Contratos

Marcadores roxos com um "!" aparecem nas estradas. Conduz até um para aceitar um contrato aleatório:

| Contrato | Objetivo | Recompensa |
| --- | --- | --- |
| Entrega | Recolhe o pacote (A) e leva-o ao ponto B em 100 segundos | $600 |
| Alvo | Destrói o carro roxo da gangue rival, a tiro ou a abalroá-lo, em 70 segundos | $800 |
| Emboscada | Sobrevive 25 segundos a 4 carros da polícia à tua volta (começas com 3 estrelas) | $500 |
| Zona quente | Sai do perímetro vermelho tracejado à tua volta em 25 segundos, com a polícia em cima | $550 |
| Carga espalhada | Uma explosão espalha 8 caixas de dinheiro: apanha 6 em 35 segundos | $75 por caixa e $250 de bónus |
| Camião-forte | Persegue e destrói um camião blindado escoltado por 2 carros da polícia, a tiro ou a abalroar. Em 80 segundos. | Seis malas de dinheiro caem na estrada |
| VIP | Vai ao ponto V e pára 2 segundos junto dele. Depois leva-o a um esconderijo, sem deixares o carro ficar com menos de 30% de vida. | $700 |

A seta néon à volta do carro passa a apontar para o objetivo (roxa). O dinheiro dos contratos também tem de ser lavado num esconderijo.

## Perseguição

| Estrelas | Polícia |
| --- | --- |
| 1 a 3 | Mais carros e mais rápidos. A partir das 3, alguns tentam intercetar-te à frente. |
| 4 | **Bloqueios da SWAT**: carrinhas paradas a bloquear a estrada à tua frente. Derrapa à volta, muda de rua ou corta pelos parques. Aparecem também **intercetores** roxos, 25% mais rápidos. |
| 5 | **Helicóptero** com holofote que te segue por cima dos prédios. Se ficares 3 segundos dentro da luz, a polícia ganha um impulso de velocidade durante 6 segundos. Podes abatê-lo a tiro. Aparecem **unidades SWAT** em pares, mais lentas mas muito resistentes (5 acertos em vez de 3) e que batem com mais força. |

## Risco e recompensa

- **Raspões:** passar a menos de 38 pixels de outro carro (civil ou da polícia) a mais de 320 px/s, sem lhe tocar, dá **+$25** e mantém o combo ativo.
- **Retoque Rápido:** há 3 oficinas na cidade, marcadas a rosa no chão e no mapa. Pára lá dentro (devagar) para pagar **$150** do dinheiro da corrida: o carro é reparado por completo, muda de cor até ao fim da corrida e perdes **2 estrelas** de procurado. Cada oficina só volta a funcionar ao fim de 20 segundos.
- **Tapetes de espinhos:** a partir das 3 estrelas, a polícia coloca faixas de espigões numa metade da estrada. Passar por cima fura-te os pneus: a aderência desce para metade durante 6 segundos, com faíscas nas rodas. Dá para os desviar usando a outra metade da via.
- **Mar:** o oceano já não é uma parede para ti nem para a polícia. Se entrares no mar, o carro **afunda-se** ao fim de pouco mais de 1 segundo e ficas a pé com a vida a 25 no máximo, a nadar devagar até à areia (nadar muito tempo faz perder vida). Os carros da polícia que te seguirem para a água também afundam.

## Modos e progressão

- **Fuga Extrema** (botão no menu): a polícia é mais numerosa e 15% mais rápida, cada mala sobe mais o nível de procurado, mas o dinheiro guardado no banco vale **1,5 vezes**.
- **Melhores corridas:** a Carreira guarda as 5 melhores (dinheiro guardado, tempo e contratos).
- **Exportar e importar o save:** na Carreira, o botão *Exportar save* gera um texto em Base64 (copiado para a área de transferência, se o navegador deixar) que podes guardar, e *Importar save* repõe-no noutro navegador ou computador.
- **Repor progresso:** apaga tudo, mas pede uma segunda confirmação.
- Um save antigo ou danificado é corrigido automaticamente ao abrir o jogo.

## Medalhas

Na **Carreira** há medalhas que desbloqueiam pinturas exclusivas, que passam a aparecer na loja (com contorno roxo):

| Medalha | Como se ganha | Pintura |
| --- | --- | --- |
| Intocável | Lavar $2000 numa corrida sem sofrer qualquer dano | Ouro Cromado |
| Caçador de Ases | Abater 3 helicópteros | Névoa Tóxica |
| Ladrão de Carros | Roubar 10 carros | Vermelho Sangue |
| Mestre dos Contratos | Concluir 10 contratos | Azul Gelo |
| Fantasma | Escapar de 4 ou mais estrelas com o modo furtivo ligado (o nível chega a zero) | Prata Fantasma |
| Rei do Drift | Acumular 10 segundos de derrapagem longa numa corrida | Magenta Neon |
| Milionário Neon | Ter $10000 no banco | Platina |

## Técnica de condução

- **Modo furtivo (`L`):** apaga os faróis e o motor fica discreto (-25% de velocidade). Se não houver polícia a menos de 600 pixels nem helicóptero, o nível de procurado desce 2,5 vezes mais depressa, e 4 vezes mais à noite ou à chuva.
- **Turbo de derrapagem:** manter o travão de mão (`Espaço`) a mais de 150 px/s durante mais de 1 segundo, sem bater, recarrega o nitro (até 2 segundos) quando soltas.
- **Estacionar:** podes sair de qualquer carro quando quase parado. Se estiver destruído (menos de 30 de vida), fica um destroço. Caso contrário fica estacionado, e voltas a ele com `F` com a mesma vida.

## Eventos na cidade

De vez em quando acontece um evento temporário, que aparece no canto do ecrã:

- **Hora de ponta:** 10 carros civis a mais nas estradas durante 40 segundos.
- **Apagão néon:** a cidade fica às escuras e os néons brilham mais durante 35 segundos, com um pulsar lento e uma breve quebra de luz de vez em quando. Se o sistema pedir menos movimento (`prefers-reduced-motion`), a luz fica estática.
- **Carga extra:** seis malas de $250 numa zona marcada com um círculo tracejado (45 segundos).

## Itens e rampas

- **Rampas néon** nas avenidas: passa por cima a mais de uma certa velocidade para saltar. No ar não colides com carros, e a aterragem dá **$250** (cada rampa só dá o bónus uma vez a cada 25 segundos).
- **Chave inglesa** (verde, `+`): recupera 35 de vida e apaga o fumo do motor.
- **Estrela de suborno** (rosa, `★`): baixa 1 estrela do nível de procurado.
- **Garrafa de nitro** (ciano, `N`): dá 3 segundos de carga, até 6. Carrega em `Shift` enquanto aceleras para um impulso de velocidade, com chamas ciano no escape.

## A cidade

- **Prédios em 2.5D:** os telhados deslocam-se com a posição da câmara, o que dá sensação de altura.
- **Praia e oceano:** o lado direito do mapa é uma praia com guarda-sóis, junto a um oceano azul néon.
- **Trânsito civil:** carros lentos circulam pelas estradas e servem de obstáculo, sobretudo nas perseguições.
- **Polícia mais esperta:** a partir das 3 estrelas, alguns carros tentam intercetar-te à frente em vez de te seguirem por trás.
- **Peões** (e alguns polícias a pé) nos passeios e na praia, que fogem a correr quando passas perto.
- **Faróis** com cones de luz à frente do carro e luzes de travão vermelhas atrás, que acendem com `S` ou `Espaço`.
- **Dia e noite:** um ciclo completo dura 3 minutos. À noite o mapa escurece e os faróis e os néons dos prédios destacam-se. A hora aparece no canto do ecrã.
- **Telhados:** os prédios mais altos têm helipontos, unidades de ar condicionado ou letreiros néon (`NEON`, `CLUB`, `HOTEL`, `BAR`, `24H`), que se veem melhor com a paralaxe.
- **Veículos com aspeto próprio:** a mota é estreita e o camião-forte é comprido, para se distinguirem na estrada.
- **Semáforos** nos cruzamentos, que alternam de 8 em 8 segundos. Se passares um sinal vermelho a alta velocidade perto de uma patrulha (os carros azuis a circular), ganhas 1 estrela de procurado.
- **Chuva:** de vez em quando chove, e a aderência dos pneus baixa bastante.
- **Menu animado:** a cidade passa em câmara lenta, à noite e com chuva, por trás do menu inicial.
- **Micro-pausa de impacto** de 50 milissegundos quando um helicóptero cai ou destróis o camião ou o alvo rival.
- **Indicadores à volta do carro:** um anel tracejado no modo furtivo e um anel que se enche quando carregas o turbo de derrapagem.
- **Aviso no topo do ecrã** quando mudas de rádio, de arma ou ligas o modo furtivo.
- **Efeitos:** o travão de mão deixa marcas de pneus no asfalto e fumo, e os choques geram faíscas amarelas.

## Telemóvel e tablet

Em ecrãs tácteis aparecem botões no ecrã (setas, derrapar, nitro, fogo, `F`, `Q`, `L`, pausa, mapa e rádio). O tiro vai na direção para onde o carro aponta.

## Som e música

Todo o áudio é sintetizado no próprio navegador (Web Audio), sem ficheiros de som: motor, sirene da polícia, dinheiro, choques e três estações de rádio sintetizadas, que podes alternar com `R`: **Synthwave Noturno** (108 BPM), **Miami Bass** (125 BPM) e **Cyber Noir** (90 BPM, mais lenta e sombria). O nome da estação aparece no canto do ecrã. Há também som de derrapagem, chuva ambiente e uns bips nos últimos 5 segundos de um contrato. Os navegadores só permitem som depois de carregares numa tecla ou num botão. Podes desligar a música e os efeitos no menu.

## Executar

É um único ficheiro, sem instalação. Descarrega o `index.html` e abre-o no navegador.

Para jogar online, ativa o GitHub Pages: no repositório, **Settings → Pages**, em **Branch** escolhe `main` e a pasta `/ (root)`, e clica em **Save**. O jogo fica disponível em `https://RafaelM200.github.io/GTA_6/`.

## Como foi feito

HTML, CSS e JavaScript simples, desenhado num `<canvas>`, sem bibliotecas nem imagens. A cidade é uma grelha de quarteirões com prédios sólidos e alguns parques, e a condução tem aderência com derrapagem.
