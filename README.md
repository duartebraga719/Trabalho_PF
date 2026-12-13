# Sistema de Gestão de Consultas Hospitalares

**Unidade curricular:** Programação Funcional  
**Linguagem:** Haskell  
**Elementos do grupo:** Duarte Braga, Rui Teixeira e Tomás Teixeira

## Objetivo

Aplicação de terminal para organizar pacientes, médicos e consultas hospitalares. Carrega os registos a partir de ficheiros de texto, permite pesquisar e consultar informação através de um menu e grava as alterações aos dados. O projeto demonstra modelação de domínio, funções puras, recursão, funções de ordem superior, tratamento explícito de erros e entrada/saída em Haskell.

O relatório final do projeto está em [`docs/relatorio.pdf`](docs/relatorio.pdf).

## Funcionalidades

1. Procurar paciente pelo número de utente e registar um novo quando não existe.
2. Listar as consultas de um paciente.
3. Contar as consultas de um paciente.
4. Identificar pacientes sem consultas.
5. Listar médicos disponíveis numa data e hora.
6. Filtrar consultas pela especialidade do médico.
7. Procurar médico pelo ID e registar um novo quando não existe.
8. Gerar estatísticas sobre pacientes, médicos e consultas.
0. Guardar os dados e sair.

## Estrutura do projeto

```text
Trabalho_PF/
├── README.md
├── README.txt
├── app/
│   └── Main.hs
├── src/
│   ├── Domain.hs
│   ├── Model.hs
│   └── Parsing.hs
├── test/
│   └── Testes.hs
├── pacientes.txt
├── medicos.txt
├── consultas.txt
├── estatisticas.txt
└── docs/
    └── relatorio.pdf
```

- `app/Main.hs` implementa o menu e coordena a interação com o utilizador e a leitura e escrita dos ficheiros.
- `src/Model.hs` define os tipos do domínio e os dados de exemplo.
- `src/Domain.hs` contém as operações de pesquisa, registo, filtragem, disponibilidade e cálculo de estatísticas.
- `src/Parsing.hs` interpreta e formata os registos de texto e valida formatos básicos de data e hora.
- `test/Testes.hs` testa funções do domínio e do parsing.
- `pacientes.txt`, `medicos.txt` e `consultas.txt` são os ficheiros de dados usados pela aplicação. A opção de estatísticas cria ou substitui `estatisticas.txt`.
- `docs/relatorio.pdf` contém o relatório final do projeto.

## Compilar e executar

É necessário ter o compilador GHC instalado. Execute estes comandos a partir da pasta principal do repositório, pois a aplicação procura os ficheiros de dados relativamente à pasta atual:

```bash
mkdir -p build/app
ghc -isrc -outputdir build/app app/Main.hs -o build/gestao-consultas
./build/gestao-consultas
```

## Executar os testes

A partir da mesma pasta principal:

```bash
mkdir -p build/test
ghc -isrc -outputdir build/test test/Testes.hs -o build/testes
./build/testes
```

A suite verifica, entre outros casos, o registo e a pesquisa de pacientes, a contagem de consultas, a disponibilidade de médicos, os filtros, a validação e o parsing dos dados e o cálculo das estatísticas. O programa apresenta os resultados e um resumo no terminal.

## Formato dos ficheiros de dados

Cada registo ocupa uma linha; os campos são separados por espaços, com `|` a delimitar o nome e a especialidade dos médicos:

- `pacientes.txt`: `<numeroUtente> <nome...> <idade> <contacto>`
- `medicos.txt`: `<idMedico> <nome do médico> | <especialidade>`; o separador `|` permite especialidades com espaços, como `Medicina Interna`. Linhas antigas sem `|` continuam a ser aceites para especialidades de uma palavra.
- `consultas.txt`: `<idConsulta> <AAAA-MM-DD> <HH:MM> <numeroUtente> <idMedico> <estado>`

Os estados de consulta são `Marcada`, `Realizada` e `Cancelada`. Exemplo de linha de consulta:

```text
101 2026-11-05 09:00 157078146 1 Marcada
```
