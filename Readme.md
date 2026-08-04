# Crucível de Cinza (*Crucible of Ash*)



> *"Toda criação cobra a alma; todo metal carrega um pecado."*
> 

---

## 📜 Visão Geral do Projeto (High Concept)

**Crucível de Cinza** é um Action RPG de exploração hardcore e Metroidvania 2.5D sombrio (Dark Fantasy), desenvolvido na **Godot Engine 4**. O mundo permanece imóvel há quatro séculos sob um sol rachado em cruz e uma Inquisição que não queima corpos, mas apaga nomes e apedreja sombras.

O jogador assume o papel de **Vaelen**, um artífice sem rosto que não possui reflexo em espelhos e é capaz de ouvir os gritos do metal. Utilizando a Primeira Forja — um organismo cósmico vivo e consciente —, ele cria e evolui **Relíquias Vivas**: armas com ego próprio que podem mentir, discutir e manipular o destino do portador.

* **Hook Visual:** O Sol Rachado em Cruz por uma Bigorna Esquelética, a Cicatriz de Metal em Brasa no Pescoço e a ausência absoluta de reflexo do protagonista.


* **A Grande Pergunta Central:** O que pulsa no coração da Primeira Forja — uma dádiva esquecida da civilização primordial ou o estômago vivo da divindade que decidiu estilhaçar o sol?



---

## ⚙️ Pilares de Gameplay e Mecânicas

* **Relíquias Vivas (O Arsenal com Ego):** As armas possuem memória própria, níveis de fidelidade ocultos e reagem às escolhas do jogador, podendo inclusive mentir ou recusar golpes críticos se a confiança ruir.


* **A Trifecta do Sacrifício:** Evoluir ou forjar equipamentos exige sacrifícios permanentes divididos em três caminhos:


* *Caminho da Memória:* Sacrifica o passado e rostos do protagonista em troca de precisão e contra-ataques psíquicos.


* *Caminho da Carne:* Sacrifica a integridade física por dano bruto e vampirismo de sangue.


* *Caminho do Tempo (Lifespan):* Consome o fôlego vital e acelera a ferrugem interna para liberar projéteis de energia cósmica.




* **Fadiga de Ferro (Stamina Dinâmica):** O acúmulo de escória magnética nas juntas de Vaelen torna-o mais lento, criando uma escolha constante entre limpar o ferro (expondo-se ao perigo) ou manter a ferrugem para causar mais dano de impacto.


* **Combate Metódico (*Commitment Combat*):** Baseado em peso, janelas rígidas de recuperação, ausência de cancelamento de animação e o rigoroso **Edge Parry** (aparagem com o gume no frame exato).



---

## 🗺️ O Mundo e a Cosmologia

* **A Física da Ruína:** A matéria desfaz-se em ferrugem densa, escória magnética e sal cristalizado, aumentando o peso físico das ruínas antigas.


* As Quatro Regiões Principais:


1. **Vespera:** A metrópole afundada sobre o esqueleto de um titã aquático, sob chuvas ácidas perpétuas.


2. **A Floresta dos Suspiros Petrificados:** Ecossistema macabro com árvores fossilizadas formadas por corpos de hereges.


3. **O Deserto de Ferro Negro:** Um mar infinito de areia metálica e tempestades magnéticas.


4. **Karn-Dahl (A Montanha Viva):** O pico mais alto, cujo interior pulsa como um coração de metal e sangue, berço da Primeira Forja.




* **Facções Principais:** A implacável *Santa Sé do Sol Cego* (Inquisição), o herético *Culto da Ferrugem*, os *Arquivistas Desmembrados*, os *Raspadores de Escória* e a decadente *Aristocracia de Vespera*.



---

## 📖 A Campanha Principal (Os 8 Atos)

A narrativa é estruturada em oito atos progressivos que desvendam a culpa de Vaelen como o Arquiteto original da Primeira Civilização:

* **Ato I:** O Despertar na Forja Sombria nas minas da Inquisição.


* **Ato II:** Vespera, a Metrópole Afundada.


* **Ato III:** A Floresta dos Suspiros Petrificados e o encontro com a Sacerdotisa Muda (Sorren).


* **Ato IV:** O Deserto de Ferro Negro.


* **Ato V:** Karn-Dahl — A Subida da Montanha Viva.


* **Ato VI:** A Catedral do Sol Cego e o confronto com o Alto Inquisidor Malakor.


* **Ato VII:** As Criptas da Primeira Civilização e a revelação do ego de Mestre Kael.


* **Ato VIII:** O Altar do Eclipse de Ferro e o confronto final contra a Entidade de Mil Vozes, culminando nos desfechos (*Final da Ferrugem*, *Final do Rosto* ou *Final do Martelo*).



---

## 🛠️ Arquitetura Técnica (Godot 4)

* **Motor:** Godot Engine 4 (utilizando C# e GDScript).


* **Estrutura Modular:** Organização baseada em nós e componentes passivos desacoplados (como o *DodgeComponent* e futuros componentes de fadiga e stamina) para isolar física, input e estados.


* **Performance:** Projetado para garantir 60 FPS estáveis (com compatibilidade total otimizada para o Steam Deck), utilizando *streaming* de cenas baseada em grades interconectadas e *Object Pooling* para evitar picos de memória.