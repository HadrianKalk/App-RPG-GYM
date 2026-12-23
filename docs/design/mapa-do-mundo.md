# O mapa do mundo — proposta

> **Status: em discussão com o usuário** (2026-12-23). Nada daqui está no jogo.
> Continuação de `mundo-do-jogador.md`. Decisões abertas na seção 6.

![Rascunho do mapa](mapa-do-mundo-rascunho.png)

O desenho é um rascunho para conversar (`tool/art/map_sketch.py`), não a arte
final.

## 1. O problema
As seis regiões existem no motor (`WorldRegion`), mas não têm posição, vizinhos,
estradas nem distância. A IA pode levar o herói de uma ponta à outra em qualquer
cena, e "ir para algum lugar" não custa nada.

## 2. A forma do mundo
- **No centro, o Altar dos Soberanos:** a montanha da primeira Fornalha, apagada.
  É vista de todas as regiões. O coração do mundo está frio, e a vida se espreme
  em volta.
- **Ao sul, o Portão de Obsidiana,** na muralha que segura a Noite. É onde a
  campanha começa.
- **A leste, o lado da Coroa:** Portão, Ponte de Escória e Santuário das Runas,
  ligados por uma estrada vigiada. É por ela que sobem as carroças lacradas.
- **A oeste, o lado escondido:** Acampamento dos Cinzentos e Cripta Submersa,
  ligados por trilhas que a Coroa não conhece.
- **O rio de metal frio** desce da montanha e passa sob a Ponte.
- **Nas bordas, a Noite.** Regiões novas entram por ali, sem refazer o mapa.

## 3. As 18 Fornalhas
Cada Flagelo guardava uma Fornalha: 18 no total, três por região. A do Altar é a
primeira, a mãe das outras, e não conta entre elas. Só **três** ainda ardem, todas
na estrada da Coroa. As carroças lacradas passam pelas três.

Hoje o motor espalha os chefes pelas regiões na ordem da lista. Proposta com
sentido (três por região):

| Região | Flagelos |
|---|---|
| Portão de Obsidiana | Ferrhold (muralha), Brannoc (juramento), Morgrave (ferrugem) |
| Acampamento dos Cinzentos | Ossoryn (cinzas), Dubhan (dúvidas), Velkor (desespero) |
| Cripta Submersa | Vel'Morrow (névoa), Solenne (sombras), Zyrrha (enxame) |
| Ponte de Escória | Lúdrigo (apostas), Grothmaw (gula), Gorhul (ganchos) |
| Santuário das Runas | Envyra (rostos), Kaelith (insônia), Hrimvald (inverno) |
| Altar dos Soberanos | Valdrak (ego), Thargûn (montanha), Rhazz (rancor) |

## 4. Caminhos
| Trecho | Tipo | Cenas |
|---|---|---|
| Portão ↔ Ponte | Estrada da Coroa: patrulha, pedágio | 1 |
| Ponte ↔ Santuário | Estrada da Coroa: carroças lacradas | 2 |
| Portão ↔ Acampamento | Trilha escondida: alguém precisa mostrar | 1 |
| Acampamento ↔ Cripta | Trilha escondida: pântano | 2 |
| Santuário ↔ Altar | Escadaria fechada pela Coroa | 3 |
| Cripta ↔ Altar | Túnel alagado, guardado pela Vigília | 3 |

Há dois jeitos de chegar ao Altar, um por cada lado. O caminho escolhido diz de
quem o herói ficou perto.

## 5. Como a viagem funcionaria
- Só dá para ir a uma região vizinha. O motor sabe o trecho; a IA narra.
- Durante o trecho o herói está **na estrada**, não na região. É onde cabem
  emboscadas, perseguição, tempestade e encontros (os imprevistos da etapa 4).
- O mapa começa coberto pela Noite. Uma região aparece quando alguém fala dela ou
  quando o herói chega.
- Trechos, posições e tipos ficam num catálogo do motor, como dados.

## 6. Decisões abertas
| # | Pergunta | Recomendação |
|---|---|---|
| 1 | A forma do mundo está boa? | Sim, com o Altar no centro |
| 2 | Viajar custa cenas ou é livre? | Custa de 1 a 3 cenas |
| 3 | O mapa começa coberto? | Sim, e se revela aos poucos |
| 4 | O que acontece com a Fornalha quando o Flagelo dela cai? | O jogador escolhe: acender com a própria Brasa, deixar apagada ou entregar a uma facção |
