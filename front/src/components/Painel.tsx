import React, { useContext, useState } from 'react';
import { MegaContext } from '../context/MegaContext';
import styled from 'styled-components';

export const Painel = () => {
  const { concurso, error, buscarConcurso } = useContext(MegaContext);
  const [numBusca, setNumBusca] = useState('');

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    buscarConcurso(numBusca);
  };

  return (
    <Container>
      <form onSubmit={handleSearch}>
        <Input 
          type="number" 
          value={numBusca} 
          onChange={(e) => setNumBusca(e.target.value)} 
          placeholder="Número do concurso"
        />
      </form>

      {error ? (
        <Card><Mensagem>{error}</Mensagem></Card>
      ) : concurso && (
        <Card>
          <Titulo>MEGA-SENA - Concurso {concurso.concurso}</Titulo>
          <BolasContainer>
            {[concurso.bola1, concurso.bola2, concurso.bola3, concurso.bola4, concurso.bola5, concurso.bola6].map((bola, index) => (
              <Bola key={index}>{bola}</Bola>
            ))}
          </BolasContainer>
          <Data>{new Date(concurso.data_do_sorteio).toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' })}</Data>
        </Card>
      )}
    </Container>
  );
};

// Estilos com Styled Components
const Container = styled.div` display: flex; flex-direction: column; align-items: center; gap: 20px; `;
const Input = styled.input` padding: 10px; border-radius: 5px; border: 1px solid #ccc; width: 200px; `;
const Card = styled.div` background: #fff; padding: 30px; border-radius: 15px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); text-align: center; `;
const Titulo = typeof styled.h2 === 'function' ? styled.h2` font-weight: bold; margin-bottom: 20px; ` : 'h2';
const BolasContainer = styled.div` display: flex; gap: 10px; margin-bottom: 20px; `;
const Bola = styled.div` background: #209869; color: white; width: 45px; height: 45px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: bold; `;
const Data = styled.p` color: #666; font-size: 0.9rem; `;
const Mensagem = styled.p` font-weight: bold; `;