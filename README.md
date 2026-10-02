# Mini-Transformer em RISC-V

Projetos desenvolvidos no âmbito da unidade curricular de **Introdução à Arquitetura de Computadores** do Instituto Superior Técnico, no ano letivo 2025/2026. O trabalho explora operações sobre vetores, a construção de um Mini-Transformer em Assembly RISC-V e a implementação de circuitos digitais no Logisim.

## Projetos

### Projeto 1 — Operações sobre vetores

Implementação, em Assembly RISC-V, de três operações reutilizadas no projeto seguinte:

- `select`: valida um índice e seleciona um elemento de um vetor;
- `argmax`: devolve o índice do maior elemento, escolhendo o menor índice em caso de empate;
- `dot`: calcula o produto interno de dois vetores e deteta situações de overflow.

Os programas e exemplos de teste estão em `proj1/P1_skeleton_v1.1/`.

### Projeto 2 — Mini-Transformer

Pipeline em Assembly RISC-V que prevê o próximo token de uma sequência. O programa lê o vocabulário, os embeddings, a entrada e as matrizes de pesos; converte os tokens em embeddings; calcula as matrizes Q, K e V; avalia os scores de atenção; seleciona o vetor relevante e compara-o com os embeddings do vocabulário para escolher uma previsão.

O código e os ficheiros de dados estão em `proj2/P2_skeleton/`. A previsão é apresentada na saída do simulador.

### Projeto 3 — Circuitos digitais

Circuitos desenvolvidos no Logisim Evolution, acompanhados por ficheiros de apoio, em `proj3/`. O projeto aborda a implementação em hardware de operações relacionadas com o Mini-Transformer.

## Estrutura

```text
proj1/P1_skeleton_v1.1/  Operações select, argmax e dot
proj2/P2_skeleton/      Mini-Transformer e ficheiros de entrada
proj3/                  Circuitos Logisim e ficheiros de apoio
```

## Como executar

### Assembly RISC-V

Use o simulador **Ripes** com suporte para RISC-V de 32 bits e extensão M. Abra cada ficheiro `.s` do Projeto 1 individualmente. Para o Projeto 2, abra `proj2/P2_skeleton/p2.s` e execute o programa com essa pasta como diretório de trabalho, para que os ficheiros `.txt` sejam encontrados.

O Projeto 2 depende de `vocab.txt`, `embeddings.txt`, `input.txt`, `W_Q.txt`, `W_K.txt` e `W_V.txt`. Os formatos da entrada e dos ficheiros de dados devem ser mantidos de acordo com os exemplos incluídos.

### Logisim

Abra os ficheiros de circuito da pasta `proj3/` com **Logisim Evolution**. O ficheiro `p.circ` foi criado com a versão 4.1.0.

## Tecnologias

- Assembly RISC-V (32 bits, extensão M)
- Ripes
- Logisim Evolution

## Nota

Este repositório reúne os ficheiros dos projetos académicos e os respetivos materiais de teste. Os enunciados completos e os ficheiros de dados originais são disponibilizados pela unidade curricular.