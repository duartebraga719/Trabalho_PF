# Sistema de Gestão de Consultas Médicas

## Descrição inicial

Este projeto foi desenvolvido no âmbito da unidade curricular de Programação Funcional, utilizando a linguagem Haskell. O objetivo do sistema é gerir pacientes e consultas médicas através de uma abordagem funcional baseada em tipos algébricos, recursão e funções puras. Ao longo das fases do projeto foram implementadas as estruturas de dados principais e funcionalidades para a gestão de pacientes, médicos e consultas.

## Funcionalidades implementadas

### Gestão de pacientes

- Registar novos pacientes.
- Pesquisar pacientes pelo nome.
- Procurar pacientes através do número de utente.

### Gestão de consultas

- Consultar todas as consultas de um paciente.
- Contar o número de consultas associadas a um paciente.
- Identificar pacientes sem consultas registadas.
- Consultar todas as consultas de um médico.
- Contar o número de consultas associadas a um médico.
- Filtrar consultas por especialidade médica.

### Gestão de médicos

- Procurar médicos pelo identificador.
- Registar médicos, validando se o ID já existe.
- Pesquisar médicos por especialidade.
- Verificar a disponibilidade de médicos num determinado dia e hora, ignorando consultas canceladas.
- Listar médicos disponíveis para um dia e hora.

### Persistência, parsing e estatísticas

- Carregar dados de `pacientes.txt`, `medicos.txt` e `consultas.txt`, usando os dados de exemplo se o parsing falhar.
- Guardar ou atualizar os ficheiros de dados após operações relevantes e ao sair do programa.
- Interpretar e formatar os registos de pacientes, médicos e consultas. O parsing de médicos suporta especialidades compostas separadas por `|` e mantém compatibilidade com o formato legado de especialidade simples.
- Validar datas no formato `AAAA-MM-DD` e horas no formato `HH:MM`.
- Gerar e exportar um relatório de estatísticas para `estatisticas.txt`.
- Executar uma suíte de 21 testes automatizados em `test/Testes.hs`.

## Estrutura do projeto

```text
Trabalho_PF/
├── README.md
├── app/
│   └── Main.hs
├── src/
│   ├── Domain.hs
│   ├── Model.hs
│   └── Parsing.hs
├── test/
│   └── Testes.hs
├── data/
│   ├── pacientes.txt
│   ├── medicos.txt
│   ├── consultas.txt
│   └── estatisticas.txt
└── docs/
    └── relatorio.pdf
```

### `src/Model.hs`

Contém os tipos que representam o domínio da aplicação: `EstadoConsulta`, `Paciente`, `Medico` e `Consulta`. Inclui também os dados de exemplo usados nos testes.

### `src/Domain.hs`

Contém a lógica principal do projeto, incluindo as funções `registarPaciente`, `pesquisarPacienteNome`, `procurarPacienteNUt`, `consultasDoPaciente`, `contarConsultasPaciente` e `pacientesSemConsultas`.

As funções de gestão de médicos e consultas incluem `procurarMedicoId`, `registarMedico`, `pesquisarMedicoEspecialidade`, `consultasDoMedico`, `contarConsultasMedico`, `filtrarConsultasPorEspecialidade`, `medicoOcupadoEm` e `medicosDisponiveis`. A função `gerarRelatorioEstatisticas` calcula o relatório de estatísticas.

### `src/Parsing.hs`

Contém funções puras para ler, validar e formatar dados em texto:

- Pacientes: `parsePaciente`, `parsePacientes` e `formatarPacientes`.
- Médicos: `parseMedico`, `parseMedicos` e `formatarMedicos`.
- Consultas: `parseConsulta`, `parseEstado`, `parseConsultas` e `formatarConsultas`.
- Validação de datas e horas: `validarData` e `validarHora`.

### `app/Main.hs`

Contém a interface interativa em `IO`, com um menu que permite:

1. Procurar um paciente pelo número de utente ou registar um novo.
2. Listar as consultas de um paciente.
3. Contar as consultas de um paciente.
4. Listar pacientes sem consultas.
5. Listar médicos disponíveis por dia e hora.
6. Filtrar consultas por especialidade.
7. Procurar um médico pelo ID ou registar um novo.
8. Exportar estatísticas para `estatisticas.txt`.
0. Sair, guardando os dados.

Inclui ainda funções auxiliares de `IO`, como `lerInt`, `carregarFicheiro`, `guardarTudo`, `guardarNovoPaciente`, `menuLoop` e `escolherOpcao`.

### `test/Testes.hs`

Contém testes automatizados com `assertEqual`, `assertBool` e `main`, que validam operações de domínio, parsing, validação de datas e horas, formatação e geração de estatísticas.

## Trabalho desenvolvido por fases

### Fase 1

- Modelação do domínio do problema.
- Definição dos tipos de dados principais.
- Implementação das primeiras operações funcionais.
- Utilização de recursão para processar listas.
- Criação de dados de demonstração.

### Fase 2

- Inclusão da entidade `Medico` e do tipo `IdMedico`; adição do campo `idMedicoConsulta` a `Consulta` e dos dados `medicosExemplo`, com atualização de `consultasExemplo`.
- Implementação de funções de ordem superior e processamento de listas em `src/Domain.hs`, incluindo `foldr`, `foldl`, `filter`, `map`, `any` e `elem`.
- Criação de `app/Main.hs` com um menu interativo em `IO`.

### Fase 3

- Criação de `src/Parsing.hs`, com parsers, formatadores e validadores de datas (`validarData`) e horas (`validarHora`), incluindo suporte para especialidades médicas compostas e para o formato legado.
- Implementação da persistência em ficheiros no menu, com carregamento de dados e fallback para os exemplos quando o parsing falha.
- Adição de `gerarRelatorioEstatisticas` em `src/Domain.hs` e da opção de exportação para `estatisticas.txt` em `app/Main.hs`.
- Atualização do registo interativo de pacientes e adição do registo e procura de médicos, com validação de entradas, IDs e idades não negativas.
- Criação de `test/Testes.hs` com 21 testes automatizados.

## Compilação e execução

É necessário ter o GHC instalado. Execute os comandos a partir da pasta principal do repositório.

Para carregar os módulos de domínio no GHCi:

```text
ghci -isrc
Prelude> :load src/Model.hs src/Domain.hs src/Parsing.hs
Prelude> :module + Model Domain Parsing
```

Para carregar e executar o menu interativo:

```text
ghci -isrc app/Main.hs
*Main> main
```

Para executar a suíte de testes:

```text
ghci -isrc test/Testes.hs
*Main> main
```

Os testes apresentam os resultados no terminal e um resumo do número de testes que passaram.

## Exemplos de utilização

Os exemplos seguintes podem ser executados no GHCi depois de carregar os módulos de domínio:

```haskell
-- Procurar um paciente pelo número de utente
procurarPacienteNUt "157078146" pacientesExemplo

-- Pesquisar um paciente pelo nome
pesquisarPacienteNome "Ana Martins" pacientesExemplo

-- Consultar e contar as consultas de um paciente
consultasDoPaciente "157078146" consultasExemplo
contarConsultasPaciente "157078146" consultasExemplo

-- Listar pacientes sem consultas
pacientesSemConsultas pacientesExemplo consultasExemplo

-- Procurar e registar um médico
procurarMedicoId 1 medicosExemplo
registarMedico (Medico 4 "Dr. Pedro Alves" "Pediatria") medicosExemplo

-- Pesquisar médicos e consultas por especialidade
pesquisarMedicoEspecialidade "Cardiologia" medicosExemplo
filtrarConsultasPorEspecialidade "Cardiologia" medicosExemplo consultasExemplo

-- Consultar e contar as consultas de um médico
consultasDoMedico "1" consultasExemplo
contarConsultasMedico "1" consultasExemplo

-- Verificar disponibilidade de um médico
medicoOcupadoEm "1" "2026-11-05" "09:00" consultasExemplo
medicosDisponiveis "2026-11-05" "09:00" medicosExemplo consultasExemplo

-- Gerar estatísticas em memória
putStrLn (gerarRelatorioEstatisticas pacientesExemplo medicosExemplo consultasExemplo)

-- Testar parsing e validação
validarData "2026-11-05"
validarHora "09:30"
parseMedico "4 Dra. Ana Costa | Medicina Interna"

-- Iniciar o menu interativo
main
```

## Repositório

[Trabalho_PF no GitHub](https://github.com/duartebraga719/Trabalho_PF)
