# Sistema de Gestão de Consultas Hospitalares

**Unidade curricular:** Programação Funcional  
**Linguagem:** Haskell  
**Elementos do grupo:** Duarte Braga, Rui Teixeira e Tomás Teixeira

## O projeto

Aplicação de terminal para gerir pacientes, médicos e consultas hospitalares. O programa combina funções puras para as regras do domínio com entrada/saída em ficheiros e interação através de um menu. Os ficheiros incluídos contêm dados de exemplo para demonstração.

## Desenvolvimento por fases

### Fase 1 — Modelação e núcleo funcional

Foram definidos os tipos `Paciente`, `Medico`, `Consulta` e `EstadoConsulta`, bem como as relações entre pacientes, médicos e consultas. O módulo `Domain.hs` inclui operações puras para procurar e registar entidades, listar e contar consultas e identificar pacientes sem consultas. Algumas destas operações usam recursão e pattern matching.

### Fase 2 — Lógica funcional e transformação de dados

O núcleo foi alargado com filtros e operações sobre coleções, incluindo `filter`, `map`, `foldl` e `foldr`. A procura de registos usa `Maybe`, e o registo de pacientes e médicos usa `Either` para comunicar duplicados. `Parsing.hs` converte linhas de texto em valores do domínio e disponibiliza funções de formatação para persistir os dados.

### Fase 3 — Aplicação integrada, ficheiros e testes

`Main.hs` carrega os dados no arranque, apresenta um menu interativo, mantém os dados em memória durante a execução e grava alterações nos ficheiros de origem. A opção 8 cria ou substitui `estatisticas.txt` com o total de pacientes, médicos e consultas, a distribuição das consultas por estado e o número de pacientes sem consultas. A lógica que calcula o relatório é uma função pura em `Domain.hs`; a escrita do ficheiro fica na camada de IO.

## Funcionalidades do menu

1. Procurar paciente pelo número de utente e registar se não existir.
2. Listar consultas de um paciente.
3. Contar consultas de um paciente.
4. Listar pacientes sem consultas.
5. Listar médicos disponíveis numa data e hora.
6. Filtrar consultas por especialidade.
7. Procurar médico pelo ID e registar se não existir.
8. Exportar estatísticas para `estatisticas.txt`.
0. Guardar os dados e sair.

## Estrutura do projeto

```text
Trabalho_PF-main/
├── README.md
├── README.txt
├── Main.hs
├── Model.hs
├── Domain.hs
├── Parsing.hs
├── Consultas.hs
├── pacientes.txt
├── medicos.txt
├── consultas.txt
└── test/
    └── Testes.hs
```

- `Model.hs` define os tipos de dados e os conjuntos de exemplo.
- `Domain.hs` contém as funções puras de pesquisa, registo, filtragem, disponibilidade e estatísticas.
- `Parsing.hs` lê e formata os registos guardados em texto e contém validações simples de data e hora.
- `Main.hs` implementa o menu, carrega os dados e coordena as leituras e escritas de ficheiros.
- `Consultas.hs` contém funções de consulta que também aparecem em `Domain.hs`; é um módulo legado e não é usado por `Main.hs`.
- `test/Testes.hs` executa testes das funções do domínio e do parsing.
- `pacientes.txt`, `medicos.txt` e `consultas.txt` são os ficheiros de dados carregados pela aplicação. `estatisticas.txt` é gerado pela opção 8.

## Compilação e execução

É necessário instalar o compilador GHC. Execute os comandos a partir da pasta do projeto, porque os caminhos dos ficheiros de dados são relativos à pasta atual.

```bash
ghc -i. Main.hs -o gestao-consultas
./gestao-consultas
```

No Windows, pode compilar com `ghc -i. Main.hs -o gestao-consultas.exe` e executar `./gestao-consultas.exe` no PowerShell.

## Executar os testes

A partir da pasta do projeto:

```bash
ghc -i. test/Testes.hs -o testes
./testes
```

O programa de testes apresenta o resultado de cada caso e termina com um resumo. Os testes cobrem registos duplicados, pesquisas, contagens, disponibilidade de médicos, filtros, validações básicas, parsing e geração do relatório estatístico.

## Formato dos ficheiros de dados

Cada registo ocupa uma linha e os campos são separados por espaços:

- `pacientes.txt`: `<numeroUtente> <nome...> <idade> <contacto>`
- `medicos.txt`: `<idMedico> <nome...> <especialidade>`
- `consultas.txt`: `<idConsulta> <AAAA-MM-DD> <HH:MM> <numeroUtente> <idMedico> <estado>`

Os estados aceites são `Marcada`, `Realizada` e `Cancelada`. Por exemplo:

```text
101 2026-11-05 09:00 157078146 1 Marcada
```

## Limitações a rever

- O parsing de algumas linhas malformadas pode falhar com uma exceção antes de devolver o erro esperado, porque há acessos a posições da lista sem verificar primeiro o número de campos.
- A validação de data verifica o formato e intervalos simples, mas não confirma se o dia existe no mês (por exemplo, pode aceitar 31 de fevereiro). Além disso, `parseConsulta` não aplica as validações de data e hora ao carregar consultas dos ficheiros.
- Se um ficheiro não puder ser lido/interpretado, o programa usa os dados de exemplo como fallback. Uma operação posterior de gravação pode substituir o ficheiro problemático por esses dados.
- `Consultas.hs` e `Domain.hs` têm funções sobrepostas, o que pode causar confusão sobre qual módulo é a fonte oficial.

Estes pontos não impedem a utilização dos dados de exemplo fornecidos, mas devem ser corrigidos ou considerados antes da entrega final.
