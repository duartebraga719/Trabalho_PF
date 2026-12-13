module Parsing where

import Model
import Text.Read (readMaybe)

-- Formato por linha: <nut> <nome...> <idade> <contacto>
-- Ex.: 157078146 Ana Martins 34 910000001
parsePaciente :: String -> Either String Paciente
parsePaciente linha =
    case (readMaybe idadeStr :: Maybe Int) of
        Just idade | length palavras >= 4 && idade >= 0 ->
            Right (Paciente nut nome idade contacto)
        _ -> Left ("Linha de paciente invalida: " ++ linha)
  where
    palavras = words linha
    nut      = head palavras
    contacto = last palavras
    idadeStr = palavras !! (length palavras - 2)
    nome     = unwords (take (length palavras - 3) (tail palavras))

parsePacientes :: String -> Either String [Paciente]
parsePacientes conteudo =
    mapM parsePaciente (filter (not . null) (lines conteudo))

formatarPacientes :: [Paciente] -> String
formatarPacientes [] = ""
formatarPacientes (Paciente nut nome idade contacto : xs) =
    unwords [nut, nome, show idade, contacto] ++ "\n" ++ formatarPacientes xs

-- Formato por linha: <id> <nome...> <especialidade>
-- Ex.: 1 Dr. Rui Lopes Cardiologia
parseMedico :: String -> Either String Medico
parseMedico linha =
    case break (== '|') linha of
        (antes, _:depois) ->
            case words antes of
                idStr:nomePalavras -> construirMedico idStr nomePalavras (words depois)
                _ -> linhaInvalida
        _ ->
            case words linha of
                idStr:campos | length campos >= 2 ->
                    construirMedico idStr (init campos) [last campos]
                _ -> linhaInvalida
  where
    construirMedico idStr nomePalavras espPalavras =
        case (readMaybe idStr :: Maybe Int) of
            Just idM | not (null nomePalavras) && not (null espPalavras) ->
                Right (Medico idM (unwords nomePalavras) (unwords espPalavras))
            _ -> linhaInvalida
    linhaInvalida = Left ("Linha de medico invalida: " ++ linha)

parseMedicos :: String -> Either String [Medico]
parseMedicos conteudo =
    mapM parseMedico (filter (not . null) (lines conteudo))

formatarMedicos :: [Medico] -> String
formatarMedicos [] = ""
formatarMedicos (Medico idM nome esp : xs) =
    unwords [show idM, nome] ++ " | " ++ esp ++ "\n" ++ formatarMedicos xs

-- Validação simples de data no formato AAAA-MM-DD
validarData :: String -> Bool
validarData d =
    length d == 10
        && d !! 4 == '-'
        && d !! 7 == '-'
        && case (readMaybe anoStr :: Maybe Int, readMaybe mesStr :: Maybe Int, readMaybe diaStr :: Maybe Int) of
            (Just ano, Just mes, Just dia) ->
                ano >= 1900
                    && mes >= 1 && mes <= 12
                    && dia >= 1 && dia <= 31
            _ -> False
  where
    anoStr = take 4 d
    mesStr = take 2 (drop 5 d)
    diaStr = drop 8 d

-- Validação simples de hora no formato HH:MM
validarHora :: String -> Bool
validarHora h =
    length h == 5
        && h !! 2 == ':'
        && case (readMaybe horaStr :: Maybe Int, readMaybe minStr :: Maybe Int) of
            (Just hora, Just minuto) ->
                hora >= 0 && hora <= 23
                    && minuto >= 0 && minuto <= 59
            _ -> False
  where
    horaStr = take 2 h
    minStr  = drop 3 h

-- Formato por linha: <idConsulta> <data> <hora> <nut> <idMedico> <estado>
-- Ex.: 101 2026-11-05 09:00 157078146 1 Marcada
parseConsulta :: String -> Either String Consulta
parseConsulta linha =
    case ( readMaybe idCStr :: Maybe Int
         , readMaybe idMStr :: Maybe Int
         , parseEstado estStr
         ) of
        (Just idC, Just idM, Just est) | length palavras == 6 ->
            Right (Consulta idC dataStr horaStr nut idM est)
        _ -> Left ("Linha de consulta invalida: " ++ linha)
  where
    palavras = words linha
    idCStr   = head palavras
    dataStr  = palavras !! 1
    horaStr  = palavras !! 2
    nut      = palavras !! 3
    idMStr   = palavras !! 4
    estStr   = last palavras

parseEstado :: String -> Maybe EstadoConsulta
parseEstado "Marcada"   = Just Marcada
parseEstado "Realizada" = Just Realizada
parseEstado "Cancelada" = Just Cancelada
parseEstado _           = Nothing

parseConsultas :: String -> Either String [Consulta]
parseConsultas conteudo =
    mapM parseConsulta (filter (not . null) (lines conteudo))

formatarConsultas :: [Consulta] -> String
formatarConsultas [] = ""
formatarConsultas (Consulta idC d h nut idM est : xs) =
    unwords [show idC, d, h, nut, show idM, show est] ++ "\n" ++ formatarConsultas xs
