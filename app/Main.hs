
import Text.Read (readMaybe)
import Model
import Domain
import Parsing (parsePacientes, parseMedicos, parseConsultas, formatarPacientes, formatarMedicos, formatarConsultas, validarData, validarHora)

-- Helper para ler um Int com validação segura
lerInt :: String -> IO (Maybe Int)
lerInt prompt = do
    putStrLn prompt
    input <- getLine
    return (readMaybe input)

-- Leitura única no arranque (com fallback se falhar o parse)
carregarFicheiro :: FilePath -> (String -> Either String [a]) -> [a] -> IO [a]
carregarFicheiro caminho parser fallback = do
    conteudo <- readFile caminho
    case parser conteudo of
        Right dados -> return dados
        Left erro -> do
            putStrLn ("Aviso em " ++ caminho ++ ": " ++ erro)
            putStrLn "A usar dados de exemplo por defeito."
            return fallback

-- Escrita para os ficheiros quando há atualização ou saída
guardarTudo :: [Paciente] -> [Medico] -> [Consulta] -> IO ()
guardarTudo pacientes medicos consultas = do
    writeFile "data/pacientes.txt" (formatarPacientes pacientes)
    writeFile "data/medicos.txt" (formatarMedicos medicos)
    writeFile "data/consultas.txt" (formatarConsultas consultas)

guardarNovoPaciente :: Paciente -> [Paciente] -> IO [Paciente]
guardarNovoPaciente novoPaciente pacientes =
    case registarPaciente novoPaciente pacientes of
        Left erro -> do
            putStrLn erro
            return pacientes
        Right atualizados -> do
            putStrLn "Paciente registado com sucesso!"
            return atualizados

-- op 1
procurarOuRegistarPaciente :: [Paciente] -> IO [Paciente]
procurarOuRegistarPaciente pacientes = do
    putStrLn "Insira o numero de utente:"
    nut <- getLine
    case procurarPacienteNUt nut pacientes of
        Just p -> do
            print p
            return pacientes
        Nothing -> do
            putStrLn ("Paciente com numero de utente " ++ nut ++ " nao encontrado. Deseja registar agora? (s/n)")
            resp <- getLine
            if resp == "s" || resp == "S"
                then do
                    putStrLn "Insira o nome do paciente:"
                    nome <- getLine
                    mIdade <- lerInt "Insira a idade do paciente:"
                    putStrLn "Insira o contacto do paciente:"
                    contacto <- getLine
                    case mIdade of
                        Nothing -> do
                            putStrLn "Idade invalida. Registo cancelado."
                            return pacientes
                        Just idade ->
                            if idade < 0
                                then do
                                    putStrLn "A idade nao pode ser negativa. Registo cancelado."
                                    return pacientes
                                else guardarNovoPaciente (Paciente nut nome idade contacto) pacientes
                else return pacientes

-- op 2
verConsultasPaciente :: [Consulta] -> IO ()
verConsultasPaciente consultas = do
    putStrLn "Insira o numero de utente:"
    nut <- getLine
    let lista = consultasDoPaciente nut consultas
    if null lista
        then putStrLn "Nao existem consultas para este paciente."
        else mapM_ print lista

-- op 3
verTotalConsultasPaciente :: [Consulta] -> IO ()
verTotalConsultasPaciente consultas = do
    putStrLn "Insira o numero de utente:"
    nut <- getLine
    let total = contarConsultasPaciente nut consultas
    print total

-- op 4
verPacientesSemConsultas :: [Paciente] -> [Consulta] -> IO ()
verPacientesSemConsultas pacientes consultas = do
    let semConsultas = pacientesSemConsultas pacientes consultas
    if null semConsultas
        then putStrLn "Nao existem pacientes sem consultas."
        else mapM_ print semConsultas

-- op 5
verMedicosDisponiveis :: [Medico] -> [Consulta] -> IO ()
verMedicosDisponiveis medicos consultas = do
    putStrLn "Insira o dia (AAAA-MM-DD):"
    dia <- getLine
    putStrLn "Insira a hora (HH:MM):"
    hora <- getLine
    if validarData dia && validarHora hora
        then do
            let disponiveis = medicosDisponiveis dia hora medicos consultas
            mapM_ print disponiveis
        else putStrLn "Data ou hora invalida! Use os formatos AAAA-MM-DD e HH:MM."

-- op 6
verConsultasEspecialidade :: [Medico] -> [Consulta] -> IO ()
verConsultasEspecialidade medicos consultas = do
    putStrLn "Insira a especialidade:"
    esp <- getLine
    let filtradas = filtrarConsultasPorEspecialidade esp medicos consultas
    if null filtradas
        then putStrLn "Nao existem consultas para essa especialidade."
        else mapM_ print filtradas

-- op 7
procurarOuRegistarMedico :: [Medico] -> IO [Medico]
procurarOuRegistarMedico medicos = do
    mId <- lerInt "Insira o ID do medico:"
    case mId of
        Nothing -> do
            putStrLn "ID invalido."
            return medicos
        Just idM ->
            case procurarMedicoId idM medicos of
                Just m -> do
                    print m
                    return medicos
                Nothing -> do
                    putStrLn ("Medico com ID " ++ show idM ++ " nao encontrado. Deseja registar agora? (s/n)")
                    resp <- getLine
                    if resp == "s" || resp == "S"
                        then do
                            putStrLn "Insira o nome do medico:"
                            nome <- getLine
                            putStrLn "Insira a especialidade:"
                            esp <- getLine
                            let novoMedico = Medico idM nome esp
                            case registarMedico novoMedico medicos of
                                Left erro -> do
                                    putStrLn erro
                                    return medicos
                                Right atualizados -> do
                                    putStrLn "Medico registado com sucesso!"
                                    return atualizados
                        else return medicos

main :: IO ()
main = do
    pacientes <- carregarFicheiro "data/pacientes.txt" parsePacientes pacientesExemplo
    medicos   <- carregarFicheiro "data/medicos.txt" parseMedicos medicosExemplo
    consultas <- carregarFicheiro "data/consultas.txt" parseConsultas consultasExemplo
    menuLoop pacientes medicos consultas

menuLoop :: [Paciente] -> [Medico] -> [Consulta] -> IO ()
menuLoop pacientes medicos consultas = do
    putStrLn "--------------------------------------------"
    putStrLn "                    Menu                    "
    putStrLn "--------------------------------------------"
    putStrLn "(1) Procurar paciente por NUT (ou registar se nao existir)"
    putStrLn "(2) Listar consultas de um paciente"
    putStrLn "(3) Contar consultas de um paciente"
    putStrLn "(4) Listar pacientes sem consultas"
    putStrLn "(5) Listar medicos disponiveis por dia e hora"
    putStrLn "(6) Filtrar consultas por especialidade"
    putStrLn "(7) Procurar medico por ID (ou registar se nao existir)"
    putStrLn "(8) Exportar estatisticas para estatisticas.txt"
    putStrLn "(0) Sair"
    putStrLn "--------------------------------------------"

    putStrLn "Insira a opcao:"
    opcao <- getLine
    escolherOpcao opcao pacientes medicos consultas

escolherOpcao :: String -> [Paciente] -> [Medico] -> [Consulta] -> IO ()
escolherOpcao opcao pacientes medicos consultas
    | opcao == "1" = do
                     novosPacientes <- procurarOuRegistarPaciente pacientes
                     guardarTudo novosPacientes medicos consultas
                     menuLoop novosPacientes medicos consultas
    | opcao == "2" = do
                     verConsultasPaciente consultas
                     menuLoop pacientes medicos consultas
    | opcao == "3" = do
                     verTotalConsultasPaciente consultas
                     menuLoop pacientes medicos consultas
    | opcao == "4" = do
                     verPacientesSemConsultas pacientes consultas
                     menuLoop pacientes medicos consultas
    | opcao == "5" = do
                     verMedicosDisponiveis medicos consultas
                     menuLoop pacientes medicos consultas
    | opcao == "6" = do
                     verConsultasEspecialidade medicos consultas
                     menuLoop pacientes medicos consultas
    | opcao == "7" = do
                     novosMedicos <- procurarOuRegistarMedico medicos
                     guardarTudo pacientes novosMedicos consultas
                     menuLoop pacientes novosMedicos consultas
    | opcao == "8" = do
                     writeFile "estatisticas.txt" (gerarRelatorioEstatisticas pacientes medicos consultas)
                     putStrLn "Estatisticas guardadas em estatisticas.txt."
                     menuLoop pacientes medicos consultas
    | opcao == "0" = do
                     guardarTudo pacientes medicos consultas
                     putStrLn "Dados guardados. A sair do programa!"
    | otherwise    = do
                     putStrLn "Opcao invalida."
                     menuLoop pacientes medicos consultas
