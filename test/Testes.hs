
module Main where

import Data.Either (isLeft, isRight)
import System.Exit (exitFailure, exitSuccess)

import Model
import Domain
import Parsing

assertEqual :: (Eq a, Show a) => String -> a -> a -> IO Bool
assertEqual label expected actual =
  if expected == actual
    then do
      putStrLn ("[OK]   " ++ label)
      return True
    else do
      putStrLn ("[FALHOU] " ++ label)
      putStrLn ("   Esperado: " ++ show expected)
      putStrLn ("   Obtido:   " ++ show actual)
      return False

assertBool :: String -> Bool -> IO Bool
assertBool label cond = assertEqual label True cond

main :: IO ()
main = do
  results <- sequence
    [
      assertBool "Registar paciente novo com sucesso"
        (isRight (registarPaciente (Paciente "199999999" "Carlos Silva" 29 "912000000") pacientesExemplo))
    , assertBool "Rejeitar paciente com NUT duplicado"
        (isLeft (registarPaciente (Paciente "157078146" "Duplicado" 40 "913000000") pacientesExemplo))
    , assertEqual "Procurar paciente existente por NUT"
        (Just (head pacientesExemplo))
        (procurarPacienteNUt "157078146" pacientesExemplo)
    , assertEqual "Contar consultas da Ana Martins"
        2
        (contarConsultasPaciente "157078146" consultasExemplo)
    , assertEqual "Pacientes sem consultas nas consultasExemplo"
        []
        (pacientesSemConsultas pacientesExemplo consultasExemplo)

    , assertBool "Medico 1 ocupado em 2026-11-05 09:00"
        (medicoOcupadoEm 1 "2026-11-05" "09:00" consultasExemplo)
    , assertBool "Medico 3 nao fica ocupado em consulta Cancelada (2026-11-08 14:00)"
        (not (medicoOcupadoEm 3 "2026-11-08" "14:00" consultasExemplo))
    , assertEqual "Medicos disponiveis em 2026-11-05 09:00"
        [ medicosExemplo !! 1, medicosExemplo !! 2 ]
        (medicosDisponiveis "2026-11-05" "09:00" medicosExemplo consultasExemplo)
    , assertEqual "Filtrar consultas por Cardiologia"
        [ consultasExemplo !! 0, consultasExemplo !! 2 ]
        (filtrarConsultasPorEspecialidade "Cardiologia" medicosExemplo consultasExemplo)

    , assertBool "Validar data correta" (validarData "2026-11-05")
    , assertBool "Rejeitar data mal formatada" (not (validarData "05-11-2026"))
    , assertBool "Validar hora correta" (validarHora "09:30")
    , assertBool "Rejeitar hora invalida" (not (validarHora "25:00"))
    , assertEqual "Parse de linha valida de paciente"
        (Right (Paciente "157078146" "Ana Martins" 34 "910000001"))
        (parsePaciente "157078146 Ana Martins 34 910000001")
    , assertEqual "Aceitar idade zero no limite minimo"
        (Right (Paciente "100000000" "Joao Limite" 0 "910000010"))
        (parsePaciente "100000000 Joao Limite 0 910000010")
    , assertBool "Rejeitar idade negativa"
        (isLeft (parsePaciente "100000001 Joao Invalido -1 910000011"))
    , assertEqual "Parse de medico com especialidade composta"
        (Right (Medico 4 "Dra. Ana Costa" "Medicina Interna"))
        (parseMedico "4 Dra. Ana Costa | Medicina Interna")
    , assertEqual "Parse de medico legado com especialidade simples"
        (Right (Medico 1 "Dr. Rui Lopes" "Cardiologia"))
        (parseMedico "1 Dr. Rui Lopes Cardiologia")
    , assertEqual "Round-trip de medico com especialidade composta"
        (Right [Medico 4 "Dra. Ana Costa" "Medicina Interna"])
        (parseMedicos (formatarMedicos [Medico 4 "Dra. Ana Costa" "Medicina Interna"]))
    , assertBool "Rejeitar linha de consulta invalida"
        (isLeft (parseConsulta "linha invalida"))
    , assertEqual "Gerar relatorio de estatisticas"
        (unlines
          [ "Estatisticas do Sistema de Gestao de Consultas"
          , "Total de pacientes: 3"
          , "Total de medicos: 3"
          , "Total de consultas: 4"
          , "Consultas marcadas: 2"
          , "Consultas realizadas: 1"
          , "Consultas canceladas: 1"
          , "Pacientes sem consultas: 0"
          ])
        (gerarRelatorioEstatisticas pacientesExemplo medicosExemplo consultasExemplo)
    ]

  let passed = length (filter id results)
      total  = length results
  putStrLn ("\nResumo: " ++ show passed ++ "/" ++ show total ++ " testes passaram.")
  if passed == total then exitSuccess else exitFailure
