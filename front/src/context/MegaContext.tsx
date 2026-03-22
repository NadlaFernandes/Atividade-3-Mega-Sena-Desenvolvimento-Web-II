import React, { createContext, useState, useEffect, ReactNode } from 'react';
import axios from 'axios';

interface Concurso {
  concurso: number;
  data_do_sorteio: string;
  bola1: number;
  bola2: number;
  bola3: number;
  bola4: number;
  bola5: number;
  bola6: number;
}

interface MegaContextData {
  concurso: Concurso | null;
  error: string | null;
  buscarConcurso: (numero: string) => void;
}

export const MegaContext = createContext<MegaContextData>({} as MegaContextData);

export const MegaProvider = ({ children }: { children: ReactNode }) => {
  const [concurso, setConcurso] = useState<Concurso | null>(null);
  const [error, setError] = useState<string | null>(null);

  // Carrega o mais recente ao iniciar [cite: 88]
  useEffect(() => {
    buscarConcurso('');
  }, []);

  const buscarConcurso = async (numero: string) => {
    try {
      setError(null);
      const url = numero ? `http://localhost:3001/${numero}` : `http://localhost:3001/`;
      const response = await axios.get(url);
      setConcurso(response.data);
    } catch (err: any) {
      setError(err.response?.data?.message || "Erro ao buscar dados");
      setConcurso(null);
    }
  };

  return (
    <MegaContext.Provider value={{ concurso, error, buscarConcurso }}>
      {children}
    </MegaContext.Provider>
  );
};